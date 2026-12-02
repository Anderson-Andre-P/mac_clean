#!/usr/bin/env bash
# Packs the release app (scripts/build.sh) into build/dist/MacClean-<version>.dmg
# and writes its SHA-256. Fails if the app is not universal, not signed
# or debuggable.
set -euo pipefail
cd "$(dirname "$0")/.."

app="build/macos/Build/Products/Release/Mac Clean.app"
version="$(sed -n 's/^version: *\([^+]*\).*/\1/p' pubspec.yaml)"
name="MacClean-$version.dmg"

[ -d "$app" ] || { echo "Run scripts/build.sh first" >&2; exit 1; }
archs="$(lipo -archs "$app/Contents/MacOS/Mac Clean")"
for arch in arm64 x86_64; do
  [[ " $archs " == *" $arch "* ]] || { echo "Missing $arch" >&2; exit 1; }
done
# Ad-hoc, as the build left it: the least Apple Silicon accepts.
codesign --verify --deep --strict "$app"
if codesign -d --entitlements - "$app" 2>/dev/null | grep -q get-task-allow; then
  echo "The app can be debugged: not a release build" >&2
  exit 1
fi

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
ditto "$app" "$stage/Mac Clean.app"
ln -s /Applications "$stage/Applications"

mkdir -p build/dist
hdiutil create -quiet -ov -volname "Mac Clean" -srcfolder "$stage" \
  -format UDZO "build/dist/$name"
hdiutil verify -quiet "build/dist/$name"
(cd build/dist && shasum -a 256 "$name" >"$name.sha256")
echo "build/dist/$name"
