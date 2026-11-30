# Independent verification and evidence report
Release 1.2.0 | 29 November 2026 | Linux x86-64

## Executive summary
The original research tree was reproduced from its preserved source. The new contribution is a mathematical refutation of OQ-1 and an explicitly revised open conjecture OQ-2. All new compiled and execution artifacts are archived separately. No result is presented as an unconditional inclusion NP ⊆ BQP.

| Layer | Executed procedure | Result | Evidence path |
|---|---|---|---|
| Formal original | Lean 4.19.0 (commit 6caaee842e94), recompile 4 modules and print axioms of 26 declarations | PASS | validation_evidence/reproduction/formal, lean.log |
| Formal extension | Lean 4.19.0, compile ClausePhases and audit 11 new declarations | PASS | formal_extension/AXIOM/ClausePhases.lean/.olean; validation_evidence/formal_extension/lean.log |
| Native ANF64 | SAT3, R3 AXQIR, QFabric compiler and 2048-site tableau rebuild; compare original binaries and replay | PASS | validation_evidence/reproduction/rebuild, native_rebuild.log |
| Exact finite phase circuit | Original native Q30 execution, independent C11 direct Walsh sums and Python integer Walsh butterfly | 12/12; 1,408 coefficients per implementation | validation_evidence/reproduction/phase, checks/results.json |
| Independent SAT solver | CaDiCaL 2.1.3 and CaDiCaL 2.1.2; check actual DIMACS models and RUP/LRAT | Both 12/12 (7 SAT, 5 UNSAT) | validation_evidence/reproduction/checks; cadical_2_1_2/ |
| External proof checker | CakeLPR on actual UNSAT LRAT from both solver versions | 10/10 certificates accepted, tampered certificate rejected | cake_lpr_crosscheck.log; cake_lpr_2_1_3_and_negative.log |
| Parity | Native CAELUM/GF(2) adapter, independent original-clause and row-combination checks | 202/202 (100 SAT, 100 UNSAT, 2 large cases) | validation_evidence/reproduction/parity; parity.log |
| HIL | Four original ANF64 run cases, journal reversal and witness checks | 4/4 journal reversal; 2 SAT, 1 UNSAT, 1 UNKNOWN | validation_evidence/hil/results.json and raw outputs |
| Exact new local reference | Integer coordinates in Z[z]/(z^8+1), z=exp(iπ/8) | 2,048 signed clause/angle comparisons, 32 duplicate cases, 24 forced assignments | reference_circuit/source, validation_evidence/exact_reference |
| Corrupt controls | Alter amplitude and LRAT; separately submit corrupted LRAT to CakeLPR | Rejected | check records and CakeLPR output |
| Source archive integrity | Original checkpoint SHA256SUMS before/after original reproduction | PASS | integrity_before.log and integrity_after.log |

## Independent compiled extension
The C11 implementation uses direct dense mixer products rather than the Python gate simulator and checks exact satisfying probabilities in cyclotomic coordinates. All 2,048 probability vectors match after rational-denominator normalization. Both forced-literal basis cases are checked independently. GCC ASan/UBSan produces identical results; LeakSanitizer could not run under the environment and leak detection was disabled for the second run. Source, executable, complete TSVs, logs and crosscheck are in reference_circuit/ and validation_evidence/exact_c11/.

## Toolchain and claim scope
Lean's kernel checks actual proof terms. Original four modules and the extension jointly have 37 audited declarations. Some rely on standard Lean axioms; inspect the full print-axioms receipts. No custom axiom, sorry or admit is introduced in the extension. Its BitVec 4 index arithmetic checks the roots-of-unity exponent representation, not full complex Hilbert-space semantics. The paper's duplicate-family refutation uses a separate ordinary mathematical argument to extend this identity to arbitrary n and schedule length.

CaDiCaL returns 10 on SAT, 20 on UNSAT. Its model is checked clause by clause, and its UNSAT proof is checked independently by the project's supported positive-hint RUP/LRAT verifier and CakeLPR. CakeLPR's wrapper returns exit zero even in the observed rejection; acceptance is determined by its explicit VERIFIED UNSAT message, not exit code alone. The failed-line diagnostic is preserved.

The native Q30 state-vector amplitude comparisons are finite-precision, with measured error and leakage reported in the actual JSON. Python and C11 reference methods are verification only. Exact cyclotomic tests use integer coefficient vectors with a common power-of-two denominator, not approximate amplitude arithmetic. These tests are finite and do not prove OQ-2. The new reference uses Python and is not the native ANF64 core. No new native implementation of OQ-2 is claimed.

The 2,048-site QFabric tableau replay is a supported native instruction profile. CPU RDSEED and HIL journal reversal are not a physical QPU. The bounded native general solver returned UNKNOWN for critical_random_n200, with no witness or UNSAT certificate claimed.

## Other tools from the verification engine
- Lean 4.36.0 Compact fingerprints and compatibility probe are documented. Its missing Init.olean.private prevents source compilation. LeanChecker, LeanChecker Paranoid, Lean4Lean, Nanoda, Con-Leche and Con-Ron in that toolchain require compatible exports. No fresh 4.36 export of the 4.19 project was available; none is represented as an independent proof check of these declarations.
- CakePB and VeriPB target pseudo-Boolean proof formats. The current proof objects are Boolean DIMACS/LRAT and Lean terms. No pseudo-Boolean certificate is supplied; they are not applicable to this claim set. FLINT, Arb and ACB target arithmetic domains, not this Boolean/phase theorem package. Lean Blueprint is documentation tooling, not a proof kernel.
- External toolchain distributions are deliberately omitted from the release. The project-owned sources, checker source, compiled outputs, logs and certificates are retained.

## What is not proved
The universal satisfying-mass guarantee OQ-2 is open. A proof for all explicit formulas and an actual uniform polynomial schedule generator are both required. OQ-1 is refuted as stated by the duplicate family; it is not a refutation of NP ⊆ BQP. No finite validation corpus can close those complexity statements.
