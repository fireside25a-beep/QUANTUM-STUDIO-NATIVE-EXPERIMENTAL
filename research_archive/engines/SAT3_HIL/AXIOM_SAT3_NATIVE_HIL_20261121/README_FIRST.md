# AXIOM SAT3 — first-party native 3-CNF solver + hardware entropy/QVM journal

**Date:** 2026-11-21. **Original G11/R3 source archives and native binaries retained unchanged.**

The actual solver is `bin/axiom_sat3.x86_64`, compiled from 7 new ANF64 source modules in `native/anf64/`. It performs SAT witness search on 1..2048 Boolean variables (not 2048 physical qubits), has an exact bounded DPLL UNSAT path, a real CPUID/RDSEED entropy source, and a separately verifiable QVM QENTROPY -> journal -> SAT chain. Exit codes: SAT=10, UNSAT=20, UNKNOWN=0, bad input=65. `UNKNOWN` is not a decision.

## Run (Linux x86-64, CPU with RDSEED)

```sh
sh BUILD_NATIVE.sh ./NEW_BUILD_DIR
sh RUN_HIL_SAT.sh path/to/input.cnf ./NEW_RUN_DIR
sh RUN_HIL_SAT.sh path/to/input.cnf ./NEW_EXACT_DIR --exact
```

The second command calls only first-party native binaries, not Python, C/Rust or a solver library. A truly fresh run directory is required. Output includes native QVM seed, forward/reverse/double-reverse histories, SAT stdout/stderr, and the exit code. Use the actual archive root and a path that doesn't already exist. For a bounded standalone SAT call: `bin/axiom_sat3.x86_64 < example.cnf`.

## Evidence

- `evidence/HIL_ACCEPTANCE_FINAL/summary.json`: 16/16 native CPU-seeded tests PASS, including verified 2048-variable SAT and 2048-variable contradictory UNSAT.
- `evidence/qvu_predicate/`: rerun of unchanged native AXQIR R3 compiler + Q30 executor reversible two-clause OR predicate, 16/16 PASS.
- `evidence/fuzz_results.json`: 350/350 bounded exact DPLL results agree with an independent exhaustive small-n oracle (oracle is not used at scale).
- `evidence/QVM_QENTROPY_CIRCUIT.history`: actual compiled QVM cycle with CPU QENTROPY, phase, retained entropy; `double_reversed.history` matches byte-for-byte.
- `evidence/negative/`: deliberate corrupted-journal refusals and one known unprotected entropy byte acceptance for legacy QSEED.
- `evidence/FINAL_SCALE/FINAL_SCALING.json`: real time, verdict, exit code and independently checked witnesses for sampled critical-density and planted formulas; do not infer polynomial worst-case behavior.
- `docs/MATH_AND_LIMITS.md`: exact semantics, resource caps, original machine HIL distinction and P-vs-NP barrier.
- `original_archives/`: the two exact preserved original source distributions; `docs/SOURCE_INVENTORY.json` enumerates their contents and hashes.

**Boundaries:** This is a genuine new native SAT solver, not proof of P=NP. The original later PolyCell/HyperTP 2048-qubit full archive was not present in accessible file sources; this release runs the genuine available G11/R3 quantum machine and independently scales a new native Boolean SAT solver to 2048 variables.
