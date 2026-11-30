#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CADE="${CADICAL:-$ROOT/verifiers/bin/cadical-2.1.3-linux-x86_64}"
CAKE="${CAKELPR:-$ROOT/verifiers/bin/cake_lpr-linux-x86_64}"
OUT="${1:-$(mktemp -d)}"
mkdir -p "$OUT"
# Variables: 1,2 input bits; 3,4 after X0; 5,6 after CNOT.
# Direct gate truth tables; no generator or class theorem is assumed.
for b in 0 1; do
  d="$OUT/$b"; mkdir -p "$d"
  {
    echo '-1 0'; echo '-2 0'
    echo '1 3 0'; echo '-1 -3 0'  # 3 = not 1
    echo '-2 4 0'; echo '2 -4 0'  # 4 = 2
    if [[ "$b" == 1 ]]; then
      echo '-3 5 0'; echo '3 -5 0'  # 5 = 3
      x=3; y=4; z=6                   # 6 = 3 xor 4
    else
      echo '-4 6 0'; echo '4 -6 0'  # 6 = 4
      x=3; y=4; z=5                   # 5 = 3 xor 4
    fi
    echo "$x $y -$z 0"; echo "-$x -$y -$z 0"
    echo "-$x $y $z 0"; echo "$x -$y $z 0"
  } > "$d/clauses"
  { echo 'p cnf 6 12'; cat "$d/clauses"; } > "$d/circuit.cnf"
  { echo 'p cnf 6 13'; cat "$d/clauses"; if [[ "$b" == 1 ]]; then echo '-6 0'; else echo '6 0'; fi; } > "$d/wrong-output.cnf"
  rc=0; "$CADE" --quiet "$d/circuit.cnf" > "$d/model.log" || rc=$?
  test "$rc" -eq 10
  rc=0; "$CADE" --quiet --no-binary --lrat "$d/wrong-output.cnf" "$d/wrong-output.lrat" > "$d/unsat.log" || rc=$?
  test "$rc" -eq 20
  "$CAKE" "$d/wrong-output.cnf" "$d/wrong-output.lrat" > "$d/check.log" 2>&1
  grep -q 'VERIFIED UNSAT' "$d/check.log"
  echo "PASS decisionCircuit bit=$b: actual constraints SAT, wrong output independently certified UNSAT"
done
