#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OUT=$1
mkdir "$OUT"
S="$ROOT/engines/AXIOM-SAT3-HIL"
R="$ROOT/engines/R3-original/Quantum-AXIOM"
Q="$ROOT/engines/QFabric-0.2.1-source-profile/AXIOM-QFabric-0.2.1"
sh "$S/BUILD_NATIVE.sh" "$OUT/sat3"
cat "$R/native/axqir/parse.anf" "$R/native/axqir/support.anf" "$R/native/axqir/machine.anf" "$R/native/axqir/dense.anf" "$R/native/axqir/data.anf" > "$OUT/axqir.anf"
"$S/bin/anf_stage3.x86_64" < "$OUT/axqir.anf" > "$OUT/axqirc.x86_64"
cmp "$OUT/axqirc.x86_64" "$S/bin/axqirc.x86_64"
cmp "$S/bin/native_q_execute" "$R/engine/native/dense/bin/native_q_execute"
echo R3_COMPILER_BYTE_IDENTITY_PASS
# The QFabric source-profile is an independently preserved branch, not a SAT executor.
BASE="$Q/Quantum-AXIOM-0.4"
"$BASE/engine/native/selfhost/anf_stage3.x86_64" < "$Q/qfabric/native/anf_qfabric_compiler.anf" > "$OUT/anf_qfabric_compiler.x86_64"
cmp "$OUT/anf_qfabric_compiler.x86_64" "$Q/qfabric/bin/anf-qfabric.x86_64"
chmod +x "$OUT/anf_qfabric_compiler.x86_64"
cat "$Q/qfabric/native/qfabric_runtime.anf" "$Q/qfabric/native/tableau_2048_qisa.anf" "$Q/qfabric/native/exact_gates_qfabric.anf" "$Q/qfabric/native/exact_measurement_qfabric.anf" "$BASE/native/apps/state/storage.anf" "$Q/qfabric/native/tableau_adapted.anf" "$Q/qfabric/native/qfabric_storage.anf" > "$OUT/tableau_2048.full.anf"
"$OUT/anf_qfabric_compiler.x86_64" < "$OUT/tableau_2048.full.anf" > "$OUT/qfabric-tableau-2048.x86_64"
cmp "$OUT/qfabric-tableau-2048.x86_64" "$Q/qfabric/bin/qfabric-tableau-2048.x86_64"
chmod +x "$OUT/qfabric-tableau-2048.x86_64"
"$OUT/qfabric-tableau-2048.x86_64" > "$OUT/tableau_2048.qfr"
python3 - "$OUT/tableau_2048.qfr" "$Q/qfabric/evidence/tableau_2048.qfr" <<'PY'
import sys,struct
from pathlib import Path
a,b=[Path(p).read_bytes() for p in sys.argv[1:]]
assert len(a)==len(b)==216
assert a[:72]==b[:72] and a[80:]==b[80:]
assert struct.unpack_from('<Q',a,16)[0]==2048
print('QFABRIC_2048_NATIVE_REBUILD_AND_REPLAY_PASS (except RDTSC field)')
PY
