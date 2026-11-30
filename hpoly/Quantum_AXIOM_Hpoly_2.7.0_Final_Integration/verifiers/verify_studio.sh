#!/usr/bin/env bash
# External evidence verifier. Does not replace the native ANF64 generator.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COHERENT="$ROOT/recovered/Quantum_AXIOM_Hpoly_2.6.9_Coherent_Uniformity"
BLOCK="$ROOT/recovered/Quantum_AXIOM_Hpoly_2.6.8_Block_Contraction"
CADE="${CADICAL:-$ROOT/verifiers/bin/cadical-2.1.3-linux-x86_64}"
CAKE="${CAKELPR:-$ROOT/verifiers/bin/cake_lpr-linux-x86_64}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
replay=0; sat=0; unsat=0; proof=0; reject=0
for p in "$COHERENT"/evidence/qualification/cases/*; do
  test -d "$p"
  "$COHERENT/bin/coherent_generator.x86_64" < "$p/input.u64le" > "$TMP/circuit.bits"
  cmp "$TMP/circuit.bits" "$p/circuit.bits"
  replay=$((replay+1))
  q="$BLOCK/evidence/qualification/cases/${p##*/}/independent_sat"
  # Independently solve the CNF solely as an audit of archived labels, not
  # as a quantum generation step. Check the archived proof for UNSAT.
  rc=0; "$CADE" --quiet "$q/formula.cnf" > "$TMP/solve" || rc=$?
  case "$rc" in
    10) grep -q '^s SATISFIABLE' "$q/cadical.stdout"; sat=$((sat+1));;
    20) grep -q '^s UNSATISFIABLE' "$q/cadical.stdout"
      "$CAKE" "$q/formula.cnf" "$q/proof.lrat" > "$TMP/cake" 2>&1
      grep -q 'VERIFIED UNSAT' "$TMP/cake"
      unsat=$((unsat+1)); proof=$((proof+1));;
    *) echo "invalid solver result $rc for $q" >&2; exit 1;;
  esac
done
for p in "$COHERENT"/evidence/qualification/refusals/*; do
  rc=0; "$COHERENT/bin/coherent_generator.x86_64" < "$p/input.bin" > "$TMP/circuit.bits" || rc=$?
  test "$rc" -eq 65; test ! -s "$TMP/circuit.bits"; reject=$((reject+1))
done
test "$replay" -eq 237; test "$sat" -eq 149; test "$unsat" -eq 88; test "$proof" -eq 88; test "$reject" -eq 7
printf 'PASS native coherent circuit replay=%s SAT=%s UNSAT=%s independently verified LRAT=%s refusals=%s\n' "$replay" "$sat" "$unsat" "$proof" "$reject"
