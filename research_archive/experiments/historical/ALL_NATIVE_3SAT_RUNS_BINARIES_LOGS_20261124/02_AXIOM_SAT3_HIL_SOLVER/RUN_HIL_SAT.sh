#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
 echo 'Usage: RUN_HIL_SAT.sh INPUT.cnf NEW_RUN_DIRECTORY [--exact]' >&2
 exit 2
fi
INPUT=$1
OUT=$2
MODE=${3:-}
if [ -e "$OUT" ]; then echo 'Refusing to overwrite existing run directory' >&2; exit 3; fi
if [ ! -r "$INPUT" ]; then echo 'DIMACS file unreadable' >&2; exit 2; fi
if [ -n "$MODE" ] && [ "$MODE" != '--exact' ]; then echo 'Unsupported mode' >&2; exit 2; fi
mkdir "$OUT"
"$ROOT/bin/anf_stage3.x86_64" < "$ROOT/programs/QVM_QENTROPY_CIRCUIT.anf" > "$OUT/qvm_program.seed"
"$ROOT/bin/quantum_machine.x86_64" < "$OUT/qvm_program.seed" > "$OUT/qvm_cpu_rdseed.history"
"$ROOT/bin/reverse_history.x86_64" < "$OUT/qvm_cpu_rdseed.history" > "$OUT/qvm_reversed.history"
"$ROOT/bin/reverse_history.x86_64" < "$OUT/qvm_reversed.history" > "$OUT/qvm_double_reversed.history"
cmp "$OUT/qvm_cpu_rdseed.history" "$OUT/qvm_double_reversed.history"
set +e
if [ "$MODE" = '--exact' ]; then
 "$ROOT/bin/axiom_sat3.x86_64" --exact --journal "$OUT/qvm_cpu_rdseed.history" < "$INPUT" > "$OUT/sat.stdout" 2> "$OUT/sat.stderr"
else
 "$ROOT/bin/axiom_sat3.x86_64" --journal "$OUT/qvm_cpu_rdseed.history" < "$INPUT" > "$OUT/sat.stdout" 2> "$OUT/sat.stderr"
fi
RESULT=$?
set -e
printf 'NATIVE_SAT_EXIT=%s\n' "$RESULT" > "$OUT/status.txt"
case "$RESULT" in
 10|20|0) cat "$OUT/sat.stdout"; cat "$OUT/sat.stderr" >&2 ;;
 *) cat "$OUT/sat.stderr" >&2; exit "$RESULT" ;;
esac
