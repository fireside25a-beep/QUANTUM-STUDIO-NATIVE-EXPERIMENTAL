#!/bin/sh
# Entire native compile path: original G11 ANF64 -> fork ANF64-Q -> x86-64 ELF.
# No C/Rust compiler, Python runtime, or external quantum engine in the binaries.
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
base=$(CDPATH= cd -- "$here/../Quantum-AXIOM-0.4" && pwd)
mkdir -p "$here/build" "$here/bin"
"$base/engine/native/selfhost/anf_stage3.x86_64" < "$here/native/anf_qfabric_compiler.anf" > "$here/build/anf_qfabric_compiler.x86_64"
chmod +x "$here/build/anf_qfabric_compiler.x86_64"
cp "$here/build/anf_qfabric_compiler.x86_64" "$here/bin/anf-qfabric.x86_64"
chmod +x "$here/bin/anf-qfabric.x86_64"
compile_program() {
    source=$1
    dest=$2
    cat "$here/native/qfabric_runtime.anf" "$source" \
        "$here/native/exact_gates_qfabric.anf" \
        "$here/native/exact_measurement_qfabric.anf" \
        "$base/native/apps/state/storage.anf" \
        "$here/native/tableau_adapted.anf" \
        "$here/native/qfabric_storage.anf" > "$here/build/$dest.full.anf"
    "$here/build/anf_qfabric_compiler.x86_64" \
        < "$here/build/$dest.full.anf" > "$here/build/$dest.x86_64"
    chmod +x "$here/build/$dest.x86_64"
    cp "$here/build/$dest.x86_64" "$here/bin/$dest.x86_64"
    chmod +x "$here/bin/$dest.x86_64"
}
compile_program "$here/native/teleport_qisa.anf" qfabric-teleport
compile_program "$here/native/tableau_2048_qisa.anf" qfabric-tableau-2048
compile_program "$here/native/ccz8_qisa.anf" qfabric-exact-ccz-8
# Fresh RDSEED mode: only the measurement mnemonics differ.
sed -e 's/qmeas0 C0 Q0/qmeas C0 Q0/' \
    -e 's/qmeas1 C1 Q1/qmeas C1 Q1/' \
    "$here/native/teleport_qisa.anf" > "$here/build/teleport_rdseed.anf"
compile_program "$here/build/teleport_rdseed.anf" qfabric-teleport-rdseed
cp "$here/build/qfabric-teleport.x86_64" "$here/build/AXIOM_QFABRIC.x86_64"
cp "$here/build/qfabric-tableau-2048.x86_64" "$here/build/tableau_2048.elf"

# Reusable CPU-program modules: CPU reads C0/C1 from shared mmap and submits
# explicit conditional corrections. Neither program is embedded in the runtime.
compile_program "$here/native/programs/teleport_cpu_feedforward.anf" teleport-cpu-feedforward
compile_program "$here/native/programs/teleport_phase_cpu_feedforward.anf" teleport-phase-cpu-feedforward
# Independently authored native QISA CPU-side measurement/feedforward programs.
compile_program "$here/native/programs/teleport_cpu_feedforward_qisa.anf" teleport_cpu_feedforward_qisa
compile_program "$here/native/programs/teleport_phase_cpu_feedforward_qisa.anf" teleport_phase_cpu_feedforward_qisa
