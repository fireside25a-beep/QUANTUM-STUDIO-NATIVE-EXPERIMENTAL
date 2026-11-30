---
title: "Studio Quantum AXIOM — Native Canonical Merge R1"
subtitle: "Engineering Supplement, Source Reconciliation and Reproducible Qualification"
author: "Quantum AXIOM — project engineering documentation"
date: "16 November 2026"
lang: en
---

# Executive abstract

This supplemental publication reconciles the complete **Studio Quantum AXIOM / Canonical Merge R1** release supplied on 15 November 2026 with the distinct **AXIOM QFabric 0.3.4** technical publication portfolio. It is an engineering update, **not a claim that the 0.3.4 QWatch machine source has been merged into the 0.3.3 runtime**. The original four 0.3.3 technical volumes, their complete master, original diagrams and the 0.3.4 QWatch addendum remain published separately in the same documentation tree.

The executable core uses first-party ANF64 native x86-64 machine code in a Linux-hosted ELF envelope. The one active Studio flow joins a bounded QISA experiment, a mathematically reversible Z3 cellular epoch, QJournal evidence and a read-only native inspector. It preserves separately qualified Quantum AXIOM 0.4 execution families. A CPU-native result, exact mathematical quantum-state transform and a physical hardware qubit experiment are *not interchangeable evidence claims*.

![Source-grounded executed versus separately documented architecture. Solid paths are within the qualified Studio R1; the documentary QWatch lane and future external HIL gate are dashed.](../DIAGRAMS/08_STUDIO_R1_NATIVE_ARCHITECTURE.png)

# 1. Input identity and archival scope

The release starts from **two separate supplied archives**. The native Studio archive is `STUDIO_QUANTUM_AXIOM_CANONICAL_MERGE_R1_COMPLETE_20261115.zip` and the documentation archive is `AXIOM_QFABRIC_034_DOCUMENTATION_PORTFOLIO_PDF_ODT_LATEX.zip`. The former contains 3,432 entries / roughly 594.9 MB extracted. The latter contains 101 entries / roughly 10.9 MB extracted. Archive hashes and freshly captured release metadata are recorded in the adjacent `RELEASE/verification/` folder. Neither original uploaded archive was overwritten.

The R1 active base is named **QFabric 0.3.3**. It includes an embedded **Quantum AXIOM 0.4** tree and an additive `qfabric/native/studio_canonical/` first-party lattice implementation. The R1 source map under `Studio Quantum AXIOM/CANONICAL_SOURCE_MAP.json` is the appropriate member-level identity register. The previously published **QFabric 0.3.4 QWatch** publication provides a separately source-audited input/receipt contract and source filenames; the actual canonical `0.3.4` native source volume is not included in this supplied R1 runtime.

A checked document does not substitute for physical source bytes: no compile, binary signature, hash or full 0.3.4 integration claim is made for missing runtime code.

# 2. Native architecture and execution domains

## 2.1 CPU-to-QISA machine envelope

A first-party ANF64 compiler emits native x86-64 executables. The R1 Studio uses `RUN_STUDIO_QUANTUM_AXIOM.sh` as a host-side launcher and `qfabric/native/studio_canonical/source/studio_lattice_engine.anf` as its native causal-lattice source. The selected build receives a **48-byte `QEREQ001` input**, executes under the qualified Linux ELF system-call envelope, emits a typed native record, and hands that record to a native read-only view. The capability inspector separately accepts a **40-byte `QACT0001` candidate** and reports necessary mathematical eligibility conditions. It does not implement a universal quantum state-space adapter.

Native computation in this release is not a C, Rust or Python reimplementation of the declared Studio kernels. The test harness uses Python/oracle/reference programs where indicated; shell/Python are not claimed as a stand-alone operating system.

## 2.2 Causal cellular epoch

The active mode uses a Z3 (integers modulo 3) reversible phase lattice with **3, 6, 12 or 24 local cells**. Two multi-phase schedules are checked for reversible round-trips; the local schedule and ownership constraints are bounded, not advertised as an arbitrary entangled distributed quantum computer. The chosen orientation-0 qualified baseline is the default. CAELUM 0.4.1 trained QR Q20 inference is a separate **explicit opt-in** controller path. The lattice controller and quantum computation are connected within this bounded causal activity; the CAELUM mathematical model does not prove a performance gain or general quantum machine-learning advantage.

## 2.3 Quantum execution contracts

The single Studio catalog preserves several different previously qualified domains:

| Named domain | Execution contract | Important non-equivalence |
|---|---|---|
| Causal Cellular QISA | Exact three-qubit QISA operation and 3/6/12/24 native Z3 cell schedule | Not a generalized many-qubit dense executor |
| Quantum State | Exact native full-state, up to eight qubits under supported input semantics | Does not automatically extend to arbitrary 56 qubits |
| Exact Paths | Exact target basis amplitude under bounded Hadamard/path work; tested register width up to 2,048 | Returns a requested amplitude, not arbitrary complete state |
| Hidden Shift | Family-qualified non-Clifford bent hidden-shift 4–56 qubit execution | Specialized family, not arbitrary 56-qubit dense execution |
| SpinLiquid | 2,048-site bonds and 3,072-site ancilla/tableau profile | Not experimentally verified many-body physical apparatus |
| Resonance | Q30 fixed-point and independent native IQFT up to 20 qubits | Numerical approximation has a separate precision contract |
| QJournal / QStudio | Exact state/event capsule, verified replay and native trace inspection | FNV corruption detection is not authentication |

These domains are **separately admitted and qualified**. Presence in one source tree or capability catalog does not imply proven lossless transfer of an arbitrary state among them.

# 3. Records, observation and QWatch version separation

The 0.3.3 QJournal-1 representation preserves a typed `QJNL0001` capsule with original exact `QFR2` state/event bytes. Native replay can compare the recorded state and measurement events; the previous technical volumes contain its exact field widths, validity checks and negative-record cases. A read-only Studio inspector displays verified fields. The hash in this format is FNV-1a for error detection only; it is **not a signature**.

The **0.3.4 QWatch-1** addendum describes a source-audited incremental first-party native verifier consuming concatenated `QJNL0001` capsules and producing a `QWPG0001` receipt on full validation. Its specification provides ordered checksums, exact bounds and negative test evidence from the original 0.3.4 study. This derivative release contains that original reference publication in `BOOKS/05_QWATCH_034_NATIVE_ENGINEERING_ADDENDUM.md`, plus its PDF/ODT/LaTeX/diagram, **not a newly recovered QWatch binary/source volume**. Its originally recorded 93/93 individual receipt checks and 22 negative cases must not be recounted as newly executed here.

A deterministic ordered receipt does not by itself enforce monotonicity, external authentication, durable power-loss journaling, indefinite supervised scheduling, or independent hardware causality. A separately verified source+binary merge and all 0.3.4 acceptance scripts are prerequisites to claiming a full 0.3.4 runtime in Studio.

# 4. Fresh reproducible native evidence — 16 November 2026

The supplied R1 working tree was copied into the launch directory. Verifiers executed against that **derived working copy**. The original user ZIPs remain the archival witness. New raw command output and captured exit codes are distributed under `RELEASE/verification/`.

| Test or command | Observed outcome | Limits of inference |
|---|---|---|
| `RESTORE_STUDIO_NATIVE_MODES.py` | Exit 0; 371 hash-checked native executable modes restored | Verifies bytes/modes, not a hardware QPU |
| `VERIFY_STUDIO_QUANTUM_AXIOM.sh` | Exit 0; 96 native QISA executions; 22 admitted, 2,260 refused capability candidates | Bounded source-linked Studio profile |
| `VERIFY_CANONICAL_033_NATIVE.sh` | Exit 0; inherited full QFabric 0.3.3 and QJournal/trace regression | Not the missing 0.3.4 source |
| `RESTORE_VERIFY_COHERENT_EPOCH.sh` | Exit 0; triad, weave, entropy and causal native acceptance | Independent concurrency is not parallel entangled computation |
| `VERIFY_QAXIOM_DEV_STUDIO.sh` | Exit 0; 64 native programmes, 16 hardware-RDSEED cases, independent oracle | Still a Linux-hosted non-graphical console |
| Quantum AXIOM 0.4 `scripts/release/VERIFY_RELEASE.sh` | Reached its `PASS: ... full native release verification` terminal line; complete constituent regression and source pins also show pass | The orchestration shell exit code was not separately captured by the tool supervisor; do not equate textual pass with an independently recorded exit integer |
| QFabric 0.3.4 `VERIFY_CANONICAL_034_NATIVE.sh` | **NOT RUN** | 0.3.4 engine bytes not supplied in runtime archive |

The newly reported `VERIFY_STUDIO_QUANTUM_AXIOM.sh` control summary includes 96 native QISA executions (24 each for four cell sizes), 14 hardware-RDSEED cases, 104 independent CAELUM prediction parities, 832 amplitude queries, 104 actual QJournal sealing/replays, 49 negative records refused, three invalid request refusals, 720 random reversible round trips and eight independent parallel executions. These are measurements of the qualified code path, **not proof of physical quantum apparatus**. Reproducibility of RDSEED-dependent exact outputs is a defined recorded-input problem; fresh entropy words should not be misrepresented as byte-identical results.

The original separate 0.4 full release qualification covers native State, Exact Paths, Hidden Shift, SpinLiquid and Resonance. A family-qualified exact 56-qubit result does not prove generalized quantum computational advantage. See first-party source and original evidence directories for execution-specific precision, width, work and memory limits.

# 5. Rebuild / run / refusal reproduction

From the `Studio Quantum AXIOM/` child directory:

```bash
python3 RESTORE_STUDIO_NATIVE_MODES.py
sh RUN_STUDIO_QUANTUM_AXIOM.sh --capabilities
sh RUN_STUDIO_QUANTUM_AXIOM.sh --demo 3
sh RUN_STUDIO_QUANTUM_AXIOM.sh --demo 6
sh RUN_STUDIO_QUANTUM_AXIOM.sh --demo 12
sh RUN_STUDIO_QUANTUM_AXIOM.sh --demo 24
sh RUN_STUDIO_QUANTUM_AXIOM.sh --demo ml
sh VERIFY_STUDIO_QUANTUM_AXIOM.sh
```

Additional inherited regressions run **sequentially**, because they rebuild binaries and regenerate test files:

```bash
cd AXIOM-QFabric-0.3.3
sh VERIFY_CANONICAL_033_NATIVE.sh
sh RESTORE_VERIFY_COHERENT_EPOCH.sh
sh VERIFY_QAXIOM_DEV_STUDIO.sh
cd Quantum-AXIOM-0.4
sh scripts/release/VERIFY_RELEASE.sh
```

Running these scripts inside an uploaded read-only archive is unsupported. For full reproduction, use a Linux x86-64 writable extracted copy with the tool requirements shown in each preserved native test harness. The artifact `RELEASE/verification/FRESH_VERIFICATION_REPORT.md` records the run-to-result mapping.

# 6. Open gates: machine, science and HIL

The current integration retains several intentionally unresolved milestones:

1. **Versioned source integration.** Recover the exact canonical QFabric 0.3.4 QWatch runtime tree, verify its source hash and independent verification, then merge by owned causal contracts rather than relabelling 0.3.3.
2. **Execution and entropy.** Prove QISA consumption of native entropy with reproducible recorded-input replay and exact-once semantics; complete nonrational Born sampling and entropy-exhaustion treatment where relevant.
3. **Memory and scheduling.** Introduce path-sensitive QMem generation/revocation, true protected handles and independent intra-quantum-work ownership before claiming an OS-free native multitasking machine.
4. **Journals.** Establish authenticated, monotonic, tamper-resistant durable evidence with independent verifier, not just FNV.
5. **Physical system.** Obtain an independently powered quantum/HIL device, instrument timing, calibrated external signals, interface netlists and repeatable interventions. CPU hardware RDSEED alone is not a physical qubit.
6. **Product.** Deliver a functioning full graphical source editor/debugger/replay inspector only after its real edit/build/step/save/reopen acceptance passes; the present native console inspector is real but narrower.
7. **Science and performance.** Preserve separate mathematical domains and independent benchmarks; document hardware, precision, workload and uncertainty before speedup or generality claims.

The separate **38 R2/R3 gates and seven QFabric M1–M7 gates** remain recorded as distinct milestone registers. Neither attractive diagrams nor compiled documentation closes them.

# 7. Release provenance and publication methodology

The authoritative original documentation is immutable as supplied. The new `06_` files are derived publications. All user-supplied native machine source, executable corpus, test fixtures and original engineering references remain available in the delivered tree. Editable `.md`, `.odt`, `.tex`, `.dot`, and `.svg` files are distributed alongside final `.pdf` and `.png` publications. Git hosting/pushing and public release tagging are deliberate external deployment tasks and were not performed by the publication generator.

Source assertions in this supplement are grounded in `CANONICAL_SOURCE_MAP.json`, `VERIFIED_CAPABILITY_MATRIX.json`, `FINAL_NATIVE_ACCEPTANCE_R1.json`, the native entrypoints, the original 0.3.3 and 0.3.4 publication books and the 16 November 2026 observed test transcripts. This editorial volume makes no claim to a new, privately recovered source tree or independent physical measurement.
