#!/usr/bin/env bash
# usage: bash scripts/apply-patches.sh <upstream checkout>
# Applies patches/*.patch in order and commits the result.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
dest="$(cd "$1" && pwd)"
cd "$dest"
for p in "$root"/patches/*.patch; do
  echo "apply: $(basename "$p")"
  git apply --index --whitespace=nowarn "$p"
done
git -c user.name=ci -c user.email=ci@localhost commit -q -m "PKHeXMAUI_Project patches"
echo "patched: $(git rev-parse --short HEAD)"
