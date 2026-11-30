#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
OUT=test_out/native_interface
rm -rf "$OUT"
mkdir -p "$OUT"
./build/vinevm demo "$OUT" >"$OUT/demo.log"
./build/vinevm inspect "$OUT/vine_state.bin" >"$OUT/inspect_before.log"
grep -q '^VINE_VM_STATUS ' "$OUT/inspect_before.log"
grep -q 'logical_time=2' "$OUT/inspect_before.log"
./build/vinevm step "$OUT/vine_state.bin" 11 "$OUT/vine_state_step.bin" >"$OUT/step.log"
./build/vinevm inspect "$OUT/vine_state_step.bin" >"$OUT/inspect_after.log"
grep -q 'logical_time=3' "$OUT/inspect_after.log"
grep -q '^outputs=1 30$' "$OUT/inspect_after.log"
if ./build/vinevm resume "$OUT/vine_state.bin" '11junk' >/dev/null 2>&1; then
    echo 'NATIVE_INTERFACE_FAIL malformed integer accepted' >&2
    exit 1
fi
if ./build/vinevm step "$OUT/vine_state.bin" 2147483648 "$OUT/overflow.bin" >/dev/null 2>&1; then
    echo 'NATIVE_INTERFACE_FAIL overflow integer accepted' >&2
    exit 1
fi
cp "$OUT/vine_state.bin" "$OUT/tampered.bin"
printf '\001' | dd of="$OUT/tampered.bin" bs=1 seek=12 conv=notrunc status=none
if ./build/vinevm inspect "$OUT/tampered.bin" >/dev/null 2>&1; then
    echo 'NATIVE_INTERFACE_FAIL tampered state accepted' >&2
    exit 1
fi
printf '%s\n' 'NATIVE_INTERFACE_PASS'
