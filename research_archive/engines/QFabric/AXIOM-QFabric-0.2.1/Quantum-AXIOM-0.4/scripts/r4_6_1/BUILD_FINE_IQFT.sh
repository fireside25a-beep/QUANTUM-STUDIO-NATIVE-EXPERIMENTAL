#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"
mkdir -p build/r4_6_1
cat native/apps/resonance/fine_iqft/iqft_main.anf \
 native/apps/resonance/fine_iqft/iqft_math.anf \
 native/apps/resonance/fine_iqft/iqft_gates.anf \
 native/apps/resonance/fine_iqft/iqft_output.anf \
 native/hidden_shift_bent/parse_helpers.anf \
 native/apps/resonance/fine_iqft/iqft_storage.anf > build/r4_6_1/fine_iqft.full.anf
engine/native/selfhost/anf_stage3.x86_64 < build/r4_6_1/fine_iqft.full.anf > build/r4_6_1/fine_iqft.x86_64
chmod +x build/r4_6_1/fine_iqft.x86_64
