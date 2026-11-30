#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LEAN="$(realpath "${LEAN:-$(command -v lean)}")"
cd "$ROOT"
sha256sum -c SHA256SUMS
sha256sum -c SHA256SUMS_RECURSIVE
LEAN="$LEAN" bash verifiers/recheck.sh
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
cp reverse_inclusion/*.lean "$W/"
cd "$W"
export LEAN_PATH="$W:$ROOT/dependencies:$ROOT/formal"
"$LEAN" --trust=0 -o ReverseInclusionAudit.olean ReverseInclusionAudit.lean
cmp ReverseInclusionAudit.olean "$ROOT/reverse_inclusion/ReverseInclusionAudit.olean"
"$LEAN" --trust=0 -o ReverseInclusionAuditCheck.olean ReverseInclusionAuditCheck.lean > audit.log
cmp audit.log "$ROOT/reverse_inclusion/runtime.log"
cmp ReverseInclusionAuditCheck.olean "$ROOT/reverse_inclusion/ReverseInclusionAuditCheck.olean"
echo "PASS recursive audit and compiled objects"
