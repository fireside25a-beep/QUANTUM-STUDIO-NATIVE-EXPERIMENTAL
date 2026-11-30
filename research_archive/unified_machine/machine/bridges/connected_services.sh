#!/bin/sh
# Native interoperability demonstration: measured GHZ tap is routed to QVU,
# native continued fractions, 3072-qubit plaquette test and Vine observation.
# The quantum arithmetic and state transitions execute only in native kernels.
set -eu
ROOT=$(realpath "$1")
U=$(realpath "$2")
QFM=$(realpath "$3")
OUT=$(realpath "$4")
mkdir -p "$OUT"
B="$ROOT/engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4"
H="$ROOT/platforms/AXIOM_MASTER_R02_ADDENDUM/01_ORIGINAL_R02_SOURCE_AND_BOOT/QUANTUM_AXIOM_HYPERTP_NATIVE_CONTROL_R02_20261116"
V="$ROOT/platforms/AXIOM_MASTER_R02_ADDENDUM/02_VINE_VM_V2_1_FULL_TREE/02_VINE_VM_V2_1/NS_VINE_LIVE_VM"
"$U/machine/bridges/qfm_to_qfcp.x86_64" < "$QFM" > "$OUT/taps.qfcp"
"$U/machine/bridges/qfm_to_spin.x86_64" < "$QFM" > "$OUT/direct_spin.axqo"
"$U/studio/ring_renderer.x86_64" < "$OUT/direct_spin.axqo" > "$OUT/native_ring.ppm"
BIT=$(od -An -tu1 -j16 -N1 "$OUT/taps.qfcp" | tr -d ' ')
case "$BIT" in 0|1) ;; *) exit 65;; esac
# The actual observed GHZ bit controls phase preparation. Phase kickback
# retrieves it via H-CZ-H without injecting it into the result packet.
{
 printf 'AXQIR 1 DENSE 2 2 0\n'
 if [ "$BIT" = 1 ]; then printf 'X 1 0 0\n'; fi
 printf 'H 0 0 0\nCZ 0 1 0\nH 0 0 0\nMEASURE 0 0 0\nIF1 1 0 2\nMEASURE 1 1 0\nEND\n'
} > "$OUT/phase.axqir"
"$B/build/r3/axqirc.x86_64" < "$OUT/phase.axqir" > "$OUT/phase.qvb"
"$B/engine/native/dense/bin/native_q_execute" "$OUT/phase.qvb" --trace > "$OUT/qvu_trace.log"
{ printf 'PHASE 2 32\n'; cat "$OUT/qvu_trace.log"; } | "$B/bin/resonance-trace" > "$OUT/native_period.axrs"
Y=$(od -An -tu8 -j24 -N8 "$OUT/native_period.axrs" | tr -d ' ')
test "$Y" = "$BIT"
# Data-dependent choice of plaquette fault test at one of the endpoint sites.
SITE=0
if [ "$Y" = 1 ]; then SITE=2047; fi
printf 'SPINPLA %s 1 1024\n' "$SITE" > "$OUT/plaquette_input.txt"
"$B/bin/spin-plaquette-emitter" < "$OUT/plaquette_input.txt" > "$OUT/plaquette.axqs"
"$B/bin/spin-plaquette-tableau" < "$OUT/plaquette.axqs" > "$OUT/plaquette.axqo"
"$B/bin/spin-plaquette-render" < "$OUT/plaquette.axqo" > "$OUT/plaquette_frame.ppm"
# Vine observes the phase readout as live graph input; use its native graph
# runtime, not a fake BIOS emulator.
mkdir -p "$OUT/vine"
"$V/BIN/vinevm" demo "$OUT/vine" > "$OUT/vine/demo.log"
"$V/BIN/vinevm" step "$OUT/vine/vine_state.bin" "$Y" "$OUT/vine/state_observed.bin" > "$OUT/vine/step.log"
"$V/BIN/vinevm" inspect "$OUT/vine/state_observed.bin" > "$OUT/vine/inspect.log"
cp "$H/VINE_HYPERTP_QFABRIC_NATIVE_CONTROL_READONLY.img" "$OUT/HyperTP_readonly.img"
dd if="$OUT/taps.qfcp" of="$OUT/HyperTP_readonly.img" bs=1 seek=4608 conv=notrunc status=none
printf 'PASS: native QFM -> QVU -> continued fraction -> plaquette and Vine dataflow; HyperTP receipt generated\n'
