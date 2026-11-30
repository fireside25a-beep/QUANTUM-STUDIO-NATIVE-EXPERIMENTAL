#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LEAN="$(realpath "${LEAN:-$(command -v lean)}")"
W="${1:-$(mktemp -d)}"
mkdir -p "$W"
for d in "$ROOT"/recovered/*; do
  cp "$d"/formal/*.lean "$W/"
done
cp "$ROOT"/formal/*.lean "$W/"
cd "$W"
export LEAN_PATH="$PWD"
"$LEAN" --version
modules=(HpolySemantics Amplification ThreeCNF Complexity HornClosure HornCNF Reversible AdditionalBounds BasisPreparation HornGenerator ProtocolResource Tseitin ConditionalClosure HornTotalBudget TseitinEncoding HornCosted RecursiveGenerator RecursiveSearch RecursiveBudget ForcedBranch ForcedFamily UniversalResourceAudit UnitPruning PrunedAudit DimacsAudit FinalGenerator BinaryProjection BinaryCanonical BinaryResource TernaryBackdoor ResolutionFinal UnitSubsumption ResolutionAudit FinalAudit RecursiveFinalAudit DiagonalFinal BlockClosure CoherentUniformity)
for f in "${modules[@]}"; do
  echo "COMPILE $f"
  "$LEAN" --trust=0 -o "$f.olean" "$f.lean"
  echo "PASS $f"
done
for f in "${modules[@]}"; do
  orig=$(find "$ROOT/recovered" -path "*/formal/$f.olean" -print -quit)
  if [[ -n "$orig" ]]; then
    cmp "$orig" "$f.olean"
    echo "BYTE IDENTICAL $f"
  fi
done
for f in OneRoundFinal GeneralAudit; do
  "$LEAN" --trust=0 -o "$f.olean" "$f.lean"
  echo "PASS $f"
done
"$LEAN" --trust=0 GeneralAudit.lean
echo "PASS clean source recheck and final audit"
