#!/bin/sh
# R4.3: verify frozen signed G11 then ALL bounded R4 lanes + native CCZ/CCX.
# This is a test driver only. Production PATH execution never selects tableau.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"
sha256sum -c evidence/r4_3/SOURCE_PIN_SHA256SUMS > /dev/null
(cd engine && sh security/VERIFY_RELEASE.sh)
sh scripts/r4/VERIFY_R4.sh
# Four independent original ANF64 compiler constructors recompile the *changed*
# source to the SAME native PATH compiler and non-Clifford executor bytes.
for n in 0 1 2 3; do
  stage="$root/engine/native/selfhost/anf_stage$n.x86_64"
  "$stage" < build/r4/path_compiler.anf > "build/r4/axqir_path.g$n.x86_64"
  cmp "build/r4/axqir_path.g$n.x86_64" build/r4/axqir_path.x86_64
  "$stage" < build/r4/exact_paths.anf > "build/r4/exact_paths.g$n.x86_64"
  cmp "build/r4/exact_paths.g$n.x86_64" build/r4/exact_paths.x86_64
done
python3 -B -W error tests/r4_3/test_three_qubit_native.py
sha256sum -c evidence/r4_3/SOURCE_PIN_SHA256SUMS > /dev/null
# Bound source→binary qualification must NOT mutate signed original G11 content.
(cd engine && sh security/VERIFY_RELEASE.sh)
printf '%s\n' 'PASS R4.3: G11 signed inventory, R3/R4 regressions, 4-stage compiler determinism, native CCZ/CCX exact oracle. Full G11 extended historical suite separately tracked.'
