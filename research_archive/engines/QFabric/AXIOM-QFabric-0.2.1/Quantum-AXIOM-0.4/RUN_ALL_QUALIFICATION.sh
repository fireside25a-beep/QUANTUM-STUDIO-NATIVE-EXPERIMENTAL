#!/bin/sh
set -eu
base=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
root="$base"
evidence="$base/QUALIFICATION"
mkdir -p "$evidence"
(cd "$root" && sh scripts/r4_5/BUILD_STATE.sh && sh scripts/r4_5/BUILD_RESONANCE.sh && sh scripts/r4_5/BUILD_SPIN.sh && sh scripts/r4_5/BUILD_QVU_TRACE.sh) > "$evidence/FRESH_NATIVE_REBUILD.log" 2>&1
for i in 0 1 2 3; do
 "$root/engine/native/selfhost/anf_stage${i}.x86_64" < "$root/build/r4_5/state_compiler.full.anf" > "$root/build/r4_5/state_compiler.g${i}.x86_64"
 "$root/engine/native/selfhost/anf_stage${i}.x86_64" < "$root/build/r4_5/exact_state.full.anf" > "$root/build/r4_5/exact_state.g${i}.x86_64"
 cmp "$root/build/r4_5/state_compiler.g${i}.x86_64" "$root/build/r4_5/state_compiler.x86_64"
 cmp "$root/build/r4_5/exact_state.g${i}.x86_64" "$root/build/r4_5/exact_state.x86_64"
 echo "PASS R4.5 native generation $i compiler+executor"
done > "$evidence/FRESH_SELFHOST_IDENTITY.log"
python3 "$evidence/verify_axqm_native.py" > "$evidence/FRESH_STATE_TESTS.log"
python3 "$evidence/verify_resonance_native.py" > "$evidence/FRESH_RESONANCE_TESTS.log"
for mode in 1 2; do
 printf 'SPIN %s 0\n' "$mode" | "$root/build/r4_5/spin_emitter.x86_64" > "$evidence/spin_mode${mode}.axqs"
 "$root/build/r4_5/spin_tableau.x86_64" < "$evidence/spin_mode${mode}.axqs" > "$evidence/spin_mode${mode}.axqo"
 "$root/build/r4_5/spin_render.x86_64" < "$evidence/spin_mode${mode}.axqo" > "$evidence/SPIN_MODE${mode}_MEASURED.PPM"
done
python3 "$evidence/verify_spin_native.py" > "$evidence/FRESH_SPIN_TESTS.log"
"$root/engine/native/dense/bin/native_q_execute" "$root/build/r4_5/phase_estimate.qvb" "$evidence/QVU_REPLAY_ZEROS.u32le" --trace > "$evidence/QVU_PHASE_FRESH_NATIVE_TRACE.log"
{ printf 'PHASE 2 32\n'; cat "$evidence/QVU_PHASE_FRESH_NATIVE_TRACE.log"; } | "$root/build/r4_5/qvu_trace.x86_64" > "$evidence/QVU_TRACE_AUTOLINKED_PERIOD.axrs"
printf 'RESONANCE 1 2 1 32\n' | "$root/build/r4_5/resonance.x86_64" > "$evidence/RES_NATIVE_DIRECT_2_1_32.axrs"
cmp "$evidence/QVU_TRACE_AUTOLINKED_PERIOD.axrs" "$evidence/RES_NATIVE_DIRECT_2_1_32.axrs"
python3 "$evidence/verify_trace_bridge.py" > "$evidence/FRESH_QVU_TRACE_TESTS.log"
(cd "$root" && sh scripts/r4_3/VERIFY_R4_3.sh) > "$evidence/FRESH_R4_3_REGRESSION.log" 2>&1
(cd "$root" && sh scripts/r4_4/VERIFY_FULL_56Q.sh) > "$evidence/FRESH_R4_4_56Q_REGRESSION.log" 2>&1
(cd "$root" && sha256sum -c evidence/r4_3/SOURCE_PIN_SHA256SUMS && cd engine && sh security/VERIFY_RELEASE.sh) > "$evidence/FRESH_ORIGINAL_PINS.log" 2>&1
printf '%s\n' 'PASS R4.5.1: ANF64 native compiler+exact state, all 25 ops, SpinLiquid modes 1/2, Resonance arithmetic, native measured phase bridge, G11/R4.3/R4.4 inheritance'
