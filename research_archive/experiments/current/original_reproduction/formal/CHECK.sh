#!/bin/sh
set -eu
D=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
LEAN=${LEAN:-lean}
cd "$D"
export LEAN_PATH="$D${LEAN_PATH:+:$LEAN_PATH}"
"$LEAN" --version
for module in BooleanCNF Parity Decision Bitvector; do
  "$LEAN" -o "AXIOM/$module.olean" "AXIOM/$module.lean"
  echo "LEAN_MODULE_PASS AXIOM.$module"
done
"$LEAN" Audit.lean
echo LEAN_AUDIT_PASS
