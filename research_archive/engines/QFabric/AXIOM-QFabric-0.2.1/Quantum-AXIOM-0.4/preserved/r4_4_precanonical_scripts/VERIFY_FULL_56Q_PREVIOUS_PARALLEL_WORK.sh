#!/bin/sh
# Pure native AXIOM/ANF64 production compiler, executor and packet interpreter.
# Shell only drives native executables and validates recorded outputs.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"
build=build/r4_4
mkdir -p "$build" evidence/r4_4
sh scripts/r4_4/VERIFY_56Q.sh
# Compile native AXQP03 generator directly through the frozen ANF64 compiler.
cat native/hidden_shift_bent/emitter_input.anf \
    native/hidden_shift_bent/emitter_gates.anf \
    native/hidden_shift_bent/mask_helper.anf \
    native/hidden_shift_bent/parse_helpers.anf \
    native/hidden_shift_bent/error_message.anf \
    native/hidden_shift_bent/emitter_storage.anf > "$build/axhs_emitter.anf"
engine/native/selfhost/anf_stage3.x86_64 < "$build/axhs_emitter.anf" > "$build/axhs_emitter.x86_64"
chmod +x "$build/axhs_emitter.x86_64"
# Compile separate native semantic packet reader; no C/Python implementation.
cat native/hidden_shift_bent/packet_executor.anf \
    native/hidden_shift_bent/packet_phase_output.anf \
    native/hidden_shift_bent/mask_helper.anf \
    native/hidden_shift_bent/popcount_helper.anf \
    native/hidden_shift_bent/packet_write_support.anf \
    native/hidden_shift_bent/packet_storage.anf > "$build/packet_executor.anf"
engine/native/selfhost/anf_stage3.x86_64 < "$build/packet_executor.anf" > "$build/packet_executor.x86_64"
chmod +x "$build/packet_executor.x86_64"
# Freeze-check all original compiler generations G0/G1/G2/G3.
for source in phase_walsh axhs_emitter packet_executor; do
    for gen in 0 1 2 3; do
        engine/native/selfhost/anf_stage${gen}.x86_64 < "$build/${source}.anf" > "$build/${source}.g${gen}.x86_64"
        cmp "$build/${source}.g${gen}.x86_64" "$build/${source}.x86_64"
    done
done
printf 'PASS: three new ANF64 executables byte-identical across G0/G1/G2/G3\n'
# Full 56-qubit circuit, including 168 H, T, TDG, CZ, CCZ and secret X.
printf 'AXHS 1 56 123456789 268435455 67108863\n' > "$build/56q.axhs"
"$build/axhs_emitter.x86_64" < "$build/56q.axhs" > "$build/56q.axqp"
"$build/packet_executor.x86_64" < "$build/56q.axqp" > "$build/56q.axhc"
[ "$(wc -c < "$build/56q.axqp")" -eq 11720 ]
[ "$(wc -c < "$build/56q.axhc")" -eq 128 ]
set -- $(od -An -tu8 -w8 -v "$build/56q.axhc")
[ "$2" = 56 ] && [ "$3" = 123456789 ] && [ "$6" = 168 ] && \
[ "$7" = 56 ] && [ "$8" = 56 ] && [ "$9" = 52 ] && \
[ "${10}" = 0 ] && [ "${11}" = 1 ] && [ "${12}" = 1 ] && \
[ "${13}" = 2 ] || { echo 'FAIL 56q native packet result' >&2; exit 1; }
printf 'PASS: 56q 364-gate native packet -> exact symbolic non-Clifford circuit execution\n'
# Distinct wrong target: same actual 56q unitary, exact zero amplitude.
printf 'AXHS 3 56 123456789 268435455 67108863 123456788\n' | \
    "$build/axhs_emitter.x86_64" > "$build/56q_wrong_target.axqp"
"$build/packet_executor.x86_64" < "$build/56q_wrong_target.axqp" > "$build/56q_wrong_target.axhc"
set -- $(od -An -tu8 -w8 -v "$build/56q_wrong_target.axhc")
[ "${11}" = 0 ] && [ "${13}" = 2 ] && [ "${14}" = 123456788 ] || {
    echo 'FAIL 56q off-target amplitude not exactly zero' >&2; exit 1;
}
printf 'PASS: 56q wrong target exact zero amplitude\n'
# High-order secret bits exercise both halves of the 56-qubit register,
# including bit 55, rather than only the small demonstration secret.
for spec in \
    '56 36028797018963968 268435455 67108863' \
    '56 46658809353870199 268435455 67108863'; do
    set -- $spec
    n=$1; secret=$2; t=$3; c=$4
    printf 'AXHS 1 %s %s %s %s\n' "$n" "$secret" "$t" "$c" | \
        "$build/axhs_emitter.x86_64" > "$build/high_${secret}.axqp"
    "$build/packet_executor.x86_64" < "$build/high_${secret}.axqp" > "$build/high_${secret}.axhc"
    set -- $(od -An -tu8 -w8 -v "$build/high_${secret}.axhc")
    [ "$2" = 56 ] && [ "$3" = "$secret" ] && [ "${11}" = 1 ] && [ "${13}" = 2 ] || {
        echo "FAIL high-order 56-bit secret=$secret" >&2; exit 1;
    }
    query=$(( secret ^ 36028797018963968 ))
    printf 'AXHS 3 %s %s %s %s %s\n' "$n" "$secret" "$t" "$c" "$query" | \
        "$build/axhs_emitter.x86_64" > "$build/high_wrong_${secret}.axqp"
    "$build/packet_executor.x86_64" < "$build/high_wrong_${secret}.axqp" > "$build/high_wrong_${secret}.axhc"
    set -- $(od -An -tu8 -w8 -v "$build/high_wrong_${secret}.axhc")
    [ "$3" = "$secret" ] && [ "${11}" = 0 ] && [ "${14}" = "$query" ] || {
        echo "FAIL high-order 56-bit off-target secret=$secret" >&2; exit 1;
    }
done
printf 'PASS: 56q high-order secret and off-target amplitudes verified\n'
# Independent original ANF64 path compiler packet equality and execution.
for spec in '4 5 3 0' '4 9 1 0' '6 43 5 1' '6 7 7 1'; do
    set -- $spec
    n=$1; s=$2; t=$3; c=$4
    src="$build/compare_${n}_${s}_${s}.axqir"
    printf 'AXHS 1 %s %s %s %s\n' "$n" "$s" "$t" "$c" | \
        "$build/axhs_emitter.x86_64" > "$build/native_emitter_${n}_${s}.axqp"
    build/r4/axqir_path.x86_64 < "$src" > "$build/native_compiler_${n}_${s}.axqp"
    cmp "$build/native_emitter_${n}_${s}.axqp" "$build/native_compiler_${n}_${s}.axqp"
    build/r4/exact_paths.x86_64 < "$build/native_emitter_${n}_${s}.axqp" > "$build/native_general_${n}_${s}.axqr"
    "$build/packet_executor.x86_64" < "$build/native_emitter_${n}_${s}.axqp" > "$build/native_symbolic_${n}_${s}.axhc"
    set -- $(od -An -tu8 -w8 -v "$build/native_symbolic_${n}_${s}.axhc")
    [ "${11}" = 1 ] && [ "${13}" = 2 ] || { echo 'FAIL small packet proof' >&2; exit 1; }
    printf 'PASS: %sq native packet byte-identical and native general exact execution\n' "$n"
done
# Corrupt checksummed native packet: no output allowed.
cp "$build/56q.axqp" "$build/56q_corrupt.axqp"
printf '\377' | dd of="$build/56q_corrupt.axqp" bs=1 seek=77 count=1 conv=notrunc 2>/dev/null
if "$build/packet_executor.x86_64" < "$build/56q_corrupt.axqp" > "$build/corrupt_result"; then
    echo 'FAIL corrupt packet accepted' >&2; exit 1
fi
[ ! -s "$build/corrupt_result" ] || { echo 'FAIL corrupt packet emitted result' >&2; exit 1; }
printf 'PASS: corrupt record rejected\n'
# All three phase types get independently mismatched but *checksum-valid*
# packets. Semantic refusal must NOT rely on the integrity hash.
for record in \
    'AXHS 2 56 123456789 268435455 67108863 268435454 67108863 268435455' \
    'AXHS 2 56 123456789 268435455 67108863 268435455 67108862 268435455' \
    'AXHS 2 56 123456789 268435455 67108863 268435455 67108863 268435454'; do
    printf '%s\n' "$record" | "$build/axhs_emitter.x86_64" > "$build/mismatch.axqp"
    if "$build/packet_executor.x86_64" < "$build/mismatch.axqp" > "$build/mismatch.axhc"; then
        echo 'FAIL checksum-valid phase mismatch accepted' >&2; exit 1
    fi
    [ ! -s "$build/mismatch.axhc" ] || { echo 'FAIL mismatch produced false answer' >&2; exit 1; }
done
printf 'PASS: checksum-valid mismatched T/CCZ/CZ dual phases rejected\n'
# Prove version-1 bounded non-Clifford PATH cannot run 56 H by silently
# escalating its budget, while the special ANF64 exact lane handles this family.
if build/r4/exact_paths.x86_64 < "$build/56q.axqp" > "$build/generic_56q.axqr"; then
    echo 'FAIL generic budget silently bypassed' >&2; exit 1
fi
[ ! -s "$build/generic_56q.axqr" ] || { echo 'FAIL generic refused with bytes' >&2; exit 1; }
printf 'PASS: old generic H budget strictly enforced (no silent fallback)\n'
printf 'PASS R4.4: native 56q phase-Walsh packet route qualified only for certified bent family\n'
