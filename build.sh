#!/bin/bash
set -eu
cd "$(dirname "$0")"
dest="${1:-$PWD/build}"
mkdir -p "$dest"
dest="$(cd "$dest" && pwd)"
app="$dest/Tapstick.app"
temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$temp/AppIcon.iconset"
for arch in arm64 x86_64; do
    xcrun swiftc -swift-version 5 -O -module-cache-path "$temp/cache" -target "${arch}-apple-macos13.0" Sources/*.swift -o "$temp/Tapstick-$arch"
done
lipo -create "$temp/Tapstick-arm64" "$temp/Tapstick-x86_64" -output "$app/Contents/MacOS/Tapstick"
cp Info.plist "$app/Contents/Info.plist"
"$app/Contents/MacOS/Tapstick" --draw-icon "$temp/icon.png"
for n in 16 32 128 256 512; do
    sips -z "$n" "$n" "$temp/icon.png" --out "$temp/AppIcon.iconset/icon_${n}x${n}.png" >/dev/null
    sips -z "$((n*2))" "$((n*2))" "$temp/icon.png" --out "$temp/AppIcon.iconset/icon_${n}x${n}@2x.png" >/dev/null
done
iconutil -c icns "$temp/AppIcon.iconset" -o "$app/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
