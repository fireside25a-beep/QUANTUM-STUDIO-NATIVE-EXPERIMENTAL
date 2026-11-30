#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RES="$(realpath "$1")"
DIA="$(realpath "$2")"
BASE="$(realpath "$3")"
LEAN="$(realpath "$LEAN")"
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
cp "$ROOT/formal/BlockClosure.lean" "$W/"
cd "$W"
export LEAN_PATH="$RES/formal:$DIA/formal"
"$LEAN" --version
"$LEAN" -o BlockClosure.olean BlockClosure.lean
cmp BlockClosure.olean "$ROOT/formal/BlockClosure.olean"
"$LEAN" --trust=0 BlockClosure.lean
"$BASE/studio_dependencies/affine/bin/anf-compiler" < "$ROOT/native/resolution_block.anf" > resolution_block.x86_64
cmp resolution_block.x86_64 "$ROOT/bin/resolution_block.x86_64"
echo "PASS exact Lean and ANF64 build and independent kernel recheck"
