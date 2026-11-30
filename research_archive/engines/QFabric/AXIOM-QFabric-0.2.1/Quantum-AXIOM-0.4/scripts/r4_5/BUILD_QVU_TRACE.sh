#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"
mkdir -p build/r4_5
cat native/apps/resonance/qvu_trace.anf native/apps/resonance/period_math.anf native/axqir/support.anf native/apps/resonance/qvu_trace_data.anf > build/r4_5/qvu_trace.full.anf
engine/native/selfhost/anf_stage3.x86_64 < build/r4_5/qvu_trace.full.anf > build/r4_5/qvu_trace.x86_64
chmod +x build/r4_5/qvu_trace.x86_64
