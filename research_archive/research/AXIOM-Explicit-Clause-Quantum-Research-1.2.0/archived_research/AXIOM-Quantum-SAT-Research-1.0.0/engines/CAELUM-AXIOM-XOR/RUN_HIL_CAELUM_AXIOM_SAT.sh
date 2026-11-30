#!/bin/sh
# Native quantum-machine hardware QENTROPY receipt -> verified algebraic fastpath
# -> original ANF64 DPLL fallback on unrecognized CNF.
# A true hardware RDSEED outcome is an OS-visible CPU property; proof itself
# is deterministic and does NOT infer physical qubit entanglement.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
 echo 'Usage: RUN_HIL_CAELUM_AXIOM_SAT.sh FILE.cnf FRESH_OUTPUT [--exact]' >&2; exit 2
fi
INPUT=$1; OUT=$2; MODE=${3:-}
if [ -e "$OUT" ]; then echo 'Refuse overwrite' >&2; exit 3; fi
if [ ! -r "$INPUT" ]; then echo 'Bad input' >&2; exit 2; fi
if [ -n "$MODE" ] && [ "$MODE" != '--exact' ]; then echo 'Bad mode' >&2; exit 2; fi
mkdir "$OUT"
"$ROOT/bin/anf_stage3.x86_64" < "$ROOT/programs/QVM_QENTROPY_CIRCUIT.anf" > "$OUT/qvm_program.seed"
"$ROOT/bin/quantum_machine.x86_64" < "$OUT/qvm_program.seed" > "$OUT/qvm_cpu_rdseed.history"
"$ROOT/bin/reverse_history.x86_64" < "$OUT/qvm_cpu_rdseed.history" > "$OUT/qvm_reversed.history"
"$ROOT/bin/reverse_history.x86_64" < "$OUT/qvm_reversed.history" > "$OUT/qvm_double_reversed.history"
cmp "$OUT/qvm_cpu_rdseed.history" "$OUT/qvm_double_reversed.history"
set +e
"$ROOT/bin/caelum_xor3_solver" "$INPUT" "$OUT/caelum_algebraic_certificate_or_witness.txt" > "$OUT/caelum_algebraic.stdout" 2> "$OUT/caelum_algebraic.stderr"
GF2_RC=$?
set -e
case "$GF2_RC" in
 10|20)
   printf 'route=CAELUM_GF2_POLYNOMIAL_PROOF\nresult=%s\n' "$GF2_RC" > "$OUT/status.txt"
   cat "$OUT/caelum_algebraic.stdout"
   ;;
 65)
   # Unrecognized 3-CNF is NOT certified; execute original native AXIOM SAT3.
   if [ "$MODE" = '--exact' ]; then
      set +e
      "$ROOT/bin/axiom_sat3.x86_64" --exact --journal "$OUT/qvm_cpu_rdseed.history" < "$INPUT" > "$OUT/sat.stdout" 2> "$OUT/sat.stderr"
      RC=$?
      set -e
   else
      set +e
      "$ROOT/bin/axiom_sat3.x86_64" --journal "$OUT/qvm_cpu_rdseed.history" < "$INPUT" > "$OUT/sat.stdout" 2> "$OUT/sat.stderr"
      RC=$?
      set -e
   fi
   printf 'route=AXIOM_NATIVE_GENERAL_FALLBACK\nresult=%s\n' "$RC" > "$OUT/status.txt"
   cat "$OUT/sat.stdout"
   case "$RC" in 0|10|20) ;; *) exit "$RC";; esac
   ;;
 *)
   echo "Structural prover rejected with non-eligibility error: $GF2_RC" >&2
   cat "$OUT/caelum_algebraic.stderr" >&2
   exit "$GF2_RC";;
esac
