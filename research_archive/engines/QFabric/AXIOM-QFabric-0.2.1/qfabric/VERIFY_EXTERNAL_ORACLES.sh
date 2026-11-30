#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
base=$(CDPATH= cd -- "$root/../Quantum-AXIOM-0.4" && pwd)
mkdir -p "$root/evidence"
sh "$root/REBUILD_ALL_NATIVE.sh" > "$root/evidence/FINAL_BUILD.log" 2>&1
python3 "$root/tests/verify_adapter_and_baseline.py" > "$root/evidence/FINAL_SOURCE_PROVENANCE.log" 2>&1
python3 "$root/tests/verify_qfabric.py" > "$root/evidence/FINAL_EXACT_QISA_TEST.log" 2>&1
python3 "$root/tests/verify_tableau.py" > "$root/evidence/FINAL_TABLEAU_TEST.log" 2>&1
python3 "$root/tests/verify_cpu_feedforward.py" > "$root/evidence/FINAL_CPU_FEEDFORWARD_TEST.log" 2>&1
python3 "$root/tests/verify_conditional_matrix.py" > "$root/evidence/FINAL_QISA_CONDITIONAL_MATRIX_TEST.log" 2>&1
(cd "$base/engine" && sh security/VERIFY_RELEASE.sh) > "$root/evidence/FINAL_SIGNED_ENGINE_TEST.log" 2>&1
(cd "$root/.." && sha256sum -c qfabric/evidence/BASELINE_NATIVE_HASHES.txt) > "$root/evidence/FINAL_NATIVE_SOURCE_IDENTITIES.log" 2>&1
(cd "$root/.." && sha256sum -c qfabric/release/BINARY_IDENTITIES.sha256) > "$root/evidence/FINAL_BINARY_IDENTITIES.log" 2>&1
printf '%s\n' 'PASS: QFabric self-host, native CPU-sourced classical feedforward, exact non-Clifford, RDSEED, 2048q opt-in tableau, signed baseline'
