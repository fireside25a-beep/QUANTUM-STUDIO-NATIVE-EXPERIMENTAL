#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"
mkdir -p build/r4_5
cat native/apps/spinliquid/spin_emitter.anf native/hidden_shift_bent/parse_helpers.anf native/hidden_shift_bent/error_message.anf native/apps/spinliquid/spin_storage.anf > build/r4_5/spin_emitter.full.anf
engine/native/selfhost/anf_stage3.x86_64 < build/r4_5/spin_emitter.full.anf > build/r4_5/spin_emitter.x86_64
chmod +x build/r4_5/spin_emitter.x86_64
# Specialized TABLEAU acceptance envelope: 60,000 bounded gates / 2.1MB packet.
# Keep the opt-in R4 tableau source/ABI unchanged; this is an independent derivative.
sed -e 's/524353/2100000/g' -e 's/524352/2099999/g' -e 's/16384/60000/g' -e 's/space 524353/space 2100000/g' native/optin_tableau_v2/01_entry.anf > build/r4_5/spin_tableau_entry.anf
cat build/r4_5/spin_tableau_entry.anf native/optin_tableau_v2/02_tableau.anf native/optin_tableau_v2/03_storage.anf > build/r4_5/spin_tableau.full.anf
engine/native/selfhost/anf_stage3.x86_64 < build/r4_5/spin_tableau.full.anf > build/r4_5/spin_tableau.x86_64
chmod +x build/r4_5/spin_tableau.x86_64
engine/native/selfhost/anf_stage3.x86_64 < native/apps/spinliquid/spin_render.anf > build/r4_5/spin_render.x86_64
chmod +x build/r4_5/spin_render.x86_64
