#!/usr/bin/env bash
# Build flashable KernelSU module zips from the base/ and plus/ source trees.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIST="$ROOT/dist"
BASE_OUT="$DIST/z10x_originos6_flagship_unlock_v1.0.0.zip"
PLUS_OUT="$DIST/z10x_originos6_flagship_unlock_v1.1.0_plus.zip"

command -v zip >/dev/null || { echo "zip not found" >&2; exit 1; }

mkdir -p "$DIST"
rm -f "$BASE_OUT" "$PLUS_OUT"

pack() {
  local src="$1" out="$2"
  (
    cd "$src"
    find . -type f | sed 's|^\./||' | LC_ALL=C sort | zip -q -9 -X "$out" -@
  )
}

pack "$ROOT/base" "$BASE_OUT"
pack "$ROOT/plus" "$PLUS_OUT"

echo "Built:"
for f in "$BASE_OUT" "$PLUS_OUT"; do
  printf '%s  %s  (%s bytes)\n' "$(sha256sum "$f" | awk '{print $1}')" "$f" "$(wc -c < "$f" | tr -d ' ')"
done
