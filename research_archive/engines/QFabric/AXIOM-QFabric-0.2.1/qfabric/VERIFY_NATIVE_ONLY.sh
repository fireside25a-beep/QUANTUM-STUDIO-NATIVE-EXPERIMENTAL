#!/bin/sh
# Native AXIOM QFabric build, execution, signed baseline checks. No C,
# C++, Rust, or Python interpreter is invoked in this qualification path.
set -eu
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
project=$(CDPATH= cd -- "$here/../Quantum-AXIOM-0.4" && pwd)
mkdir -p "$here/release/logs"
sh "$here/REBUILD_ALL_NATIVE.sh" > "$here/release/logs/NATIVE_ONLY_BUILD_AND_IDENTITIES.log" 2>&1
sh "$here/VERIFY_NATIVE_QISA_ONLY.sh" > "$here/release/logs/NATIVE_QISA_DIRECT_REPLAY.log" 2>&1
# Separately execute the preserved wide opt-in tableau and verify exact bytes.
"$here/bin/qfabric-tableau-2048.x86_64" > "$here/release/native_qisa/tableau_2048_native_recheck.qfr"
dd if="$here/release/native_qisa/tableau_2048_native_recheck.qfr" of="$here/release/native_qisa/tableau_actual_header" bs=1 count=72 status=none
dd if="$here/evidence/tableau_2048.qfr" of="$here/release/native_qisa/tableau_original_header" bs=1 count=72 status=none
cmp "$here/release/native_qisa/tableau_actual_header" "$here/release/native_qisa/tableau_original_header" > /dev/null
dd if="$here/release/native_qisa/tableau_2048_native_recheck.qfr" of="$here/release/native_qisa/tableau_actual_result" bs=1 skip=80 status=none
dd if="$here/evidence/tableau_2048.qfr" of="$here/release/native_qisa/tableau_original_result" bs=1 skip=80 status=none
cmp "$here/release/native_qisa/tableau_actual_result" "$here/release/native_qisa/tableau_original_result" > /dev/null
(cd "$project/engine" && sh security/VERIFY_RELEASE.sh) > "$here/release/logs/NATIVE_ONLY_SIGNED_G11.log" 2>&1
(cd "$here/.." && sha256sum -c qfabric/evidence/BASELINE_NATIVE_HASHES.txt) > "$here/release/logs/NATIVE_ONLY_BASELINE_HASHES.log" 2>&1
printf 'PASS: 9 native ANF64-Q binaries built; native branch/result, C37, RDSEED, mutation, opt-in 2048q tableau, signed baseline\n'
