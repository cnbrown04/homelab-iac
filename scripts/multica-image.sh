#!/usr/bin/env bash
# Builds the two images of Multica for typhon from a release of Multica, with
# scripts/multica.patch. It publishes them only with --push.
#
#   scripts/multica-image.sh <version> [--push]
#
# Example: scripts/multica-image.sh 0.17.4 --push
#
# - Multica has no login with OIDC. The patch gives its Google login the
#   addresses of Pocket ID, and the name "Cerberus" on the button.
# - The patch also changes the localhost links of the environments on daedalus
#   to the tailnet name of daedalus.
# - git refuses the patch when Multica changed one of these lines. Then make the
#   patch again: change the files in a clone of Multica, and run
#   `git diff >scripts/multica.patch`.
# - The build runs on this computer, because the web app needs 6 GB of RAM.
# - The token of the registry is in the keyring (service patchbay-registry).
#
# After the push, run `gh workflow run images.yml`. It puts the new version in
# typhon-cluster/. Then change multica_agent_version in the role multica_agent,
# and run the playbook of daedalus.
set -euo pipefail

host=git.buildwithcaleb.com
owner=caleb

fail() {
  echo "Error: $*" >&2
  exit 1
}

version=${1:-}
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
  fail "Usage: scripts/multica-image.sh <version> [--push]"
push=
case ${2:-} in
  --push) push=1 ;;
  '') ;;
  *) fail "Usage: scripts/multica-image.sh <version> [--push]" ;;
esac

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "Get Multica $version."
git clone --quiet --depth 1 --branch "v$version" \
  https://github.com/multica-ai/multica.git "$tmp/src" 2>/dev/null ||
  fail "Multica has no release v$version."
git -C "$tmp/src" apply "$root/scripts/multica.patch" ||
  fail "The patch does not fit Multica $version."

backend=$host/$owner/multica-backend:$version
web=$host/$owner/multica-web:$version

echo "Build $backend."
docker build --quiet --tag "$backend" \
  --build-arg "VERSION=v$version" \
  --build-arg "COMMIT=$(git -C "$tmp/src" rev-parse --short HEAD)" \
  --build-arg "DATE=$(git -C "$tmp/src" log -1 --format=%cI)" \
  "$tmp/src"

echo "Build $web."
docker build --quiet --tag "$web" --file "$tmp/src/Dockerfile.web" \
  --build-arg "NEXT_PUBLIC_APP_VERSION=v$version" \
  "$tmp/src"

if [[ ! $push ]]; then
  echo "The images are ready. Run the script with --push to publish them."
  exit 0
fi

# The push goes to Gitea through the Kubernetes API, on the LAN. The public
# address goes through hermes, which cuts an upload of more than 60 seconds.
local_host=localhost:5055
export KUBECONFIG=${KUBECONFIG:-$root/typhon-cluster/talos/clusterconfig/kubeconfig}
kubectl -n gitea port-forward service/gitea "${local_host#*:}:80" >/dev/null 2>&1 &
forward=$!
trap 'kill "$forward" 2>/dev/null || true; rm -rf "$tmp"' EXIT
for _ in {1..20}; do
  curl -s -o /dev/null "http://$local_host/v2/" && break
  sleep 0.5
done

# The login is in a temporary folder, so it does not stay on the computer. That
# folder has no Docker context, so keep the address of the daemon.
DOCKER_HOST=$(docker context inspect -f '{{.Endpoints.docker.Host}}')
export DOCKER_HOST
export DOCKER_CONFIG=$tmp/docker
mkdir "$DOCKER_CONFIG"
secret-tool lookup service patchbay-registry |
  docker login --username "$owner" --password-stdin "$local_host" >/dev/null 2>&1 ||
  fail "The login to $host did not work."

for image in "$backend" "$web"; do
  local_image=$local_host/${image#*/}
  docker tag "$image" "$local_image"
  docker push --quiet "$local_image" >/dev/null ||
    fail "The push of $image did not work."
  echo "Published $image@$(docker image inspect -f '{{index .RepoDigests 0}}' "$local_image" | sed 's/.*@//')"
  docker rmi "$local_image" >/dev/null
done
