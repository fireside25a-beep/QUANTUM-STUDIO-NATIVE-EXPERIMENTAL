#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CADE="${CADICAL:-$ROOT/verifiers/bin/cadical-2.1.3-linux-x86_64}"
CAKE="${CAKELPR:-$ROOT/verifiers/bin/cake_lpr-linux-x86_64}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
sat=0; unsat=0
for p in "$ROOT/independent_corpus/"*; do
  rc=0
  "$CADE" --quiet "$p/formula.cnf" > "$TMP/solve" || rc=$?
  n="${p##*/}"
  # Match the measured acceptance numerator from the independently
  # interpreted native gate sequence for this actual formula.
  good=$(awk -F'|' -v name="$n" '$1==name{print $3}' "$ROOT/evidence/emitted_model_counts.tsv")
  [[ "$good" =~ ^[0-9]+$ ]]
  case "$rc" in
    10) test "$good" -gt 0
      grep -q '^s SATISFIABLE' "$p/cadical.stdout"; sat=$((sat+1));;
    20) test "$good" -eq 0
      grep -q '^s UNSATISFIABLE' "$p/cadical.stdout"
      "$CAKE" "$p/formula.cnf" "$p/proof.lrat" > "$TMP/cake" 2>&1
      grep -q 'VERIFIED UNSAT' "$TMP/cake"; unsat=$((unsat+1));;
    *) echo "Unexpected solver exit $rc: $n" >&2; exit 1;;
  esac
done
test "$sat" -eq 149; test "$unsat" -eq 88
echo "PASS independent CaDiCaL classification $sat SAT / $unsat UNSAT; $unsat archived LRAT proofs verified by CakeLPR"
