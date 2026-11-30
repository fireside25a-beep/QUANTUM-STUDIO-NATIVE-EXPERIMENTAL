#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../formal"
LEAN="${LEAN:-lean}"
"$LEAN" --version
"$LEAN" -o HpolySemantics.olean HpolySemantics.lean
"$LEAN" -o LocalRelations.olean LocalRelations.lean
LEAN_PATH=. "$LEAN" LocalAudit.lean
