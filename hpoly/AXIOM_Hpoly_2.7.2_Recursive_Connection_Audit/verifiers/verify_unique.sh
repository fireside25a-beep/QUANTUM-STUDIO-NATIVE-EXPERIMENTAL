#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CADE="${CADICAL:-$ROOT/verifiers/bin/cadical-2.1.3-linux-x86_64}"
CAKE="${CAKELPR:-$ROOT/verifiers/bin/cake_lpr-linux-x86_64}"
OUT="${1:-$(mktemp -d)}"
mkdir -p "$OUT"
for n in $(seq 1 12); do
  d="$OUT/$n"; mkdir -p "$d"
  { printf 'p cnf %s %s\n' "$n" "$n"; for i in $(seq 1 "$n"); do printf -- '-%s 0\n' "$i"; done; } > "$d/unique.cnf"
  { printf 'p cnf %s %s\n' "$n" "$((n+1))"; for i in $(seq 1 "$n"); do printf -- '-%s 0\n' "$i"; done
    for i in $(seq 1 "$n"); do printf '%s ' "$i"; done; printf '0\n'; } > "$d/blocked.cnf"
  rc=0; "$CADE" --quiet "$d/unique.cnf" > "$d/sat.log" || rc=$?
  test "$rc" -eq 10; grep -q '^s SATISFIABLE' "$d/sat.log"
  rc=0; "$CADE" --quiet --no-binary --lrat "$d/blocked.cnf" "$d/blocked.lrat" > "$d/unsat.log" || rc=$?
  test "$rc" -eq 20; grep -q '^s UNSATISFIABLE' "$d/unsat.log"
  "$CAKE" "$d/blocked.cnf" "$d/blocked.lrat" > "$d/check.log" 2>&1
  grep -q 'VERIFIED UNSAT' "$d/check.log"
  printf 'PASS n=%s SAT and unique (blocking clause independently certified UNSAT)\n' "$n"
done
