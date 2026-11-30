#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LEAN="${LEAN:-lean}"
WORK="${1:-$(mktemp -d)}"
mkdir -p "$WORK"
cp "$ROOT"/formal/*.lean "$WORK/"
cd "$WORK"
export LEAN_PATH="$PWD"
"$LEAN" --version
for mod in HpolySemantics LocalRelations Amplification ThreeCNF Complexity HornClosure HornCNF Reversible AdditionalBounds BasisPreparation HornGenerator ProtocolResource Normalization NativeAudit AffineSemantics VerifiedRankCertificates NonAffineSemantics FiniteCertificates; do
 echo "COMPILE $mod"
 "$LEAN" -o "$mod.olean" "$mod.lean"
 echo "PASS $mod"
done
"$LEAN" PublicationAudit.lean
echo "PASS publication proof audit"
"$LEAN" --trust=0 PublicationAudit.lean
echo "PASS publication trust-zero audit"
