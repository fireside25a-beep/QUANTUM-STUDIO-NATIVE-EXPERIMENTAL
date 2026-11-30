#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"
mkdir -p release/logs release/results
# All qualification tests execute real native binaries, no substitute runtime.
sh scripts/r4_6_2/VERIFY_ALL.sh > release/logs/COMPLETE_NATIVE_REGRESSION.log 2>&1
sh scripts/release/EXPORT_BINARIES.sh > release/logs/EXECUTABLE_IDENTITIES.log 2>&1
(cd engine && sh security/VERIFY_RELEASE.sh) > release/logs/SIGNED_G11_ENGINE.log 2>&1
sha256sum -c evidence/r4_3/SOURCE_PIN_SHA256SUMS > release/logs/HISTORICAL_SOURCE_PINS.log 2>&1
for f in QUALIFICATION/*.log; do
 [ -f "$f" ] || continue
 cp "$f" "release/logs/$(basename "$f")"
done
for f in QUALIFICATION/*.json; do
 [ -f "$f" ] || continue
 cp "$f" "release/results/$(basename "$f")"
done
for f in evidence/r4_3/*.json evidence/r4_4/*.json evidence/r4/*.json; do
 [ -f "$f" ] || continue
 cp "$f" "release/results/$(basename "$f")"
done
printf '%s\n' 'PASS: Quantum AXIOM 0.4 full native release verification, 56q hidden-shift regression, general non-Clifford, two IQFTs, SpinLiquid, Resonance, signature, binary identities'
