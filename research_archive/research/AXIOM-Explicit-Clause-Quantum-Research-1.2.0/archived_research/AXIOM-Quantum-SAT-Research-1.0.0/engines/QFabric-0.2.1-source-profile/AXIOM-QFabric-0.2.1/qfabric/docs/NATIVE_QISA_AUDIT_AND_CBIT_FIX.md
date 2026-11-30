# QFabric 0.2.1 — verified native QISA audit

## Why the screenshot showed Python

The shown `verify_cpu_feedforward.py` is an **offline independently computed amplitude oracle and test orchestrator**. It reads `qfabric_runtime.anf`, compiles it with the native `anf-qfabric.x86_64` compiler, executes the native ELF and checks the returned exact coefficients. The Python code **does not form part of the compiled quantum runtime**. The native-only `VERIFY_ALL.sh` no longer requires that evaluator; it is opt-in via `AXIOM_EXTERNAL_ORACLES=1`.

## Actual CPU-to-vQPU gate path

`anf_stage3.x86_64` compiles `anf_qfabric_compiler.anf` → `anf-qfabric.x86_64` compiles `teleport_*_qisa.anf` and fork-local exact-state source → standalone native x86_64 ELF → CPU issues native QISA micro-ops to shared mmap command ring → native child worker dispatches first-party cyclotomic quantum gates → worker publishes exact measurement/classical state → parent CPU reads C0/C1 at shared memory offset 32 and issues conditional corrections → binary exact-state coefficient/event result.

The *source* now uses `qh`, `qt`, `qcx`, `qmeas`, `qx`, and `qz` instead of manually embedding raw `imm` + `qsubmit` sequences for every gate. The conditional branches are genuine ANF64 CPU reads and branches, not hardcoded vQPU gate choices. The alternate phase-payload program H(Q0);T(Q0) preserves a nontrivial relative phase; the literal T(Q0);H(Q0) program is also retained.

## Reproduced and corrected actual defect

The fork advertised C0..C63, but the inherited eight-entry `masks` allocation initialized only C0..C7; high C37 events were printed while the classical bitmap remained zero. The fix **does not edit signed `Quantum-AXIOM-0.4/`**: fork-local `qfabric_classical_masks` provides 64 u64 masks, initialized in the native worker. The fork-local gate/measurement variants use these masks for classical condition checks and writes; the original eight qubit masks remain used only for the exact eight-qubit state engine.

Direct native QISA tests now demonstrate `C37` (2^37) and `C63` (2^63) measurements set the correct bit, and the conditioned X(Q2) moves a measured |1> state from basis index 1 to basis index 5. This checks actual quantum amplitudes as well as the classical mask. All eight teleportation selected branches reproduce the preserved independent native exact-state output byte-for-byte, excluding nondeterministic CPU cycle counts.

## Qualification evidence

- `qfabric/release/logs/NATIVE_ONLY_FINAL_PASS.log`: native-only summary.
- `qfabric/release/logs/NATIVE_QISA_DIRECT_REPLAY.log`: all eight selected branches; source mutation; unmeasured C0 refusal; C37/C63 correction; six fresh RDSEED cases.
- `qfabric/release/native_qisa/`: actual native branch input ANF sources, compiled ELFs and binary output states.
- `qfabric/release/logs/OPTIONAL_INDEPENDENT_ORACLE_RERUN.log` and `qfabric/evidence/FINAL_*`: 36 native/oracle checks, 21 tableau + two refusals, 40 CPU feedforward + four refusals, signed baseline verification.
- `qfabric/release/BINARY_IDENTITIES.sha256`: active nine canonical ELF identities.

No proof is inferred from a mere PASS string: native exact amplitude bytes and measurement events were compared to preserved independent native run artifacts; source mutation was required to change the computed state; high Cbit feedback was checked against explicit basis coefficients.
