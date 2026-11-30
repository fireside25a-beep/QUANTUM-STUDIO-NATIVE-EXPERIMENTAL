# Reproduction protocol

Use the assembled repository root on a compatible x86-64 Linux host with
RDSEED support. Preserve the recorded evidence: make a separate working copy
before running verification scripts that replace receipts. Python is used for
source assembly, independent analysis, and reporting only; native computation
is performed by the compiled ANF64-Q and ANF64 engines.

```sh
BASE="$(pwd)"
U="$BASE/unified_machine"
OUT="$(mktemp -d)"
python3 "$U/machine/native/build_machine.py" "$BASE" --width 2048 --variant spinchain --out "$OUT"
"$OUT/quantum_axiom_hybrid.x86_64" < "$U/machine/inputs/spin_2048.axqs" > "$OUT/fresh.qfm"
mkdir -p "$OUT/services"
sh "$U/machine/bridges/connected_services.sh" "$BASE" "$U" "$OUT/fresh.qfm" "$OUT/services"
```

The first call assembles the actual native source with the retained compiler.
The recorded run is nondeterministic: compare exact invariants, not raw
entropy bits or cycle telemetry. The second command produces a QFM packet;
the third routes its observed GHZ tap through native connected services.

On a writable development copy, the qualification commands are:

```sh
python3 "$U/verification/verify_hybrid.py" "$BASE" "$U"
python3 "$U/verification/verify_spin_integration.py" "$BASE" "$U"
```

These reruns replace evidence; regenerate connected services from the desired
fresh packet before comparing their receipts. Inspect the argument interfaces
of the standalone certificate, RTL and connected-service checkers for the
corresponding lane. The original compiler and solver artifacts and original
reproduction instructions remain in the parent research tree. The independent
replay feeds *observed* measurement choices, rather than claiming an independent
source of fresh hardware entropy. Archived logs distinguish completed checks
from unavailable tool paths.

The research notebooks contain executable analysis and archived outputs.
The publication TeX and editable SVG figures are provided. Compile the two
unified texts from their research directory with a LaTeX distribution;
the PDF releases are already compiled. A new run does not change the scope
of the mathematical theorem.
