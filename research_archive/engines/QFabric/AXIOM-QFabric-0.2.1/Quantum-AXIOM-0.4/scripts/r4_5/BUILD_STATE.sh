#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"
mkdir -p build/r4_5
stage=engine/native/selfhost/anf_stage3.x86_64
cat native/apps/state/entry.anf native/apps/state/gates.anf native/apps/state/measurement.anf native/apps/state/storage.anf > build/r4_5/exact_state.full.anf
"$stage" < build/r4_5/exact_state.full.anf > build/r4_5/exact_state.x86_64
chmod +x build/r4_5/exact_state.x86_64
cat native/apps/state/source_compiler.anf native/axqir/support.anf native/apps/state/source_data.anf > build/r4_5/state_compiler.full.anf
"$stage" < build/r4_5/state_compiler.full.anf > build/r4_5/state_compiler.x86_64
chmod +x build/r4_5/state_compiler.x86_64
