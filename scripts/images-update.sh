#!/usr/bin/env bash
# Finds new versions of our own images, and puts them in typhon-cluster/. The
# workflow images.yml runs it.
#
#   scripts/images-update.sh
#
# - Our own images are in the registry of Gitea. It needs no login to read them.
# - The script reads each image with a version and a digest in typhon-cluster/.
#   So a new app needs no change here.
# - It uses the newest tag of the form 1.2.3. It never goes to an older version.
# - It writes "<name> to <version>" to stdout for each update, for the commit
#   message. It does not commit.
set -euo pipefail

host=git.buildwithcaleb.com
owner=caleb

# The files that an app copies from its repository, for each new version:
# <name of the app> <path in the repository> <path here>
copies="
patchbay deploy/rustpbx.toml typhon-cluster/apps/patchbay/config.toml
"

cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

fail() {
  echo "Error: $*" >&2
  exit 1
}

get() {
  curl -fsS --retry 3 --max-time 30 "$@"
}

# /v2/ answers 401 with no login. Gitea is in the homelab, so it can be down.
status=$(curl -s -o /dev/null --max-time 30 -w '%{http_code}' "https://$host/v2/" || true)
if [[ $status != 401 && $status != 200 ]]; then
  echo "::warning::The registry $host does not answer (HTTP $status)." >&2
  exit 0
fi

version='[0-9]+\.[0-9]+\.[0-9]+'
images=$(grep -rhoE "image: $host/$owner/[a-z0-9._-]+:$version@sha256:[0-9a-f]{64}" \
  --include='*.yaml' typhon-cluster | sort -u) || fail "typhon-cluster/ has no image of $host."

while read -r _ image; do
  repo=${image%%:*}
  name=${repo##*/}
  current=${image#*:}
  current=${current%@*}

  token=$(get "https://$host/v2/token?service=container_registry&scope=repository:$owner/$name:pull" |
    jq -er .token)
  auth="Authorization: Bearer $token"
  newest=$(get -H "$auth" "https://$host/v2/$owner/$name/tags/list" |
    jq -r '.tags[]' | { grep -xE "$version" || true; } |
    { cat; echo "$current"; } | sort -V | tail -n 1)
  if [[ $newest == "$current" ]]; then
    echo "$name: $current is the newest version." >&2
    continue
  fi

  digest=$(get --head -H "$auth" \
    -H "Accept: application/vnd.oci.image.index.v1+json" \
    -H "Accept: application/vnd.oci.image.manifest.v1+json" \
    -H "Accept: application/vnd.docker.distribution.manifest.list.v2+json" \
    -H "Accept: application/vnd.docker.distribution.manifest.v2+json" \
    "https://$host/v2/$owner/$name/manifests/$newest" |
    tr -d '\r' | sed -n 's/^docker-content-digest: *//Ip')
  [[ $digest =~ ^sha256:[0-9a-f]{64}$ ]] || fail "$repo:$newest has no digest."

  while read -r app from to; do
    [[ $app == "$name" ]] || continue
    get -o "$tmp/copy" "https://$host/$owner/$name/raw/branch/main/$from"
    [[ -s $tmp/copy ]] || fail "$from of $name is empty."
    cat "$tmp/copy" >"$to"
  done <<<"$copies"

  grep -rlF "$image" --include='*.yaml' typhon-cluster |
    xargs sed -i "s|$image|$repo:$newest@$digest|"
  echo "$name: $current -> $newest ($digest)" >&2
  echo "$name to $newest"
done <<<"$images"
