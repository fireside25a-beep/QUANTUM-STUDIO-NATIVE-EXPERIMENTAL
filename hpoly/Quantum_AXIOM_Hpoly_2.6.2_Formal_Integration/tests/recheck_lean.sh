#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LEAN="${LEAN:-lean}"
WORK="${1:-$(mktemp -d)}"
mkdir -p "$WORK"
cp "$ROOT"/formal/*.lean "$WORK/"
cd "$WORK"
"$LEAN" --version
export LEAN_PATH="$PWD"
for mod in HpolySemantics Amplification ThreeCNF Complexity HornClosure HornCNF Reversible AdditionalBounds BasisPreparation HornGenerator ProtocolResource Normalization NativeAudit; do
  echo "COMPILE $mod"
  "$LEAN" -o "$mod.olean" "$mod.lean"
done
"$LEAN" AllAudit.lean
echo "PASS all theorem declarations"
