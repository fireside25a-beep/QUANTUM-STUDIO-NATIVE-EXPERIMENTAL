# 3-SAT source, binary and evidence handoff — 21 Nov 2026

## Actual inventory
This is a 10-archive preserved source bundle plus 26 new native AXIOM R3 QVU1 compiled execution records, one native CAELUM 0.4.1 polynomial run, exact native logs and packets, native executables, Python test driver source, all original 20–500 DIMACS benchmark inputs and Z3 reference traces, SHA-256 for every top-level bundle file.

No archive was rewritten. Sources were COPIED, not edited. AXIOM R3 compiled binary/source was tested. The runtime tests run directly on the original first-party native ANF64 compiler and native Q30 assembly executor. No Linux kernel scheduler results are quantum acceleration evidence.

## Directory layout
01: 3 preserved Quantum AXIOM/G11/R3 project ZIPs (full native engine as of these releases).
02: CAELUM 0.4.0 source, owner-staged 0.4.1 patch, compiled 0.4.1 application, restore kit for missing 0.4.1.1 volumes.
03: HX89 & VOID R08 original source/history ZIPs.
04: original new QVB packets, AXQIR source, native stdout/stderr, original predicate script, external checker error history, native CAELUM models/receipts and verification findings.
05: EXTERNAL Z3 baseline ONLY, 20..500 variables; not user engine nor original QFabric solver.
06: directly copied native compiled executables and original AXIOM ANF64 source and regression logs.
FILE_SHA256.json: files and hashes.

## IMPORTANT SOURCE AVAILABILITY
The latest Quantum AXIOM QFabric 0.3.4 / PolyCell / HyperTP R1.1 complete binaries and source are not in the Library ZIPs that could be recovered in this session. Historical records describe 2048 sites and later R1.1 selfhost compiler, but no source or execution on those artifacts is claimed here. R3 only: DENSE 20 limit, MACHINE fixed 32 stabilizer sites. The 2047/2048 attempts were correctly rejected by *this R3* compiler. Do not apply that limit to unexamined later engines.

The previous 2026-11-20/21 experiment ZIPs QFABRIC_NATIVE_3SAT_ORACLE_20261120.zip, QFABRIC_NATIVE_PHASE_MULTIPLICITY_R6_20261121.zip, CAELUM_NP_ROUND4_FRUSTRATED_XOR_NATIVE_20261121.zip and NP_4_WATCHDOGS_CENTRALIZAT_20261121.zip were mentioned in earlier automation chats but their original bytes are NOT accessible here and are not included. They are NOT fabricated from recollections.

## Reproduce the runs
Extract 01/Quantum-AXIOM-R3-NATIVE-CHECKPOINT-20261113.zip to a folder and install required Linux x86-64 dependencies. The source compiler is `Quantum-AXIOM/build/r3/axqirc.x86_64`; the executor is `Quantum-AXIOM/engine/native/dense/bin/native_q_execute`.
From folder 04, set AXIOM_R3_ROOT to the extracted `Quantum-AXIOM` folder and run:

    AXIOM_R3_ROOT=/absolute/path/Quantum-AXIOM python3 run_native_axiom_cnf_phase.py
    AXIOM_R3_ROOT=/absolute/path/Quantum-AXIOM python3 run_native_axiom_or_predicate.py

The benchmark does NOT solve SAT (it evaluates supplied assignments). CAELUM uses CAELUM_PORT_BIN variable pointing to the extracted 0.4.1 native CLI. A separate expected data/accuracy FAIL is retained. Read MATHEMATICAL_STATUS.md before using scientific claims.

The scripts have a deterministic seed, preserve native circuit source, compiled packet SHA-256, stdout/stderr and machine-observed outputs. Native compiler runtime, source, cases and lost negative checks were retained.

## Main result
Phase parity evaluation: 10/10 PASS including intentionally demonstrated cancellation.
True reversible two-clause OR predicate: 16/16 PASS (numerical Q30 tolerance, max leakage probability <1e-11).
CAELUM 0.4.1: native receipt/replay/export pass, but polynomial accuracy 0/8 exact; max absolute error 1.623145761.
No new 2048-qubit execution and no polynomial 3SAT solver, P=NP or SAT proof is claimed.
