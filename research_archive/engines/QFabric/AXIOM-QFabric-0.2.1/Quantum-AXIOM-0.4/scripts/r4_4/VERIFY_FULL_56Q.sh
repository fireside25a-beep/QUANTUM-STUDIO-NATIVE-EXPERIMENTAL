#!/bin/sh
# R4.4.2 canonical native 56-qubit qualified circuit verification.
# Quantum emitter and executor are real native ANF64 executables.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"
sh scripts/r4_4/VERIFY_PACKET_EXECUTION.sh
sh scripts/r4_4/VERIFY_PACKET_MATRIX.sh
python3 scripts/r4_4/verify_binary_receipts.py \
  build/r4_4/packet_cases/packet_56_123456789.axqp \
  build/r4_4/packet_cases/packet_56_123456789.axhc \
  build/r4_4/packet_cases/query_other_native.axqp \
  build/r4_4/packet_cases/query_other_native.axhc
sha256sum -c evidence/r4_3/SOURCE_PIN_SHA256SUMS > /dev/null
printf 'PASS R4.4.3: native exact 56q 378-case matrix, binary hashes, and historical R4.3 source pins\n' 
