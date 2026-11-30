#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"
test -x "engine/native/selfhost/anf_stage3.x86_64" || { echo "MISSING NATIVE BINARY: engine/native/selfhost/anf_stage3.x86_64" >&2; exit 3; }
cp "engine/native/selfhost/anf_stage3.x86_64" "bin/anf-compiler"
chmod +x "bin/anf-compiler"
cmp "engine/native/selfhost/anf_stage3.x86_64" "bin/anf-compiler"
test -x "build/r4/axqir_path.x86_64" || { echo "MISSING NATIVE BINARY: build/r4/axqir_path.x86_64" >&2; exit 3; }
cp "build/r4/axqir_path.x86_64" "bin/quantum-path-compiler"
chmod +x "bin/quantum-path-compiler"
cmp "build/r4/axqir_path.x86_64" "bin/quantum-path-compiler"
test -x "build/r4/exact_paths.x86_64" || { echo "MISSING NATIVE BINARY: build/r4/exact_paths.x86_64" >&2; exit 3; }
cp "build/r4/exact_paths.x86_64" "bin/quantum-exact-paths"
chmod +x "bin/quantum-exact-paths"
cmp "build/r4/exact_paths.x86_64" "bin/quantum-exact-paths"
test -x "build/r4_5/state_compiler.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_5/state_compiler.x86_64" >&2; exit 3; }
cp "build/r4_5/state_compiler.x86_64" "bin/quantum-state-compiler"
chmod +x "bin/quantum-state-compiler"
cmp "build/r4_5/state_compiler.x86_64" "bin/quantum-state-compiler"
test -x "build/r4_5/exact_state.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_5/exact_state.x86_64" >&2; exit 3; }
cp "build/r4_5/exact_state.x86_64" "bin/quantum-state"
chmod +x "bin/quantum-state"
cmp "build/r4_5/exact_state.x86_64" "bin/quantum-state"
test -x "build/r4/tableau/tableau.x86_64" || { echo "MISSING NATIVE BINARY: build/r4/tableau/tableau.x86_64" >&2; exit 3; }
cp "build/r4/tableau/tableau.x86_64" "bin/quantum-tableau-optin"
chmod +x "bin/quantum-tableau-optin"
cmp "build/r4/tableau/tableau.x86_64" "bin/quantum-tableau-optin"
test -x "build/r4_4/axhs_emitter.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_4/axhs_emitter.x86_64" >&2; exit 3; }
cp "build/r4_4/axhs_emitter.x86_64" "bin/hidden-shift-emitter"
chmod +x "bin/hidden-shift-emitter"
cmp "build/r4_4/axhs_emitter.x86_64" "bin/hidden-shift-emitter"
test -x "build/r4_4/packet_executor.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_4/packet_executor.x86_64" >&2; exit 3; }
cp "build/r4_4/packet_executor.x86_64" "bin/hidden-shift-executor"
chmod +x "bin/hidden-shift-executor"
cmp "build/r4_4/packet_executor.x86_64" "bin/hidden-shift-executor"
test -x "build/r4_4/phase_walsh.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_4/phase_walsh.x86_64" >&2; exit 3; }
cp "build/r4_4/phase_walsh.x86_64" "bin/hidden-shift-reducer"
chmod +x "bin/hidden-shift-reducer"
cmp "build/r4_4/phase_walsh.x86_64" "bin/hidden-shift-reducer"
test -x "build/r4_5/spin_emitter.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_5/spin_emitter.x86_64" >&2; exit 3; }
cp "build/r4_5/spin_emitter.x86_64" "bin/spin-emitter"
chmod +x "bin/spin-emitter"
cmp "build/r4_5/spin_emitter.x86_64" "bin/spin-emitter"
test -x "build/r4_5/spin_tableau.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_5/spin_tableau.x86_64" >&2; exit 3; }
cp "build/r4_5/spin_tableau.x86_64" "bin/spin-tableau"
chmod +x "bin/spin-tableau"
cmp "build/r4_5/spin_tableau.x86_64" "bin/spin-tableau"
test -x "build/r4_5/spin_render.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_5/spin_render.x86_64" >&2; exit 3; }
cp "build/r4_5/spin_render.x86_64" "bin/spin-render"
chmod +x "bin/spin-render"
cmp "build/r4_5/spin_render.x86_64" "bin/spin-render"
test -x "build/r4_6/plaquette_flux.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_6/plaquette_flux.x86_64" >&2; exit 3; }
cp "build/r4_6/plaquette_flux.x86_64" "bin/spin-plaquette-flux"
chmod +x "bin/spin-plaquette-flux"
cmp "build/r4_6/plaquette_flux.x86_64" "bin/spin-plaquette-flux"
test -x "build/r4_6_1/plaquette_measure.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_6_1/plaquette_measure.x86_64" >&2; exit 3; }
cp "build/r4_6_1/plaquette_measure.x86_64" "bin/spin-plaquette-emitter"
chmod +x "bin/spin-plaquette-emitter"
cmp "build/r4_6_1/plaquette_measure.x86_64" "bin/spin-plaquette-emitter"
test -x "build/r4_6_1/plaquette_tableau.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_6_1/plaquette_tableau.x86_64" >&2; exit 3; }
cp "build/r4_6_1/plaquette_tableau.x86_64" "bin/spin-plaquette-tableau"
chmod +x "bin/spin-plaquette-tableau"
cmp "build/r4_6_1/plaquette_tableau.x86_64" "bin/spin-plaquette-tableau"
test -x "build/r4_6_1/plaquette_render.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_6_1/plaquette_render.x86_64" >&2; exit 3; }
cp "build/r4_6_1/plaquette_render.x86_64" "bin/spin-plaquette-render"
chmod +x "bin/spin-plaquette-render"
cmp "build/r4_6_1/plaquette_render.x86_64" "bin/spin-plaquette-render"
test -x "build/r4_5/resonance.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_5/resonance.x86_64" >&2; exit 3; }
cp "build/r4_5/resonance.x86_64" "bin/resonance-period"
chmod +x "bin/resonance-period"
cmp "build/r4_5/resonance.x86_64" "bin/resonance-period"
test -x "build/r4_5/qvu_trace.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_5/qvu_trace.x86_64" >&2; exit 3; }
cp "build/r4_5/qvu_trace.x86_64" "bin/resonance-trace"
chmod +x "bin/resonance-trace"
cmp "build/r4_5/qvu_trace.x86_64" "bin/resonance-trace"
test -x "build/r4_6_1/fine_iqft.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_6_1/fine_iqft.x86_64" >&2; exit 3; }
cp "build/r4_6_1/fine_iqft.x86_64" "bin/resonance-iqft"
chmod +x "bin/resonance-iqft"
cmp "build/r4_6_1/fine_iqft.x86_64" "bin/resonance-iqft"
test -x "build/r4_6_1/fine_iqft_binary.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_6_1/fine_iqft_binary.x86_64" >&2; exit 3; }
cp "build/r4_6_1/fine_iqft_binary.x86_64" "bin/resonance-iqft-binary"
chmod +x "bin/resonance-iqft-binary"
cmp "build/r4_6_1/fine_iqft_binary.x86_64" "bin/resonance-iqft-binary"
test -x "build/r4_6_2/iqft_fft.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_6_2/iqft_fft.x86_64" >&2; exit 3; }
cp "build/r4_6_2/iqft_fft.x86_64" "bin/resonance-iqft-fft"
chmod +x "bin/resonance-iqft-fft"
cmp "build/r4_6_2/iqft_fft.x86_64" "bin/resonance-iqft-fft"
test -x "build/r4_6_2/iqft_fft_emitter.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_6_2/iqft_fft_emitter.x86_64" >&2; exit 3; }
cp "build/r4_6_2/iqft_fft_emitter.x86_64" "bin/resonance-iqft-emitter"
chmod +x "bin/resonance-iqft-emitter"
cmp "build/r4_6_2/iqft_fft_emitter.x86_64" "bin/resonance-iqft-emitter"
test -x "build/r4_6_1/iqft_bridge.x86_64" || { echo "MISSING NATIVE BINARY: build/r4_6_1/iqft_bridge.x86_64" >&2; exit 3; }
cp "build/r4_6_1/iqft_bridge.x86_64" "bin/resonance-iqft-period-bridge"
chmod +x "bin/resonance-iqft-period-bridge"
cmp "build/r4_6_1/iqft_bridge.x86_64" "bin/resonance-iqft-period-bridge"
test -x "engine/native/dense/bin/native_q_execute" || { echo "MISSING NATIVE BINARY: engine/native/dense/bin/native_q_execute" >&2; exit 3; }
cp "engine/native/dense/bin/native_q_execute" "bin/g11-dense"
chmod +x "bin/g11-dense"
cmp "engine/native/dense/bin/native_q_execute" "bin/g11-dense"
printf "%s\n" "PASS: all 24 canonical native executables copied and compared with actual build outputs"
