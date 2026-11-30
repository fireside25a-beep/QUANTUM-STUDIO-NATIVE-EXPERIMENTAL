# ALL NATIVE 3-SAT / NP RESEARCH — EVIDENCE HANDOVER

Created: 2026-11-24. This is a curated preservation of REAL RECOVERED FILES, not newly executed tests.

## What is included

- `01_AXIOM_CAELUM_PHASE_AND_BASELINE`: all files of the earlier native phase and Z3 baseline experiment archive, including stdout/stderr, QVB, CNF, and verification scripts.
- `02_AXIOM_SAT3_HIL_SOLVER`: the complete native AXIOM SAT3 package (ANF64 source, compiled ELF executables, QVM journal, HIL traces, raw stdout/stderr, negative cases, proof/status reports, input CNFs).
- `03_CAELUM_AXIOM_MATH_XOR_TSEITIN`: the complete mathematical experiment pack (native CAELUM and AXIOM binaries, XOR3 solver, Tseitin certificates, cases, JSON, stdout/stderr, HIL runs and proofs).
- `04_ORIGINAL_AXIOM_R3_EXECUTABLES_AND_LOGS`: compiled R3 executables, original QVB packets and R3/engine historical log traces, extracted from a source-confirmed archived ZIP.
- `05_HX89_ARCHIVED_EXECUTABLES_AND_LOGS`: original HX89 binaries and thesis results/logs from the 2026-10-29 archived project. These are NOT the later 2026-11-21 HX89 watchdog Round 5 binaries.
- `06_VOID_R08_HISTORICAL_VERIFICATION_LOGS`: original VOID R08 verification logs from the 2026-10-29 archived circuit release. These are NOT the later 2026-11-21 VOID watchdog Round 5 raw outputs.

## Missing — do not confuse summaries with executable evidence

The previously reported 2026-11-20/21 watchdog archives `QFABRIC_NATIVE_PHASE_MULTIPLICITY_R6_20261121.zip`, `CAELUM_NP_ROUND4_FRUSTRATED_XOR_NATIVE_20261121.zip`, `HX89_NATIVE_4BIT_ORBIT_ROUND5_20261121.zip`, `VOID_K06_ROUND5_WRITE_RANK_20261121.zip`, and `NP_4_WATCHDOGS_CENTRALIZAT_20261121.zip` were not among the local mounted files; their raw bytes are NOT present here. Prior chat/automation descriptions are not a substitute for those files. Some experiments overlap conceptually but should not be represented as identical watchdog runs.

This collection does not claim that all historic runs were recovered; it includes every file from the three experiment packages currently accessible plus scoped historic executables/logs. No builds or tests were rerun to create this archive.

## Scientific scope

SAT witnesses, QVU1 phase-gate tests, hardware entropy logs, and algebraic certificates are preserved as recorded. A polynomial algorithm for arbitrary 3-SAT has not been established. UNKNOWN is not UNSAT. The 2048-variable AXIOM SAT3 runs are classical assignments in native code, not proof of physical 2048-qubit execution.

## Reproducibility

`SHA256SUMS.txt` gives each preserved payload file SHA-256; `SOURCE_MAPPING.json` maps every extracted member to its original input ZIP. Original ZIP snapshots are intentionally not duplicated. ELF files target Linux x86-64 and may require original libraries/cpu instructions. For full historical source volumes, refer to their independent archives.
