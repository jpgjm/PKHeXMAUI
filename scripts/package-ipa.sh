#!/usr/bin/env bash
# usage: bash scripts/package-ipa.sh <path to .app> <output .ipa>
# Ad-hoc signs the bundle from the inside out and zips it as Payload/<App>.app.
# SideStore signs it again with the user's team on install.
set -euo pipefail
app="$(cd "$1" && pwd)"
out="$(cd "$(dirname "$2")" && pwd)/$(basename "$2")"
find "$app" -name "_CodeSignature" -type d -prune -exec rm -rf {} +
# Frameworks and dylibs first, then the app itself.
find "$app" \( -name "*.framework" -o -name "*.dylib" \) -print0 | sort -rz | while IFS= read -r -d '' f; do
  codesign --force --sign - --timestamp=none "$f"
done
codesign --force --sign - --timestamp=none "$app"
codesign --verify --verbose=2 "$app"
work="$(mktemp -d)"
mkdir -p "$work/Payload"
cp -R "$app" "$work/Payload/"
( cd "$work" && zip -qry "$out" Payload )
rm -rf "$work"
ls -l "$out"
