#!/usr/bin/env bash
# Writes the tools that build an iOS app to the claim "ios-tools" in typhon. A
# job of Gitea Actions with the label "ios" reads them at /opt/ios. Run it on the
# desktop one time, and after each update of the SDK. Do not run it during a job.
#
# First, install the SDK with "xtool sdk install Xcode_X.Y.xip", and unpack the
# Swift toolchain of the same version in ~/.local/share/swift.
set -euo pipefail

accord_version=2.4.0
accord_sha256=020b2305e0a15a0951e9bed4772521be9ff7233999e901a83cca884c6f57bafa

bundle=$HOME/.config/swiftpm/swift-sdks/darwin.artifactbundle
platform=$bundle/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS.sdk
swift_version=$(grep -hom1 'Apple Swift version [0-9.]*' \
  "$platform"/usr/lib/swift/Swift.swiftmodule/arm64*-apple-ios.swiftinterface | awk 'NR == 1 {print $NF}')
toolchain=$(find "$HOME/.local/share/swift" -maxdepth 1 -name "swift-$swift_version-RELEASE*" | tail -n 1)
[[ $toolchain ]] || {
  echo "Error: the SDK needs Swift $swift_version in ~/.local/share/swift." >&2
  exit 1
}

tmp=$(mktemp -d)
cleanup() {
  rm -rf "$tmp"
  kubectl -n gitea-runner delete pod ios-tools --ignore-not-found --wait=false
}
trap cleanup EXIT
curl -fsSL -o "$tmp/accord" \
  "https://github.com/MiloLug/dine-accord/releases/download/v$accord_version/accord-x86_64-linux"
echo "$accord_sha256  $tmp/accord" | sha256sum -c -
chmod 755 "$tmp/accord"

# The claim is on typhon-w-5, the node of the jobs.
kubectl apply -f - <<'POD'
apiVersion: v1
kind: Pod
metadata:
  name: ios-tools
  namespace: gitea-runner
spec:
  restartPolicy: Never
  automountServiceAccountToken: false
  nodeSelector:
    homelab/ci: "true"
  tolerations:
    - key: homelab/ci
      operator: Equal
      value: "true"
      effect: NoSchedule
  containers:
    - name: tools
      image: docker.io/gitea/runner-images:ubuntu-26.04
      command: [sleep, "3600"]
      volumeMounts:
        - name: ios-tools
          mountPath: /opt/ios
  volumes:
    - name: ios-tools
      persistentVolumeClaim:
        claimName: ios-tools
POD
kubectl -n gitea-runner wait pod/ios-tools --for=condition=Ready --timeout=10m

in_pod() { kubectl -n gitea-runner exec -i ios-tools -- bash -euo pipefail -c "$1"; }
in_pod 'rm -rf /opt/ios/*; mkdir /opt/ios/swift'
# Each job user can read the files, but only root can change them.
tar -C "$(dirname "$bundle")" --owner=0 --group=0 --mode='u+rwX,go=rX' --zstd -cf - "$(basename "$bundle")" |
  in_pod 'tar -C /opt/ios --zstd -xf -'
tar -C "$(dirname "$toolchain")" --owner=0 --group=0 --mode='u+rwX,go=rX' --zstd -cf - "$(basename "$toolchain")" |
  in_pod 'tar -C /opt/ios/swift --zstd -xf -'
tar -C "$tmp" --owner=0 --group=0 -cf - accord | in_pod 'tar -C /opt/ios -xf -'
in_pod 'du -sh /opt/ios; /opt/ios/accord --help > /dev/null; /opt/ios/swift/*/usr/bin/swiftc --version'
