#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RES="$(realpath "$1")"
DIA="$(realpath "$2")"
BLO="$(realpath "$3")"
BASE="$(realpath "$4")"
LEAN="$(realpath "$LEAN")"
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
cp "$ROOT/formal/CoherentUniformity.lean" "$W/"
cd "$W"
export LEAN_PATH="$RES/formal:$DIA/formal:$BLO/formal"
"$LEAN" --version
"$LEAN" -o CoherentUniformity.olean CoherentUniformity.lean
cmp CoherentUniformity.olean "$ROOT/formal/CoherentUniformity.olean"
"$LEAN" --trust=0 CoherentUniformity.lean
"$BASE/studio_dependencies/affine/bin/anf-compiler" < "$ROOT/native/coherent_generator.anf" > coherent_generator.x86_64
cmp coherent_generator.x86_64 "$ROOT/bin/coherent_generator.x86_64"
echo "PASS exact Lean and ANF64 rebuild, independent kernel recheck"
