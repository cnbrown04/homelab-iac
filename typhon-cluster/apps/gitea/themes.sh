#!/bin/sh
# Install the themes and the home page of Gitea in its custom folder, on the
# volume "data".
# Gitea shows each file assets/css/theme-*.css, so it needs no list of themes.
# Each user selects a theme in Settings > Appearance.
#
# Each file has a fixed version and a checksum. A failed download must not stop
# Gitea, so the old themes then stay.
#
# To upgrade a theme, change its version and its checksums together. The GitHub
# theme has the version of Gitea. Upgrade it with each major Gitea version.
set -eu

custom=${GITEA_CUSTOM:-/var/lib/gitea/custom}
stamp="$custom/themes.sha256"
self=$(sha256sum "$0" | cut -d ' ' -f 1)

# The home page of a signed-in user. Its template is for Gitea 28 only, and a wrong
# template can stop Gitea. So a different major version gets the page of Gitea.
# git holds each template, so the folder has no other files.
rm -rf "$custom/templates"
case $(gitea --version) in
  "gitea version 28."*)
    mkdir -p "$custom/templates/user/dashboard"
    cp /scripts/dashboard.tmpl "$custom/templates/user/dashboard/dashboard.tmpl"
    ;;
  *) echo "dashboard.tmpl is for Gitea 28. Gitea uses its own home page." >&2 ;;
esac

if [ "$(cat "$stamp" 2>/dev/null)" = "$self" ]; then
  echo "The themes are up to date."
  exit 0
fi

github=https://github.com/lutinglt/gitea-github-theme/releases/download/v28.5.0/theme-github.tar.gz
revika=https://raw.githubusercontent.com/RevikaLabs/gitea-theme/66629b9ef921afdff7bda767d495e0ad45d95019

work=$(mktemp -d -p /tmp)
new="$work/new"
mkdir -p "$new/public/assets/css" "$new/public/assets/fonts"

# fetch <checksum> <URL> <file>
fetch() {
  curl -fsSL --retry 2 --connect-timeout 5 --max-time 30 -o "$3" "$2" &&
    echo "$1  $3" | sha256sum -c - >/dev/null
}

download() {
  css="$new/public/assets/css"
  fonts="$new/public/assets/fonts"

  fetch 144fec7fc99732c6c66ebf3c7c7582d03cdb2cfa4cec07e91e927bc09f2691bf "$github" "$work/github.tar.gz" &&
    tar -xzf "$work/github.tar.gz" -C "$work" &&
    cp "$work"/dist/theme-github*.css "$css/" || return 1

  fetch d931f3ec94eb81b25989ea660a5526c656bdd10ec40f4677da88d2284b2a85ad "$revika/dist/theme-revika-auto.css" "$css/theme-revika-auto.css" || return 1
  fetch 5d2cd8e225d2bfe35f878eaa76bae4dde958e20ec8958799ed98d18354408245 "$revika/dist/theme-revika-dark.css" "$css/theme-revika-dark.css" || return 1
  fetch df1f2369d03c08680c372c87aea50ce1652db0bae669e9f0a16d0a0186adb1cf "$revika/dist/theme-revika-light.css" "$css/theme-revika-light.css" || return 1
  fetch 3626eba547294501c8a4d662c7d9ea3b49734409a4c5a1ccf12fa86429b1687e "$revika/src/fonts/Geist-Variable.woff2" "$fonts/Geist-Variable.woff2" || return 1
  fetch 5d93ee62680bbec1abc5405c2658311f9396f6f9a821ef8551ec463887e600d4 "$revika/src/fonts/GeistMono-Variable.woff2" "$fonts/GeistMono-Variable.woff2" || return 1
}

if ! download; then
  echo "A download failed. The old themes stay. The next start tries again." >&2
  exit 0
fi

mkdir -p "$custom/public/assets/css" "$custom/public/assets/fonts"
rm -f "$custom"/public/assets/css/theme-*.css
cp -R "$new/." "$custom/"
echo "$self" > "$stamp"
echo "Installed $(find "$custom/public/assets/css" -name 'theme-*.css' | wc -l) theme files."
