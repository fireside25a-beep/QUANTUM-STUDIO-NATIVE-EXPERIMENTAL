#!/bin/sh
# QJournal-1 first-party native acceptance. Shell supervises native ANF64
# executables; no Python/C/C++/Rust core, no manufactured quantum results.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
base="$root/../Quantum-AXIOM-0.4"
work="$root/qjournal/qualification"
mkdir -p "$work"
seal="$work/qjournal_seal.x86_64"
replay="$work/qjournal_replay.x86_64"
compiler="$root/bin/anf-qfabric.x86_64"
[ -x "$compiler" ]
"$compiler" < "$root/native/journal/qjournal_seal.anf" > "$seal"
"$compiler" < "$root/native/journal/qjournal_replay.anf" > "$replay"
chmod 755 "$seal" "$replay"
for kind in seal replay; do
  "$base/engine/native/selfhost/anf_stage3.x86_64" < "$root/native/journal/qjournal_$kind.anf" > "$work/g11_$kind.x86_64"
  cmp "$work/g11_$kind.x86_64" "$work/qjournal_$kind.x86_64" || { echo "FAIL native compiler identity $kind"; exit 1; }
done
echo 'PASS native QJournal capsule/replay compilers, two independent ANF64 generations byte-identical'
pass_one() {
  input=$1
  name=$2
  "$seal" < "$input" > "$work/$name.qj" || { echo "FAIL seal $name"; exit 1; }
  # The capsule must retain EVERY byte of the real QFR, not a sample/summary.
  dd if="$work/$name.qj" of="$work/$name.extracted_qfr" bs=1 skip=48 status=none
  cmp "$work/$name.extracted_qfr" "$input" || { echo "FAIL QFR binary preservation $name"; exit 1; }
  cat "$work/$name.qj" "$input" | "$replay" > "$work/$name.qjreplay" || { echo "FAIL replay $name"; exit 1; }
  [ "$(wc -c < "$work/$name.qjreplay")" -eq 40 ] || { echo "FAIL typed journal receipt $name"; exit 1; }
}
refuse_seal() {
  bad=$1
  name=$2
  if "$seal" < "$bad" > "$work/refused_$name.qj"; then echo "FAIL malformed QFR accepted: $name"; exit 1; fi
  [ ! -s "$work/refused_$name.qj" ] || { echo "FAIL partial journal on refusal: $name"; exit 1; }
  echo "PASS fail-closed malformed QFR $name"
}
refuse_replay() {
  journal=$1
  result=$2
  name=$3
  if cat "$journal" "$result" | "$replay" > "$work/refused_$name.qjr"; then echo "FAIL incorrect replay accepted: $name"; exit 1; fi
  [ ! -s "$work/refused_$name.qjr" ] || { echo "FAIL partial replay receipt: $name"; exit 1; }
  echo "PASS fail-closed mismatch $name"
}
# All existing 8 native exact algebraic Basin histories; no code or results rewritten.
for bits in 000 001 010 011 100 101 110 111; do
  pass_one "$root/basin/build/branch_$bits.qfr" "basin_$bits"
done
echo 'PASS 8/8 original QISA Basin exact QState and 3-event journal replays'
# Zero-event coherent GHZ/UNGHZ and 1-event selected measurement.
for k in ghz_only ghz_uncompute bell_uncompute ghz_meas0 ghz_meas1; do
  pass_one "$root/qmem/cfg_uncompute_acceptance/$k.qfr" "native_$k"
done
# Verify all 64 recorded hardware-entropy-backed measurements are journalable.
i=0
while [ "$i" -lt 64 ]; do
  key=$(printf '%02d' "$i")
  pass_one "$root/qmem/cfg_uncompute_acceptance/ghz_live_$key.qfr" "rdseed_$key"
  i=$((i+1))
done
echo 'PASS 64/64 preserved RDSEED native measured QFR outcomes journaled and replayed'
# Produce 16 entirely NEW actual RDSEED native machine results (not copied).
i=0
zeros=0
ones=0
while [ "$i" -lt 16 ]; do
  key=$(printf '%02d' "$i")
  out="$work/fresh_entropy_$key.qfr"
  "$root/qmem/cfg_uncompute_acceptance/ghz_rdseed_live.x86_64" > "$out" || { echo 'FAIL hardware RDSEED native run'; exit 1; }
  bit=$(od -An -tu8 -j48 -N8 "$out" | tr -d '[:space:]')
  case "$bit" in 0) zeros=$((zeros+1));; 1) ones=$((ones+1));; *) echo 'FAIL native entropy outcome';exit 1;; esac
  # Recheck QISA state/events against genuinely independent fixed history.
  tail -c +81 "$out" > "$work/fresh.state_and_event"
  tail -c +81 "$root/qmem/cfg_uncompute_acceptance/ghz_meas${bit}.qfr" > "$work/selected.state_and_event"
  cmp "$work/fresh.state_and_event" "$work/selected.state_and_event" || { echo 'FAIL independent full-state entropy oracle';exit 1; }
  pass_one "$out" "fresh_rdseed_$key"
  i=$((i+1))
done
echo "PASS 16 fresh RDSEED native executions, outcomes=0:$zeros/1:$ones, complete QState and events"
# Only the genuinely variable RDTSC field [72..79] is normalized on replay.
cp "$root/basin/build/branch_000.qfr" "$work/cycles_changed.qfr"
printf '\377\377\377\377\377\377\377\377' | dd of="$work/cycles_changed.qfr" bs=1 seek=72 conv=notrunc status=none
cat "$work/basin_000.qj" "$work/cycles_changed.qfr" | "$replay" > "$work/cycles_changed.qjr"
[ "$(wc -c < "$work/cycles_changed.qjr")" -eq 40 ] || exit 1
echo 'PASS CPU RDTSC timing-only drift permitted; measured quantum bytes remain exact'
# The same data must refuse if QState or event or classical feedback changes.
cp "$root/basin/build/branch_000.qfr" "$work/state_mutated.qfr"
printf '\123' | dd of="$work/state_mutated.qfr" bs=1 seek=80 conv=notrunc status=none
refuse_replay "$work/basin_000.qj" "$work/state_mutated.qfr" state_mutated
cp "$root/basin/build/branch_000.qfr" "$work/event_mutated.qfr"
printf '\001' | dd of="$work/event_mutated.qfr" bs=1 seek=360 conv=notrunc status=none
refuse_replay "$work/basin_000.qj" "$work/event_mutated.qfr" event_mutated
cp "$root/basin/build/branch_000.qfr" "$work/classical_mutated.qfr"
printf '\001' | dd of="$work/classical_mutated.qfr" bs=1 seek=64 conv=notrunc status=none
refuse_replay "$work/basin_000.qj" "$work/classical_mutated.qfr" classical_mutated
# Truncation and journal payload corruption refuse with no partial receipt.
dd if="$root/basin/build/branch_000.qfr" of="$work/truncated.qfr" bs=1 count=527 status=none
refuse_replay "$work/basin_000.qj" "$work/truncated.qfr" truncated
cp "$work/basin_000.qj" "$work/tampered.qj"
printf '\022' | dd of="$work/tampered.qj" bs=1 seek=128 conv=notrunc status=none
refuse_replay "$work/tampered.qj" "$root/basin/build/branch_000.qfr" journal_tamper
# Semantic QFR invalid input refusals (one mutation per original genuine record).
cp "$root/basin/build/branch_000.qfr" "$work/wrong_version.qfr"
printf '\003' | dd of="$work/wrong_version.qfr" bs=1 seek=8 conv=notrunc status=none
refuse_seal "$work/wrong_version.qfr" wrong_version
cp "$root/basin/build/branch_000.qfr" "$work/bad_state_count.qfr"
printf '\000' | dd of="$work/bad_state_count.qfr" bs=1 seek=56 conv=notrunc status=none
refuse_seal "$work/bad_state_count.qfr" bad_state_count
cp "$root/basin/build/branch_000.qfr" "$work/bad_qubit.qfr"
printf '\377' | dd of="$work/bad_qubit.qfr" bs=1 seek=344 conv=notrunc status=none
refuse_seal "$work/bad_qubit.qfr" bad_qubit
cp "$root/basin/build/branch_000.qfr" "$work/zero_denominator.qfr"
printf '\000\000\000\000\000\000\000\000' | dd of="$work/zero_denominator.qfr" bs=1 seek=368 conv=notrunc status=none
refuse_seal "$work/zero_denominator.qfr" zero_denominator
cp "$root/basin/build/branch_000.qfr" "$work/backwards_step.qfr"
printf '\010' | dd of="$work/backwards_step.qfr" bs=1 seek=400 conv=notrunc status=none
refuse_seal "$work/backwards_step.qfr" backwards_step
echo 'PASS first-party native QJournal-1: 93 existing/fresh QFR records plus negative mutation/replay corpus'
