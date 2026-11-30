#!/bin/sh
set -eu
D=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
[ "$#" -eq 1 ] || { echo "Usage: LEAN=/path/lean CADICAL=/path/cadical ./REPRODUCE.sh NEW_OUTPUT_DIRECTORY"; exit 2; }
OUT=$(python3 -c 'import os,sys;print(os.path.abspath(sys.argv[1]))' "$1")
mkdir "$OUT"
export LEAN=${LEAN:-lean}
CADICAL=${CADICAL:-cadical}
(cd "$D" && sha256sum -c SHA256SUMS.txt) > "$OUT/integrity_before.log"
cp -R "$D/formal" "$OUT/formal"
sh "$OUT/formal/CHECK.sh" > "$OUT/lean.log"
sh "$D/verification/rebuild_native.sh" "$OUT/rebuild" > "$OUT/native_rebuild.log"
python3 "$D/src/run_native_phase.py" --output "$OUT/phase" > "$OUT/native_phase.log"
cc -std=c11 -O2 -Wall -Wextra -Werror "$D/verification/walsh_check.c" -lm -o "$OUT/walsh_check"
"$CADICAL" --version > "$OUT/cadical_version.txt"
python3 "$D/verification/independent_check.py" --inputs "$OUT/phase" --output "$OUT/checks" --cadical "$CADICAL" --c-checker "$OUT/walsh_check" > "$OUT/independent.log"
PYTHONDONTWRITEBYTECODE=1 python3 "$D/verification/check_parity.py" "$OUT/parity" > "$OUT/parity.log"
python3 "$D/verification/check_residual.py" "$OUT/residual.json" > "$OUT/residual.log"
(cd "$D" && sha256sum -c SHA256SUMS.txt) > "$OUT/integrity_after.log"
echo COMPLETE_RESEARCH_REPRODUCTION_PASS
