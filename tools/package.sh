#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
version=$(cat VERSION)
mkdir -p dist
target="$PWD/dist/protichhobi-v$version.zip"
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
base=protichhobi.koplugin
mkdir "$temp/$base"
# Explicit allowlist. Never include a developer's settings, test data or cache.
for file in main.lua _meta.lua VERSION LICENSE THIRD_PARTY_NOTICES.md protichhobi/*.lua protichhobi/*/*.lua protichhobi/network/gts.pem; do
    mkdir -p "$temp/$base/$(dirname "$file")"
    cp "$file" "$temp/$base/$file"
done
(
    cd "$temp"
    find "$base" -type f | LC_ALL=C sort | zip -Xq package.zip -@
    unzip -tq package.zip
    mv package.zip "$target"
)
echo "$target"
