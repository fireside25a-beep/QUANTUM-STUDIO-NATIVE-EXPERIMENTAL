#!/bin/sh
# Complete foreground verification. Run from Quantum AXIOM 0.4 release root.
set -eu
base=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
root="$base"
logs="$base/QUALIFICATION"
mkdir -p "$logs"
(cd "$root" && sh scripts/r4_6_2/BUILD_NATIVE_IQFT.sh) > "$logs/FINAL_FRESH_IQFT_BUILD.log" 2>&1
python3 "$logs/VERIFY_IQFT_NATIVE.py" > "$logs/FINAL_EXISTING_FINE_IQFT_TEST.log" 2>&1
python3 "$logs/VERIFY_IQFT_BINARY_NATIVE.py" > "$logs/FINAL_ARBITRARY_STATE_IQFT_TEST.log" 2>&1
python3 "$logs/VERIFY_IQFT_BINARY_WIDTHS.py" > "$logs/FINAL_ALL_WIDTHS_TEST.log" 2>&1
python3 "$logs/VERIFY_DUAL_NATIVE_IQFT.py" > "$logs/FINAL_DUAL_NATIVE_ALGORITHMS.log" 2>&1
python3 "$logs/VERIFY_PLAQUETTE_NATIVE.py" > "$logs/FINAL_PLAQUETTE_TEST.log" 2>&1
(cd "$base" && sh RUN_ALL_QUALIFICATION.sh) > "$logs/FINAL_INHERITED_REGRESSIONS.log" 2>&1
(cd "$root/engine" && sh security/VERIFY_RELEASE.sh) > "$logs/FINAL_SIGNED_ENGINE_CHECK.log" 2>&1
printf '%s\n' 'PASS: R4.6.2 native gate IQFT + native FFT IQFT + 20q arbitrary states + 3072-site plaquette measurements + R4.5.1/G11/R4.3/R4.4 qualification'
