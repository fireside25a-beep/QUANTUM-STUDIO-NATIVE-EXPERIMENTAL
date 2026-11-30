#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"
mkdir -p build/r4_5
cat native/apps/resonance/resonance_main.anf native/apps/resonance/period_math.anf native/hidden_shift_bent/parse_helpers.anf native/hidden_shift_bent/error_message.anf native/apps/resonance/resonance_storage.anf > build/r4_5/resonance.full.anf
engine/native/selfhost/anf_stage3.x86_64 < build/r4_5/resonance.full.anf > build/r4_5/resonance.x86_64
chmod +x build/r4_5/resonance.x86_64
