#!/bin/sh
set -eu
base=$(CDPATH= cd -- "$(dirname -- "$0")/../../Quantum-AXIOM-0.4" && pwd)
cd "$base"
sh scripts/release/VERIFY_RELEASE.sh
