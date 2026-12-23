#!/bin/sh
# Install the themes of Gitea in its custom folder, on the volume "data".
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

if [ "$(cat "$stamp" 2>/dev/null)" = "$self" ]; then
  echo "The themes are up to date."
  exit 0
fi

github=https://github.com/lutinglt/gitea-github-theme/releases/download/v28.5.0/theme-github.tar.gz
revika=https://raw.githubusercontent.com/RevikaLabs/gitea-theme/66629b9ef921afdff7bda767d495e0ad45d95019
yunseul=https://raw.githubusercontent.com/jdk1021/gitea-theme-yunseul/8ff6cd94849cfd9bce6bff1cdf6d5b63b188b675

work=$(mktemp -d -p /tmp)
new="$work/new"
mkdir -p "$new/public/assets/css" "$new/public/assets/fonts" "$new/templates/custom"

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

  fetch 71a9d37dd14d559c90ba71f5fb5631e778322a8734f0cfbfdf5cd3569ce00cf8 "$yunseul/themes/theme-yunseul.css" "$css/theme-yunseul.css" || return 1
  fetch 58378c9090a6e9f71b71a50757a8ea8142b1d6701cdb47232867a36c9207e61d "$yunseul/themes/theme-yunseul-ink.css" "$css/theme-yunseul-ink.css" || return 1
  fetch c3914d10cdb6d23c8b940048bf5dacc741505741a911d2ab7fbd0d675022d6e9 "$yunseul/themes/theme-yunseul-ink-mono.css" "$css/theme-yunseul-ink-mono.css" || return 1
  fetch ed3fcbda2f71a75765fdfa1fd6cdfeab30d9c3c2d91f8ce91cae7e3403b6fa8c "$yunseul/themes/theme-yunseul-dusk.css" "$css/theme-yunseul-dusk.css" || return 1
  # This template sets the color of the glow above each repository. Only the
  # Yunseul themes use the color.
  fetch 297b5b2a12f28198c2d06be692cd2ad6487817eb2a5e3d78d15513cf347762ca "$yunseul/templates/custom/header.tmpl" "$new/templates/custom/header.tmpl" || return 1
}

if ! download; then
  echo "A download failed. The old themes stay. The next start tries again." >&2
  exit 0
fi

mkdir -p "$custom/public/assets/css" "$custom/public/assets/fonts" "$custom/templates/custom"
rm -f "$custom"/public/assets/css/theme-*.css
cp -R "$new/." "$custom/"
echo "$self" > "$stamp"
echo "Installed $(find "$custom/public/assets/css" -name 'theme-*.css' | wc -l) theme files."
