#!/bin/sh
# Default first-party verification: ANF64-Q compiler, native ELF quantum runtime,
# native branch/result replay, signed foundation. No Python or C used.
set -eu
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
sh "$here/VERIFY_NATIVE_ONLY.sh"
# External test languages are optional and NEVER part of compiled quantum runtime.
if [ "${AXIOM_EXTERNAL_ORACLES:-0}" = 1 ]; then
  sh "$here/VERIFY_EXTERNAL_ORACLES.sh"
fi
