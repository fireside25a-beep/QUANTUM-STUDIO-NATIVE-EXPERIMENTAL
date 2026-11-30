#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEPS="$(realpath "${1:?provide resolution release directory}")/formal"
LEAN="$(realpath "${LEAN:-$(command -v lean)}")"
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
cp "$ROOT/formal/DiagonalFinal.lean" "$W/"
cd "$W"
export LEAN_PATH="$DEPS"
"$LEAN" --version
"$LEAN" -o DiagonalFinal.olean DiagonalFinal.lean
cmp DiagonalFinal.olean "$ROOT/formal/DiagonalFinal.olean"
echo "PASS exact object"
"$LEAN" --trust=0 DiagonalFinal.lean
echo "PASS kernel recheck"
export LEAN_PATH="$W:$DEPS"
cat > Evaluate.lean <<'LEAN'
import DiagonalFinal
open AXIOM.Hpoly AXIOM.Hpoly.BinaryProjection
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def evalRow (k : Nat) : Nat × Nat × Nat × Nat × Bool :=
  let f := family3 k
  let c := family3Direct k
  (k,(generateT f).leaves,c.gates.length,count (verifyBits f) c.tickets,c.valid)
#eval evalRow 1
#eval evalRow 2
#eval evalRow 3
#eval evalRow 4
LEAN
"$LEAN" Evaluate.lean
