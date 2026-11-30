#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LEAN="$(realpath "${LEAN:-$(command -v lean)}")"
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
cp "$ROOT"/dependencies/*.lean "$ROOT"/formal/*.lean "$W/"
cd "$W"
export LEAN_PATH="$PWD"
"$LEAN" --version
modules=(HpolySemantics Amplification ThreeCNF Complexity HornClosure HornCNF Reversible AdditionalBounds BasisPreparation HornGenerator ProtocolResource Tseitin ConditionalClosure HornTotalBudget TseitinEncoding HornCosted RecursiveGenerator RecursiveSearch RecursiveBudget ForcedBranch ForcedFamily UniversalResourceAudit UnitPruning PrunedAudit DimacsAudit FinalGenerator BinaryProjection BinaryCanonical BinaryResource TernaryBackdoor ResolutionFinal UnitSubsumption ResolutionAudit FinalAudit RecursiveFinalAudit DiagonalFinal BlockClosure CoherentUniformity OneRoundFinal GeneralAudit NativeOracle FormulaNetwork QuantumOracle MarkedCircuit IntegratedFinal RecursiveConnection)
for m in "${modules[@]}"; do
  "$LEAN" --trust=0 -o "$m.olean" "$m.lean"
  obj="$ROOT/dependencies/$m.olean"
  [[ -f "$obj" ]] || obj="$ROOT/formal/$m.olean"
  cmp "$obj" "$m.olean"
  echo "PASS $m byte-identical"
done
"$LEAN" --trust=0 RecursiveAudit.lean > audit.log
diff -u "$ROOT/evidence/recursive_audit.log" audit.log
echo "PASS 12 native gate instances / 8190 states / 84 exact trial configurations"
