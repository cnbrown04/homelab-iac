#!/usr/bin/env bash
# Changes the version of Patchbay in typhon. The workflow patchbay.yml runs it.
#
#   scripts/patchbay-update.sh <version>
#
# - It reads the digest of the image from the registry of Gitea, with no login.
# - It copies deploy/rustpbx.toml of the repository patchbay to config.toml.
# - It refuses a version that is older than the version in the file.
# - It does not change the other settings in patchbay.yaml, and it does not
#   commit.
set -euo pipefail

fail() {
  echo "Error: $*" >&2
  exit 1
}

[[ $# == 1 ]] || fail "Usage: scripts/patchbay-update.sh <version>"
version=$1
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
  fail "The version must have the form 1.2.3."

cd "$(dirname "$0")/../typhon-cluster/apps/patchbay"

host=git.buildwithcaleb.com
name=caleb/patchbay
image=$host/$name

line=$(grep -E "^ +image: $image:" patchbay.yaml) ||
  fail "patchbay.yaml has no image $image."
[[ $line =~ :([0-9]+\.[0-9]+\.[0-9]+)@sha256:[0-9a-f]{64}$ ]] ||
  fail "The image in patchbay.yaml has no version and digest."
current=${BASH_REMATCH[1]}
newest=$(printf '%s\n' "$current" "$version" | sort -V | tail -n 1)
[[ $newest == "$version" ]] ||
  fail "$version is older than $current. Change patchbay.yaml by hand."

token=$(curl -fsS --retry 3 \
  "https://$host/v2/token?service=container_registry&scope=repository:$name:pull" |
  jq -er .token)
digest=$(curl -fsS --retry 3 --head \
  -H "Authorization: Bearer $token" \
  -H "Accept: application/vnd.oci.image.index.v1+json" \
  -H "Accept: application/vnd.oci.image.manifest.v1+json" \
  -H "Accept: application/vnd.docker.distribution.manifest.list.v2+json" \
  -H "Accept: application/vnd.docker.distribution.manifest.v2+json" \
  "https://$host/v2/$name/manifests/$version" |
  tr -d '\r' | sed -n 's/^docker-content-digest: *//Ip')
[[ $digest =~ ^sha256:[0-9a-f]{64}$ ]] ||
  fail "The registry gives no digest for $image:$version."

config=$(mktemp)
trap 'rm -f "$config"' EXIT
curl -fsS --retry 3 -o "$config" \
  "https://$host/$name/raw/branch/main/deploy/rustpbx.toml"
[[ -s $config ]] || fail "deploy/rustpbx.toml is empty."

sed -i -E "s|^( +image: )$image:.*|\1$image:$version@$digest|" patchbay.yaml
cat "$config" >config.toml
echo "Patchbay: $current -> $version ($digest)"
