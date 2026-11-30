#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$(mktemp)"
trap 'rm -f "$OUT"' EXIT
"$ROOT/runtime/studio_dependencies/affine/bin/anf-compiler" < "$ROOT/native/horn_solver.anf" > "$OUT"
cmp "$ROOT/bin/horn_solver.x86_64" "$OUT"
echo "PASS original ANF64 compiler: byte-identical native solver"
sha256sum "$ROOT/native/horn_solver.anf" "$ROOT/bin/horn_solver.x86_64"
