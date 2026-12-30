#!/usr/bin/env bash
# usage: bash scripts/make-patch.sh <upstream checkout with your edits>
# Writes patches/0001-ios-build.patch from the working tree (new files included).
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$1"
git add -N .
git diff --binary HEAD > "$root/patches/0001-ios-build.patch"
git reset -q
echo "written: patches/0001-ios-build.patch ($(grep -c '^diff --git' "$root/patches/0001-ios-build.patch") files)"
