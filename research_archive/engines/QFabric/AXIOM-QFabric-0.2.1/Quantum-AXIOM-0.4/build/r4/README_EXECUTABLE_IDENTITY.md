# R4.3 executable identities

`axqir_path.x86_64` — CURRENT AXIOM ANF64 source compiler for AXQIR2 PATH.

`exact_paths.x86_64` — CURRENT ANF64 exact path executor, supports CCZ/CCX in addition to original gates.

`axqp03.x86_64` — HISTORICAL R4.2 binary, preserved for byte provenance. Do not execute it as the R4.3 kernel. Earlier `tests/r4/test_exact_paths.py` incorrectly targeted it; the test now targets the canonical rebuilt file above.

`native/nonclifford_paths/exact_paths.x86_64` — HISTORICAL source-adjacent R4.2 image, not the canonical R4.3 rebuild. Build via `scripts/r4/build_native_path.sh`.

`tableau/tableau.x86_64` — DISTINCT USER-OPT-IN stabilizer path, never selected by the PATH compiler.

`axqir_path.g0..g3.x86_64` and `exact_paths.g0..g3.x86_64` — independently compiled byte-identical qualifying stage images, not alternate execution modes.
