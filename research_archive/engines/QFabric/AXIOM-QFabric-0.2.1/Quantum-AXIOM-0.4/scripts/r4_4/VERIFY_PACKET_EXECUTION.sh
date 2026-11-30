#!/bin/sh
# Real ANF64 native emitter -> emitted AXQP03 packet -> native checked
# phase-Walsh theorem executor -> exact AXHC result. No foreign simulators.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
b="$root/build/r4_4"
mkdir -p "$b/packet_cases" "$root/evidence/r4_4"
compiler="$root/engine/native/selfhost/anf_stage3.x86_64"
cat "$root/native/hidden_shift_bent/emitter_input.anf" "$root/native/hidden_shift_bent/emitter_gates.anf" \
    "$root/native/hidden_shift_bent/parse_helpers.anf" "$root/native/hidden_shift_bent/error_message.anf" \
    "$root/native/hidden_shift_bent/emitter_storage.anf" > "$b/axhs_emitter.anf"
"$compiler" < "$b/axhs_emitter.anf" > "$b/axhs_emitter.rebuilt.x86_64"
chmod +x "$b/axhs_emitter.rebuilt.x86_64"
cat "$root/native/hidden_shift_bent/bent_engine.anf" "$root/native/hidden_shift_bent/parse_helpers.anf" \
    "$root/native/hidden_shift_bent/error_message.anf" "$root/native/hidden_shift_bent/storage.anf" > "$b/phase_walsh.anf"
"$compiler" < "$b/phase_walsh.anf" > "$b/phase_walsh.rebuilt.x86_64"
chmod +x "$b/phase_walsh.rebuilt.x86_64"
cat "$root/native/hidden_shift_bent/packet_executor.anf" "$root/native/hidden_shift_bent/packet_executor_helpers.anf" \
    "$root/native/hidden_shift_bent/packet_support.anf" "$root/native/hidden_shift_bent/error_message.anf" \
    "$root/native/hidden_shift_bent/packet_executor_storage.anf" > "$b/packet_executor.anf"
"$compiler" < "$b/packet_executor.anf" > "$b/packet_executor.rebuilt.x86_64"
chmod +x "$b/packet_executor.rebuilt.x86_64"
# Refuse stale canonical binaries. Old versions are preserved, not executed.
for unit in axhs_emitter phase_walsh packet_executor; do
    cmp "$b/${unit}.rebuilt.x86_64" "$b/${unit}.x86_64" || {
        echo "FAIL canonical executable not source-linked: $unit" >&2; exit 1;
    }
done
# Rebuilding same native compiler inputs must be bit-identical.
"$compiler" < "$b/axhs_emitter.anf" > "$b/axhs_emitter.second_build.x86_64"
cmp "$b/axhs_emitter.rebuilt.x86_64" "$b/axhs_emitter.second_build.x86_64"
# The old checkpoint emitter binary was not built from its latest combined
# source. Do NOT count a stale executable as current or silently overwrite it.
cmp "$b/phase_walsh.rebuilt.x86_64" "$b/phase_walsh.x86_64"
printf 'PASS native ANF64 emitter deterministic double build and symbolic source identity\n'
for spec in \
    '4 5 3 0' \
    '6 43 5 1' \
    '8 146 12 2' \
    '30 456789123 32767 4095' \
    '56 123456789 268435455 67108863' \
    '56 36028797018963968 134217728 33554432' \
    '56 0 1 1' ; do
    set -- $spec
    n=$1 s=$2 t=$3 c=$4
    printf 'AXHS 1 %s %s %s %s\n' "$n" "$s" "$t" "$c" > "$b/packet_cases/source_${n}_${s}.axhs"
    "$b/axhs_emitter.rebuilt.x86_64" < "$b/packet_cases/source_${n}_${s}.axhs" > "$b/packet_cases/packet_${n}_${s}.axqp"
    "$b/packet_executor.rebuilt.x86_64" < "$b/packet_cases/packet_${n}_${s}.axqp" > "$b/packet_cases/packet_${n}_${s}.axhc"
    "$b/phase_walsh.rebuilt.x86_64" < "$b/packet_cases/source_${n}_${s}.axhs" > "$b/packet_cases/family_${n}_${s}.axhc"
    set -- $(od -An -tu8 -w8 -v "$b/packet_cases/packet_${n}_${s}.axhc")
    [ "$2" = "$n" ] && [ "$3" = "$s" ] && [ "${10}" = 0 ] && [ "${11}" = 1 ] && [ "${12}" = 1 ] && [ "${13}" = 2 ] && [ "${14}" = "$s" ] || {
        echo "FAIL native packet certificate for width $n shift $s: $*" >&2; exit 1;
    }
    # Existing symbolic lane must agree with the packet-produced result,
    # arithmetic and gate counters; different family IDs/hashes are expected.
    set -- $(od -An -tu8 -w8 -v "$b/packet_cases/family_${n}_${s}.axhc")
    [ "$2" = "$n" ] && [ "$3" = "$s" ] && [ "${10}" = 0 ] && [ "${11}" = 1 ] || exit 1
    head -c 96 "$b/packet_cases/packet_${n}_${s}.axhc" > "$b/packet_cases/packet_first96"
    head -c 96 "$b/packet_cases/family_${n}_${s}.axhc" > "$b/packet_cases/family_first96"
    cmp "$b/packet_cases/packet_first96" "$b/packet_cases/family_first96" || {
        echo "FAIL packet vs symbolic core certificate fields n=$n s=$s" >&2; exit 1;
    }
    echo "PASS actual packet execution: n=$n shift=$s non-Clifford masks=$t,$c"
done
# Sweep all even supported widths, with dynamic masks and deterministic shifts.
# This executes each generated packet; it is not a canned table of outcomes.
width_cases=0
n=4
while [ "$n" -le 56 ]; do
    m=$((n/2))
    limit=$(((1 << n)-1))
    s=$(((n*81791 + 1234567) & limit))
    t=$(((1 << m)-1))
    c=$(((1 << (m-2))-1))
    printf 'AXHS 1 %s %s %s %s\n' "$n" "$s" "$t" "$c" | \
        "$b/axhs_emitter.rebuilt.x86_64" > "$b/packet_cases/sweep.axqp"
    "$b/packet_executor.rebuilt.x86_64" < "$b/packet_cases/sweep.axqp" > "$b/packet_cases/sweep.axhc"
    set -- $(od -An -tu8 -w8 -v "$b/packet_cases/sweep.axhc")
    [ "$2" = "$n" ] && [ "$3" = "$s" ] && [ "${11}" = 1 ] && [ "${12}" = 1 ] || {
        echo "FAIL width sweep n=$n s=$s" >&2; exit 1;
    }
    n=$((n+2)); width_cases=$((width_cases+1))
done
[ "$width_cases" -eq 27 ] || exit 1
printf 'PASS 27 native circuit widths: every even n from 4 to 56\n'
# Bounded generic native PATH executor consumes the *same emitted packet*,
# independently of the specialized theorem executor, for H<=20.
for case in '4 5 64' '6 43 512'; do
    set -- $case; n=$1 s=$2 expected=$3
    "$root/build/r4/exact_paths.x86_64" < "$b/packet_cases/packet_${n}_${s}.axqp" > "$b/packet_cases/direct_${n}_${s}.axqr"
    set -- $(dd if="$b/packet_cases/direct_${n}_${s}.axqr" bs=1 skip=64 count=32 2>/dev/null | od -An -td8 -w8 -v)
    [ "$1" = "$expected" ] && [ "$2" = 0 ] && [ "$3" = 0 ] && [ "$4" = 0 ] || {
        echo "FAIL native generic PATH disagrees with circuit packet n=$n s=$s" >&2; exit 1;
    }
done
printf 'PASS bounded independent native exact-amplitude executor reads identical gate packet\n'
# Version 2 gives explicit dual parameters; matched dual is accepted,
# a mismatched dual may be encoded by emitter but MUST fail execution.
printf '%s\n' 'AXHS 2 56 123456789 268435455 67108863 268435455 67108863 268435455' | \
    "$b/axhs_emitter.rebuilt.x86_64" > "$b/packet_cases/dual_matching.axqp"
"$b/packet_executor.rebuilt.x86_64" < "$b/packet_cases/dual_matching.axqp" > "$b/packet_cases/dual_matching.axhc"
printf '%s\n' 'AXHS 2 56 123456789 268435455 67108863 268435455 67108862 268435455' | \
    "$b/axhs_emitter.rebuilt.x86_64" > "$b/packet_cases/dual_mismatch.axqp"
if "$b/packet_executor.rebuilt.x86_64" < "$b/packet_cases/dual_mismatch.axqp" > "$b/packet_cases/reject.bin" 2>/dev/null; then
    echo 'FAIL accepted incompatible dual CCZ phases' >&2; exit 1
fi
[ ! -s "$b/packet_cases/reject.bin" ] || exit 1
printf 'PASS independently encoded dual equivalence and refusal\n'
# Explicit alternate query mode 3 must compile a true different-target
# native packet, with the same canonical bytes as a checksum-refreshed query.
printf '%s\n' 'AXHS 3 56 123456789 268435455 67108863 123456788' | \
    "$b/axhs_emitter.rebuilt.x86_64" > "$b/packet_cases/query_other_native.axqp"
"$b/packet_executor.rebuilt.x86_64" < "$b/packet_cases/query_other_native.axqp" > "$b/packet_cases/query_other_native.axhc"
set -- $(od -An -tu8 -w8 -v "$b/packet_cases/query_other_native.axhc")
[ "${11}" = 0 ] && [ "${14}" = 123456788 ] || exit 1
printf 'PASS native alternate queried basis executes with exact zero result\n'
# Mutate the native packet; Python only edits bytes and recomputes FNV; it
# does not model a quantum system or contribute to any native execution path.
python "$root/scripts/r4_4/packet_cases.py" "$b/packet_cases/packet_56_123456789.axqp" "$b/packet_cases" \
    > "$b/packet_cases/generation_receipt.txt"
"$b/packet_executor.rebuilt.x86_64" < "$b/packet_cases/query_other.axqp" > "$b/packet_cases/query_other.axhc"
set -- $(od -An -tu8 -w8 -v "$b/packet_cases/query_other.axhc")
[ "$2" = 56 ] && [ "$3" = 123456789 ] && [ "${11}" = 0 ] && [ "${12}" = 1 ] && [ "${14}" = 123456788 ] || {
    echo 'FAIL unrelated amplitude query did not yield exactly zero' >&2;exit 1;
}
invalid=0
for f in "$b/packet_cases"/first_h_changed.axqp "$b/packet_cases"/tdg_to_t.axqp \
    "$b/packet_cases"/t_to_s.axqp "$b/packet_cases"/final_h_to_x.axqp \
    "$b/packet_cases"/ccz_duplicate_operand.axqp "$b/packet_cases"/reordered_h.axqp \
    "$b/packet_cases"/dual_cz_operand.axqp "$b/packet_cases"/trailing_gate.axqp \
    "$b/packet_cases"/reserved_header.axqp "$b/packet_cases"/odd_width.axqp; do
    if "$b/packet_executor.rebuilt.x86_64" < "$f" > "$b/packet_cases/reject.bin" 2>/dev/null; then
        echo "FAIL checksum-valid malformed packet accepted: $f" >&2;exit 1;
    fi
    [ ! -s "$b/packet_cases/reject.bin" ] || { echo 'FAIL refusal emitted result';exit 1; }
    invalid=$((invalid+1))
done
[ "$invalid" = 10 ] || exit 1
printf 'PASS: 10 checksum-valid semantic refusals + incompatible dual + mismatched target null-amplitude\n'
echo 'PASS: R4.4.1 native gate-packet -> theorem executor vertical run'
