#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LEAN="$(realpath "${LEAN:-$(command -v lean)}")"
W="${1:-$(mktemp -d)}"
mkdir -p "$W"
cp "$ROOT/formal/"*.lean "$W/"
cd "$W"
export LEAN_PATH="$PWD"
"$LEAN" --version
for f in HpolySemantics Amplification ThreeCNF Complexity HornClosure HornCNF Reversible AdditionalBounds BasisPreparation HornGenerator ProtocolResource Tseitin ConditionalClosure HornTotalBudget TseitinEncoding HornCosted; do
 echo "COMPILE $f"
 "$LEAN" -o "$f.olean" "$f.lean"
 echo "PASS $f"
done
"$LEAN" FinalAudit.lean
"$LEAN" --trust=0 FinalAudit.lean
echo "PASS clean kernel recheck"
