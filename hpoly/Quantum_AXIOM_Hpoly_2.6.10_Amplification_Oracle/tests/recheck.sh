#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RES="$(realpath "$1")"; DIA="$(realpath "$2")"; BLO="$(realpath "$3")"; COH="$(realpath "$4")"; BASE="$(realpath "$5")"
LEAN="$(realpath "${LEAN:?set LEAN to the Lean 4.19 executable}")"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
cp "$ROOT/formal/AmplificationOracle.lean" "$ROOT/evidence/NativeCases.lean" "$W/"
cd "$W"
export LEAN_PATH="$RES/formal:$DIA/formal:$BLO/formal:$COH/formal:$W"
"$LEAN" --version
"$LEAN" --trust=0 -o AmplificationOracle.olean AmplificationOracle.lean
cmp AmplificationOracle.olean "$ROOT/formal/AmplificationOracle.olean"
"$LEAN" --trust=0 -o NativeCases.olean NativeCases.lean
cmp NativeCases.olean "$ROOT/evidence/NativeCases.olean"
"$BASE/studio_dependencies/affine/bin/anf-compiler" <"$ROOT/native/amplification_plan.anf" > amplification_plan.x86_64
cmp amplification_plan.x86_64 "$ROOT/bin/amplification_plan.x86_64"
echo 'PASS clean trust-zero Lean and native exact rebuilds'
