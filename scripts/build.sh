#!/usr/bin/env bash
# Build the single flashable KernelSU module zip from the module/ source tree.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/module"
DIST="$ROOT/dist"

command -v zip >/dev/null || { echo "zip not found" >&2; exit 1; }
[ -f "$SRC/module.prop" ] || { echo "module/module.prop not found" >&2; exit 1; }

VERSION="$(sed -n 's/^version=//p' "$SRC/module.prop" | head -n1)"
[ -n "$VERSION" ] || { echo "version is missing in module/module.prop" >&2; exit 1; }

OUT="$DIST/z10x_originos6_flagship_unlock_${VERSION}.zip"

mkdir -p "$DIST"
rm -f "$OUT"

(
  cd "$SRC"
  find . -type f | sed 's|^\./||' | LC_ALL=C sort | zip -q -9 -X "$OUT" -@
)

printf 'Built:\n%s  %s  (%s bytes)\n' \
  "$(sha256sum "$OUT" | awk '{print $1}')" \
  "$OUT" \
  "$(wc -c < "$OUT" | tr -d ' ')"
