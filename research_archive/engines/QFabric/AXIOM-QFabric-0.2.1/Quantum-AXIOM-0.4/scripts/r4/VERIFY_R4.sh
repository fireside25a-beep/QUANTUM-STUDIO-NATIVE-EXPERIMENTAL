#!/bin/sh
# Re-run exact R4 qualification with AXIOM ANF64 native builds; tests use
# independent oracles but are not runtime dependencies.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"
sh scripts/r3/build_native.sh
sh scripts/r4/build_native_path.sh
sh scripts/r4/build_optin_tableau.sh
(cd engine && sh security/VERIFY_RELEASE.sh)
python3 -B -W error tests/r3/test_native_ir.py
python3 -B -W error tests/r4_verify_exact_paths.py
python3 -B -W error tests/r4_verify_compiler.py
python3 -B -W error tests/r4_semantic_rejections.py
python3 -B -W error tests/r4/test_exact_paths.py
python3 -B -W error tests/r4/test_tableau_optin.py
printf 'PASS: R4 bounded native-source qualification. No full R2/R3 completion implied.\n'
