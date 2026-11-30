#!/bin/sh
# Actual production executables: all quantum execution uses native ANF64 ELF.
# Shell produces test circuit text and examines binary outputs only.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
build="$root/build/r4_4"
mkdir -p "$build"
cat "$root/native/hidden_shift_bent/bent_engine.anf" \
    "$root/native/hidden_shift_bent/parse_helpers.anf" \
    "$root/native/hidden_shift_bent/error_message.anf" \
    "$root/native/hidden_shift_bent/storage.anf" > "$build/phase_walsh.anf"
"$root/engine/native/selfhost/anf_stage3.x86_64" < "$build/phase_walsh.anf" > "$build/phase_walsh.x86_64"
chmod +x "$build/phase_walsh.x86_64"
sh "$root/scripts/r4/build_native_path.sh" >/dev/null
# Family-qualified, finite symbolic Fourier execution at 56 qubits.
printf '%s\n' 'AXHS 1 56 123456789 268435455 67108863' | \
    "$build/phase_walsh.x86_64" > "$build/family_56q.axhc"
# Gate counters and result are derived by the native executable.
set -- $(od -An -tu8 -w8 -v "$build/family_56q.axhc")
[ "$2" = 56 ] && [ "$3" = 123456789 ] && [ "$6" = 168 ] && \
[ "$7" = 56 ] && [ "$8" = 56 ] && [ "$9" = 52 ] && \
[ "${10}" = 0 ] && [ "${11}" = 1 ] && [ "${12}" = 1 ] || {
    echo 'FAIL 56q family certificate fields' >&2; exit 1;
}
printf 'PASS: native 56q family-qualified symbolic certificate\n'
# Refuse invalid program grammar, masks, widths and empty non-Clifford masks.
for line in 'AXHS 1 55 0 1 1' 'AXHS 1 56 0 0 1' 'AXHS 1 56 0 1 0' \
    'AXHS 1 56 72057594037927936 1 1' 'AXHS 1 56 0 268435456 1' \
    'AXHS 1 56 0 1 67108864' 'AXHS 1 56 1 1 1 EXTRA' 'INVALID 1 56 0 1 1'; do
    if printf '%s\n' "$line" | "$build/phase_walsh.x86_64" > "$build/should_reject.axhc" 2>/dev/null; then
        echo "FAIL accepted invalid $line" >&2; exit 1
    fi
    [ ! -s "$build/should_reject.axhc" ] || { echo 'FAIL rejection emitted output' >&2; exit 1; }
done
printf 'PASS: native negative-input cases\n'
# Construct a genuine AXQIR2 non-Clifford circuit for a bounded independent
# differential test.  The native PATH compiler and executor evaluate its
# amplitudes; this shell function does NOT simulate quantum states.
write_circuit() {
    n=$1; shift=$2; tmask=$3; cmask=$4; target=$5; output=$6
    m=$(( n / 2 ))
    ct=0; i=0
    while [ "$i" -lt "$n" ]; do
        if [ $(( (target >> i) & 1 )) -eq 1 ]; then ct=$((ct+1)); fi
        i=$((i+1))
    done
    {
        printf 'AXQIR 2 PATH %s %s\n' "$n" "$ct"
        i=0
        while [ "$i" -lt "$n" ]; do
            if [ $(( (target >> i) & 1 )) -eq 1 ]; then printf 'TARGET %s\n' "$i"; fi
            i=$((i+1))
        done
        i=0; while [ "$i" -lt "$n" ]; do printf 'H %s 0 0\n' "$i"; i=$((i+1)); done
        i=0; while [ "$i" -lt "$n" ]; do
            if [ $(( (shift >> i) & 1 )) -eq 1 ]; then printf 'X %s 0 0\n' "$i"; fi
            i=$((i+1))
        done
        i=0; while [ "$i" -lt "$m" ]; do
            printf 'CZ %s %s 0\n' "$i" "$((i+m))"
            i=$((i+1))
        done
        i=0; while [ "$i" -lt "$m" ]; do
            if [ $(( (tmask >> i) & 1 )) -eq 1 ]; then printf 'T %s 0 0\n' "$((i+m))"; fi
            i=$((i+1))
        done
        i=0; while [ "$i" -lt $((m-2)) ]; do
            if [ $(( (cmask >> i) & 1 )) -eq 1 ]; then
                printf 'CCZ %s %s %s\n' "$((i+m))" "$((i+m+1))" "$((i+m+2))"
            fi
            i=$((i+1))
        done
        i=0; while [ "$i" -lt "$n" ]; do
            if [ $(( (shift >> i) & 1 )) -eq 1 ]; then printf 'X %s 0 0\n' "$i"; fi
            i=$((i+1))
        done
        i=0; while [ "$i" -lt "$n" ]; do printf 'H %s 0 0\n' "$i"; i=$((i+1)); done
        i=0; while [ "$i" -lt "$m" ]; do
            printf 'CZ %s %s 0\n' "$i" "$((i+m))"
            i=$((i+1))
        done
        i=0; while [ "$i" -lt "$m" ]; do
            if [ $(( (tmask >> i) & 1 )) -eq 1 ]; then printf 'TDG %s 0 0\n' "$i"; fi
            i=$((i+1))
        done
        i=0; while [ "$i" -lt $((m-2)) ]; do
            if [ $(( (cmask >> i) & 1 )) -eq 1 ]; then
                printf 'CCZ %s %s %s\n' "$i" "$((i+1))" "$((i+2))"
            fi
            i=$((i+1))
        done
        i=0; while [ "$i" -lt "$n" ]; do printf 'H %s 0 0\n' "$i"; i=$((i+1)); done
        printf 'END\n'
    } > "$output"
}
# 4q is small enough for generic exact H-branch enumeration; both the
# correct target and one wrong target are checked against amplitude coefficients.
# 6q includes genuine T and CCZ, not just a Clifford subcase.
for spec in '4 5 3 0' '4 9 1 0' '6 43 5 1' '6 7 7 1'; do
    set -- $spec
    n=$1; s=$2; t=$3; c=$4
    printf 'AXHS 1 %s %s %s %s\n' "$n" "$s" "$t" "$c" | \
        "$build/phase_walsh.x86_64" > "$build/small_${n}_${s}.axhc"
    for target in "$s" "$((s ^ 1))"; do
        write_circuit "$n" "$s" "$t" "$c" "$target" "$build/compare_${n}_${s}_${target}.axqir"
        "$root/build/r4/axqir_path.x86_64" < "$build/compare_${n}_${s}_${target}.axqir" > "$build/compare.axqp"
        "$root/build/r4/exact_paths.x86_64" < "$build/compare.axqp" > "$build/compare.axqr"
        set -- $(dd if="$build/compare.axqr" bs=1 skip=64 count=32 2>/dev/null | od -An -td8 -w8 -v)
        if [ "$target" -eq "$s" ]; then
            expected=$((1 << (3*n/2)))
            [ "$1" -eq "$expected" ] && [ "$2" -eq 0 ] && [ "$3" -eq 0 ] && [ "$4" -eq 0 ] || {
                echo "FAIL: native exact PATH expected peak for n=$n s=$s target=$target got $*" >&2; exit 1;
            }
        else
            [ "$1" -eq 0 ] && [ "$2" -eq 0 ] && [ "$3" -eq 0 ] && [ "$4" -eq 0 ] || {
                echo "FAIL: native exact PATH expected null for n=$n s=$s target=$target got $*" >&2; exit 1;
            }
        fi
    done
    printf 'PASS: n=%s secret=%s native symbolic versus native exact PATH\n' "$n" "$s"
done
printf 'PASS: R4.4 qualified 56q symbolic lane / bounded independent native oracle\n'
