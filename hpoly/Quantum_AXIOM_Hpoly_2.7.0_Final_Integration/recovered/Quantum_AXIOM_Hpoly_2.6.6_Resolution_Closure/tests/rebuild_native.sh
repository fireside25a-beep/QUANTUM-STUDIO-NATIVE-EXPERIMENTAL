#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BASE="$(realpath "${1:?provide publication 2.6.3 directory}")"
OUT="${2:-$(mktemp -d)}"
mkdir -p "$OUT"
for name in resolution_generator resolution_subsumed; do
 "$BASE/studio_dependencies/affine/bin/anf-compiler" < "$ROOT/native/$name.anf" > "$OUT/$name.x86_64"
 chmod +x "$OUT/$name.x86_64"
 cmp "$ROOT/bin/$name.x86_64" "$OUT/$name.x86_64"
 sha256sum "$OUT/$name.x86_64"
 echo "PASS native byte-identical rebuild $name"
done
