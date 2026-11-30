#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)"
B="$(realpath "${1:?base release path required}")"
OUT="${2:-$(mktemp)}"
"$B/studio_dependencies/affine/bin/anf-compiler" < "$R/native/tseitin.anf" > "$OUT"
chmod +x "$OUT"
cmp "$R/bin/tseitin.x86_64" "$OUT"
sha256sum "$R/native/tseitin.anf" "$R/bin/tseitin.x86_64" "$OUT"
echo "PASS byte-identical native ANF64 compilation"
