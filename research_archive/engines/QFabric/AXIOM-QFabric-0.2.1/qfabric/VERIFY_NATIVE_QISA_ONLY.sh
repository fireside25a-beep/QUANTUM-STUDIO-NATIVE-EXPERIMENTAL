#!/bin/sh
# Pure native-QISA acceptance: shell orchestrates native ANF64-Q compilation,
# executes ELF directly, and checks byte-for-byte against the archived
# independently evaluated exact native states. No Python/C/Rust executed.
set -eu
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
base=$(CDPATH= cd -- "$here/../Quantum-AXIOM-0.4" && pwd)
out="$here/release/native_qisa"
mkdir -p "$out"
compiler="$here/bin/anf-qfabric.x86_64"
[ -x "$compiler" ] || { echo 'FAIL: missing native compiler'; exit 1; }
for stem in teleport_cpu_feedforward teleport_phase_cpu_feedforward; do
  src="$here/native/programs/${stem}_qisa.anf"
  for b0 in 0 1; do
    for b1 in 0 1; do
      id="${b0}${b1}"
      outsrc="$out/${stem}_branch_${id}.anf"
      sed -e "s/^qmeas C0 Q0$/qmeas${b0} C0 Q0/" -e "s/^qmeas C1 Q1$/qmeas${b1} C1 Q1/" "$src" > "$outsrc"
      full="$out/${stem}_branch_${id}.full.anf"
      cat "$here/native/qfabric_runtime.anf" "$outsrc" \
        "$here/native/exact_gates_qfabric.anf" \
        "$here/native/exact_measurement_qfabric.anf" \
        "$base/native/apps/state/storage.anf" \
        "$here/native/tableau_adapted.anf" "$here/native/qfabric_storage.anf" > "$full"
      elf="$out/${stem}_branch_${id}.x86_64"
      "$compiler" < "$full" > "$elf"
      chmod 755 "$elf"
      result="$out/${stem}_branch_${id}.qfr"
      "$elf" > "$result"
      historical="$here/release/results/${stem}_branch_${id}.qfr"
      [ -f "$historical" ] || { echo "FAIL: missing preserved native reference $historical"; exit 1; }
      [ "$(wc -c < "$result")" -eq "$(wc -c < "$historical")" ] || { echo "FAIL: result length $stem $id"; exit 1; }
      # Compare header fields 0..71; slot 72..79 is nondeterministic elapsed cycles.
      dd if="$result" of="$out/actual_header" bs=1 count=72 status=none
      dd if="$historical" of="$out/reference_header" bs=1 count=72 status=none
      cmp -s "$out/actual_header" "$out/reference_header" || { echo "FAIL: native header $stem $id"; exit 1; }
      dd if="$result" of="$out/actual_state" bs=1 skip=80 status=none
      dd if="$historical" of="$out/reference_state" bs=1 skip=80 status=none
      cmp -s "$out/actual_state" "$out/reference_state" || { echo "FAIL: amplitude or measurement event $stem $id"; exit 1; }
      printf 'PASS %s branch %s native QISA ELF, complete exact state and events\n' "$stem" "$id"
    done
  done
done
# Native feature-gate/effect checker negative input: compile must refuse
# using an unmeasured C0 read before a measurement.
cat > "$out/invalid_unmeasured.anf" <<'BAD'
label cpu_program
qfabric
qif1 C0 qx Q2
jmp finish_cpu
label configured_width
dq 3
label configured_profile
dq 0
BAD
cat "$here/native/qfabric_runtime.anf" "$out/invalid_unmeasured.anf" \
  "$here/native/exact_gates_qfabric.anf" "$here/native/exact_measurement_qfabric.anf" \
  "$base/native/apps/state/storage.anf" "$here/native/tableau_adapted.anf" \
  "$here/native/qfabric_storage.anf" > "$out/invalid_unmeasured.full.anf"
if "$compiler" < "$out/invalid_unmeasured.full.anf" > "$out/invalid_unmeasured.elf"; then
  echo 'FAIL: compiler accepted unmeasured condition'; exit 1
fi
[ ! -s "$out/invalid_unmeasured.elf" ] || { echo 'FAIL: rejected compilation wrote executable'; exit 1; }
echo 'PASS rejected unmeasured C0 native QISA source (no output)'
# Source mutation: Tdagger is a distinct compiled unitary; same selected
# Born outcomes cannot accidentally reuse the previous answer.
mutsrc="$out/mutated_phase_tdg_branch_00.anf"
sed 's/^qt Q0$/qtdg Q0/' "$out/teleport_phase_cpu_feedforward_branch_00.anf" > "$mutsrc"
cat "$here/native/qfabric_runtime.anf" "$mutsrc" \
 "$here/native/exact_gates_qfabric.anf" "$here/native/exact_measurement_qfabric.anf" \
 "$base/native/apps/state/storage.anf" "$here/native/tableau_adapted.anf" \
 "$here/native/qfabric_storage.anf" > "$out/mutated_phase_tdg.full.anf"
"$compiler" < "$out/mutated_phase_tdg.full.anf" > "$out/mutated_phase_tdg.x86_64"
chmod 755 "$out/mutated_phase_tdg.x86_64"
"$out/mutated_phase_tdg.x86_64" > "$out/mutated_phase_tdg.qfr"
dd if="$out/teleport_phase_cpu_feedforward_branch_00.qfr" of="$out/unmutated_state" bs=1 skip=80 count=256 status=none
dd if="$out/mutated_phase_tdg.qfr" of="$out/mutated_state" bs=1 skip=80 count=256 status=none
if cmp -s "$out/mutated_state" "$out/unmutated_state"; then
 echo 'FAIL: native QISA source mutation has identical state'; exit 1
fi
echo 'PASS source changed qt -> qtdg, independently compiled native state changes'
# QISA C37 high-bit measurement and conditional operation, no test-language oracle.
cat > "$out/high_cbit_37.anf" <<'HIGH'
label cpu_program
qfabric
qh Q0
qmeas1 C37 Q0
qif1 C37 qx Q2
jmp finish_cpu
label configured_width
dq 3
label configured_profile
dq 0
HIGH
cat "$here/native/qfabric_runtime.anf" "$out/high_cbit_37.anf" \
 "$here/native/exact_gates_qfabric.anf" "$here/native/exact_measurement_qfabric.anf" \
 "$base/native/apps/state/storage.anf" "$here/native/tableau_adapted.anf" \
 "$here/native/qfabric_storage.anf" > "$out/high_cbit_37.full.anf"
"$compiler" < "$out/high_cbit_37.full.anf" > "$out/high_cbit_37.x86_64"
chmod 755 "$out/high_cbit_37.x86_64"
"$out/high_cbit_37.x86_64" > "$out/high_cbit_37.qfr"
mask=$(od -An -tu8 -j48 -N8 "$out/high_cbit_37.qfr" | tr -d '[:space:]')
[ "$mask" = 137438953472 ] || { echo "FAIL: wrong C37 measured mask $mask"; exit 1; }
echo 'PASS native QISA measured C37=1 and executed conditionally on high-bit syndrome register'
# High-bit C63 is both visible to the CPU and capable of changing a real state.
sed 's/C37/C63/g' "$out/high_cbit_37.anf" > "$out/high_cbit_63.anf"
cat "$here/native/qfabric_runtime.anf" "$out/high_cbit_63.anf" \
 "$here/native/exact_gates_qfabric.anf" "$here/native/exact_measurement_qfabric.anf" \
 "$base/native/apps/state/storage.anf" "$here/native/tableau_adapted.anf" \
 "$here/native/qfabric_storage.anf" > "$out/high_cbit_63.full.anf"
"$compiler" < "$out/high_cbit_63.full.anf" > "$out/high_cbit_63.x86_64"
chmod 755 "$out/high_cbit_63.x86_64"
"$out/high_cbit_63.x86_64" > "$out/high_cbit_63.qfr"
mask63=$(od -An -tu8 -j48 -N8 "$out/high_cbit_63.qfr" | tr -d '[:space:]')
[ "$mask63" = 9223372036854775808 ] || { echo "FAIL: wrong C63 mask $mask63"; exit 1; }
for c in 37 63; do
  b1=$(od -An -td8 -j112 -N8 "$out/high_cbit_${c}.qfr" | tr -d '[:space:]')
  b5=$(od -An -td8 -j240 -N8 "$out/high_cbit_${c}.qfr" | tr -d '[:space:]')
  [ "$b1" = 0 ] && [ "$b5" = 1 ] || { echo "FAIL: C$c Q2 X correction not executed"; exit 1; }
done
echo 'PASS C37 and C63 high-bit measurements and conditional Q2 state corrections'
# Fresh hardware entropy telemetry in native executable; no Python in loop.
for i in 0 1 2 3 4 5; do
    "$here/bin/teleport_phase_cpu_feedforward_qisa.x86_64" > "$out/fresh_${i}.qfr"
    count=$(od -An -tu8 -j64 -N8 "$out/fresh_${i}.qfr" | tr -d '[:space:]')
    [ "$count" = 2 ] || { echo "FAIL: native entropy counter $count"; exit 1; }
done
echo 'PASS 6 fresh native RDSEED QISA executions with two recorded RDSEED readouts each'
echo 'PASS 8 native selected branches + 1 rejection + 1 mutation + 1 C37 + 6 RDSEED native runs'
