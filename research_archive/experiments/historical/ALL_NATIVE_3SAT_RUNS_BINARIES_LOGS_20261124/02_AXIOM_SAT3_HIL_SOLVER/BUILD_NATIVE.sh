#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ "$#" -ne 1 ]; then echo 'Usage: BUILD_NATIVE.sh NEW_BUILD_DIRECTORY' >&2; exit 2; fi
if [ -e "$1" ]; then echo 'Refusing existing build destination' >&2; exit 3; fi
mkdir "$1"
cat "$ROOT/native/anf64/01_input.anf" "$ROOT/native/anf64/02_walksat.anf" "$ROOT/native/anf64/03_dpll.anf" "$ROOT/native/anf64/04_seed.anf" "$ROOT/native/anf64/04_journal.anf" "$ROOT/native/anf64/04_utils.anf" "$ROOT/native/anf64/05_data.anf" > "$1/sat3_combined.anf"
"$ROOT/bin/anf_stage3.x86_64" < "$1/sat3_combined.anf" > "$1/axiom_sat3.x86_64"
chmod +x "$1/axiom_sat3.x86_64"
cmp "$ROOT/bin/axiom_sat3.x86_64" "$1/axiom_sat3.x86_64"
printf '%s\n' 'Native ANF64 compiler rebuild byte-identical: PASS'
