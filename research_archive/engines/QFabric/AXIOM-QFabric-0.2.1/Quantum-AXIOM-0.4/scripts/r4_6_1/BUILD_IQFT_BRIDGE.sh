#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"
mkdir -p build/r4_6_1
cat native/apps/resonance/fine_iqft/iqft_period_bridge.anf \
 native/apps/resonance/period_math.anf \
 native/hidden_shift_bent/parse_helpers.anf \
 native/apps/resonance/fine_iqft/iqft_period_storage.anf > build/r4_6_1/iqft_bridge.full.anf
engine/native/selfhost/anf_stage3.x86_64 < build/r4_6_1/iqft_bridge.full.anf > build/r4_6_1/iqft_bridge.x86_64
chmod +x build/r4_6_1/iqft_bridge.x86_64
