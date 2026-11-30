#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"
sh scripts/r4_6_1/BUILD_FINE_IQFT.sh
sh scripts/r4_6_1/BUILD_IQFT_BRIDGE.sh
sh scripts/r4_6_1/BUILD_IQFT_BINARY.sh
mkdir -p build/r4_6_2
cat native/apps/resonance/iqft_fft/iqft_core.anf \
 native/apps/resonance/iqft_fft/iqft_storage.anf \
 > build/r4_6_2/iqft_fft.full.anf
engine/native/selfhost/anf_stage3.x86_64 < build/r4_6_2/iqft_fft.full.anf > build/r4_6_2/iqft_fft.x86_64
chmod +x build/r4_6_2/iqft_fft.x86_64
cat native/apps/resonance/iqft_fft/iqft_emitter.anf \
 native/hidden_shift_bent/parse_helpers.anf \
 native/apps/resonance/iqft_fft/iqft_emitter_storage.anf \
 > build/r4_6_2/iqft_fft_emitter.full.anf
engine/native/selfhost/anf_stage3.x86_64 < build/r4_6_2/iqft_fft_emitter.full.anf > build/r4_6_2/iqft_fft_emitter.x86_64
chmod +x build/r4_6_2/iqft_fft_emitter.x86_64
printf 'PASS: four ANF64-native IQFT binaries rebuilt\n'
