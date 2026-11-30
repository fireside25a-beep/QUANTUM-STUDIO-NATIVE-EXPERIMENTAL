---
title: 'Studio Quantum AXIOM — Complete Current Engineering Dossier'
subtitle: 'QFabric 0.3.3 canonical technical books, separate QWatch 0.3.4 specification, Studio R1 engineering verification'
author: 'Quantum AXIOM — engineering documentation'
date: '16 November 2026'
lang: en
---

# Release edition and documentary boundaries

**Canonical machine foundation:** QFabric 0.3.3 with additive Studio Canonical Merge R1. **Separate publication:** QWatch-1 0.3.4 source-audited technical addendum. **Not claimed:** the QWatch 0.3.4 native runtime source is included in this release, or the 0.3.4 tests were freshly run. Do not treat an engineering specification as runtime source.

This compiled volume retains the full original 0.3.3 technical master in sequence, then appends the separately versioned 0.3.4 QWatch publication and the 2026-11-16 R1 integration supplement. Original editions are published separately, unchanged.

\newpage

# Part I. Canonical QFabric 0.3.3 technical master

# AXIOM QFabric — Complete Technical Documentation Portfolio

**Document edition:** 1.0 (2026-11-14)  
**Source release:** 0.3.3  
**Primary archive SHA-256:** `5b2512485121b46c52be63977c7a3c03420992283179490acc4a4743003c049b`

This master volume collects four source-audited publications. The engineering portfolio is not a certificate of physical-qubit operation, independent cold boot, full Studio or ISO conformance. See separate source indexes and complete open-gate ledgers.

# AXIOM QFabric — Engineering Portfolio and Scientific Release Dossier

**Release documented:** QFabric 0.3.3, 13 November 2026  
**Documentation edition:** 1.0, 14 November 2026  
**Classification:** Source-grounded engineering publication; verified bounded native execution, incomplete independent-machine objectives  
**Source anchor:** `AXIOM-QFabric-0.3.3-COMPLETE-NATIVE-QJOURNAL-STUDIO-CANONICAL.zip`  
**Canonical archive SHA-256:** `5b2512485121b46c52be63977c7a3c03420992283179490acc4a4743003c049b`

## Document control and reader contract

This portfolio accompanies the existing executable sources and verification evidence, not a newly implemented machine. The word **implemented** means the specified behavior is present in the inspected first-party ANF64-Q/QISA sources. **Tested** means there is a named verification script, source-linked input and recorded result. **Independently reproduced here** means a new verification performed as part of preparing the documentation; a prior release receipt alone is described instead as *recorded qualification*. **Planned** identifies a requirement without demonstrated completion. Any proposal for external electronics, freestanding boot or full Studio is explicitly a proposed design skeleton.

No claim of certification under ISO, CERN endorsement, external quantum hardware, physically measured entanglement, quantum speedup, complete language self-hosting or independently booted bare metal is made by this publication. The project architecture targets a first-party independent machine; the currently checked 0.3.3 artifacts still include an x86-64 ELF/Linux hosting boundary. Distinguishing *architecture intent* from *verified machine state* is essential to an auditable publication.

This dossier is organized after established scientific documentation practice: a release and artifact record, an operational guide, an explicit command/interface reference, a verification and validation record, a full source inventory, and controlled requirements traceability. These are organizational parallels, not declarations of conformity to any third-party standard.

## Executive overview

AXIOM QFabric is an independently developed, first-party ANF64-Q and QISA execution architecture built around CPU-commanded quantum-state operations, explicit classical feedforward, exact bounded cyclotomic arithmetic, hardware-backed entropy for supported measurements, and source-linked evidence. At the documented checkpoint the *machine execution code* is produced from ANF64-Q/ANF64 source and executed as native x86-64 instructions rather than through Python, C, Rust or a high-level quantum service. The native interpreter-free property does not imply independent processor silicon or quantum particles: the worker computes exact quantum-state coefficients on the host processor.

The high-level scientific proposition is to join state, measurement, control and replay in one language/machine family with exact, inspectable semantics. The engineering proposition is stronger: eventually replace the remaining host services with QBoot/QMachine, a first-party region/ownership ABI, a native developer Studio, and an independently measured physical device interface. The current release validates meaningful portions of the former, while the latter remains gated.

![Actual executed architecture, as observed in source](../DIAGRAMS/01_EXECUTED_ARCHITECTURE.png)

## Scope at the documented checkpoint

| Dimension | Verified or recorded state | Exclusions and limits |
|---|---|---|
| Build language | ANF64-Q quantum compiler and ANF64 machine sources; source-linked native ELF output | Does not constitute a fully typed general-purpose AXIOM high-level language |
| Execution | Bounded native cyclotomic state, H/T/Tdg/CX/CCZ and related exact gates; CPU feedback | Current fabric uses Linux syscall transport and a forked worker |
| Measurement | Exact rational Born-weight sampling with hardware RDSEED and rejection; selected exact measurements | Non-rational `A+B√2` sampling not implemented; finite retries fail closed |
| QMem/QCall | Nested owner acquire/transfer/release, BELL/READ/RESET, CFG join checks, GHZ inverses | No complete interprocedural, interrupt or freestanding handle runtime |
| QJournal | 48-byte QJournal-1 capsule retaining QFR bytes, native replay and native trace extraction | FNV is not cryptographic authentication; not power-loss durable |
| Studio | Genuine native CLI trace-ingress from measured QJournal records | No complete editor/debugger/display/session workflow |
| Physical interface | CPU CPUID and RDSEED hardware paths, RDTSC timing | No external physical qubit apparatus or instrumented HIL qualification |
| Full acceptance | 38 R2/R3 gates still open, 7 QFabric machine gates partial/open | Do not reclassify partial implementations as 38 completed milestones |

## Release and artifact identity

The sealed source archive contains **3,196 files and 592,772,360 source-tree payload bytes** (including historical preserved archives, tests, source and evidence). The canonical ZIP is 170,041,851 bytes, and its SHA-256 is printed on this document's title page. The delivery report records **3,196/3,196** reconstructed file hashes, **4/4** ZIP integrity checks, and native qualification exit code 0 after three-part reconstruction. The actual 0.3.3 verifier entry point is `VERIFY_CANONICAL_033_NATIVE.sh`.

For transparent inventory, the accompanying `REFERENCE/EVERY_FILE_SHA256.csv` contains path, size, ZIP CRC and SHA-256 for every original file; `SOURCE_MODULE_REGISTER.csv` and `ALL_NATIVE_LABELS.csv` preserve an exhaustive index of source and label declarations, including generated and inherited copies. `QFR_RECORD_INDEX.csv` catalogs the QFR evidence, and `QJOURNAL_RECORD_INDEX.csv` catalogs the journal corpus. These machine-readable annexes are integral parts of the publication; the PDF volumes intentionally do not repeat tens of thousands of duplicated label entries.

### Version and provenance lineage

![Source and milestone lineage](../DIAGRAMS/05_EVIDENCE_LINEAGE.png)

- **Quantum AXIOM G11 / R3 / R4 foundation:** inherited and preserved signed source and historical compiler/quantum-engine evidence under `Quantum-AXIOM-0.4/` and archival provenance.
- **QFabric 0.2.1:** independently packaged first-party QISA CPU/state worker, exact non-Clifford instruction support and source-linked native qualification. The original ZIP remains inside the preserved canonical archive collection.
- **QFabric 0.3.0:** three-qubit Basin-cell, dynamic CPU feedback and rejection-sampled rational Born probabilities, preserving irrational-case refusal.
- **QFabric 0.3.1:** QRegion ownership, typed QCall BELL/READ/RESET and measured feedback with real QISA lowering.
- **QFabric 0.3.2:** exact bounded CFG ownership snapshots and BELL/GHZ inverse services, with adversarial compiler refusals and native inverse-state evidence.
- **QFabric 0.3.3:** bounded native QJournal-1 seal/replay and first-party Studio trace ingress verified against genuine QFR states/events.

The embedded **Quantum AXIOM R4.6.2** research is a separate version family, not proof of a QFabric 0.4.2 release. The accessible 0.3.3 provenance explicitly lists QFabric 0.4.2 as not located. New publications must not silently overwrite the release boundary.

## The scientific and engineering contribution

### A cohesive exact-execution lane

Unlike a generic collection of quantum-circuit examples, QFabric couples a compile-time QISA frontend to an actual native worker and an independently observable classical-feedback path. A Basin program calls a typed state service, emits noncommuting H/T/Tdg/CCZ operations, records three measurements, reads acknowledged syndrome bits, and changes later gates based on those bits. The final QFR2 includes the complete native cyclotomic state and typed measurement records, permitting comparison beyond a printed answer or a probability histogram.

### Scope-specific exactness

Exactness is defined within a bounded `Z[ω]` representation. Source-defined gates operate on a finite register; the measurements' branch norms may carry an integer and a square-root-of-two component. For rational branch norms, accepted hardware RDSEED words are converted into unbiased selected outcomes using rejection rather than modulo arithmetic. For the general irrational part, the current worker refuses rather than replacing the probability with a heuristic or a nominal half-and-half outcome. Source-backed refusal is part of the scientific result.

### An auditable event chain

The 0.3.3 capsule copies the raw QFR bytes without lossy interpretation. Its native replay executable accepts one separately obtained QFR only when the record matches in all quantum and classical fields, allowing the elapsed-cycle word to vary. The Studio-ingress program consumes that same journal, verifies it and prints the measured instruction step, source qubit, classical destination and outcome. This is an actual connected trace path, not a mock UI.

## Evidence ledger — representative accepted results

| Evidence family | Release-recorded acceptance | Evidence location |
|---|---|---|
| Basin selected branches | 8/8 exact histories and full-state fixtures | `qfabric/basin/independent_analytic_vectors/` and `qfabric/basin/evidence/` |
| Basin hardware measurement | 24 fresh RDSEED runs; further 256-run sampling campaign | `CONTINUATION_CONTROL/BASIN_NATIVE_BORN_SAMPLER_CONTRACT.md` |
| QRegion and QCall | Nested ownership and instruction-equivalent service lowering; incorrect paths refused | `qfabric/qmem/` and `CONTINUATION_CONTROL/0_3_1_ACCEPTANCE/` |
| Exact control-flow joins | 255 accepted exact joins with a valid gate; 257 budget overflow refused | `qfabric/qmem/cfg_uncompute_acceptance/` |
| GHZ inverse and sampling | 8/8 basis inverse checks and 64 hardware-RDSEED GHZ runs | `CONTINUATION_CONTROL/0_3_2_ACCEPTANCE/` |
| QJournal and trace ingress | 93 genuine records, 16 additional fresh RDSEED runs, corruption refusals | `CONTINUATION_CONTROL/0_3_3_ACCEPTANCE/` |
| Full inherited gate | Native qualification exit 0 and unchanged baseline source hashes | `FINAL_RELEASE_VERIFICATION.json`; `VERIFY_CANONICAL_033_NATIVE.sh` |

This table cites *release-recorded* tests. Reproduction of the native test suite requires the appropriate host processor and exact release tree. The documentation publisher has verified archive structure and source identities; unless accompanied by a fresh execution log, documentation generation must not be mistaken for a new native-execution campaign.

## Research positioning and external comparators

The design shares the general need for typed quantum/classical effects and explicit target restrictions with **OpenQASM 3**, but QFabric is not asserted to implement the OpenQASM grammar or to be compatible with any vendor device. The QIR Alliance describes a different LLVM-based quantum intermediate representation and staged target lowering. Both are useful documentation comparisons, not descriptions of the present QFabric compiler.

CERN's Open Data model emphasizes preserving research outputs alongside software, explanatory documentation, stable identifiers and explicit licenses. Cisco's release documentation deliberately separates release notes, technology-specific configuration guides, command references and operational diagnostics. ISO/IEC/IEEE 15289 provides lifecycle-documentation information-item organization; ISO/IEC/IEEE 29148 informs controlled requirements and traceability; ISO/IEC 25010:2023 is a useful quality-characteristics classification. Our publication follows these broad *practices* but has not undergone an audit against the standards' full texts or any certification scheme.

## What a reader can reproduce today

A reader who possesses the sealed 0.3.3 ZIP can verify its archive SHA-256, extract it into a new directory, inspect first-party `.anf` source and historical receipts, and (with a suitable Linux x86-64 processor) run the versioned native acceptance supervisor. The tests can write into their working tree; always execute on a disposable extraction rather than inside the sole archive copy. The original and new documentation archives should remain separately hashed.

A reader cannot legitimately reconstruct external quantum hardware, independent power/clock domains or a functioning standalone Studio from this release alone. No hardware netlist, KiCad schematic, PCB layout, component values, calibration record or independent oscilloscope dataset was located inside the 0.3.3 source tree. The accompanying hardware drawings are requirements-level concepts, not safety-reviewed build instructions.

## Controlled claims register

| Claim identifier | May be stated | Must not be stated |
|---|---|---|
| CL-001 | QFabric source compiler and native x86-64 QISA execution exist | A complete independent instruction-set processor has been fabricated |
| CL-002 | Bounded non-Clifford exact-state transformations and selected histories pass | General arbitrary-width universal quantum execution is solved |
| CL-003 | CPUID-gated RDSEED contributes entropy to supported measurements | Hardware entropy implies quantum hardware or certified randomness |
| CL-004 | QJournal replay detects mismatched records and preserves QFR2 bytes | The FNV envelope is a secure chain or durable recovery service |
| CL-005 | Trace ingress interprets 93 recorded QISA event histories | A full interactive native QStudio has been delivered |
| CL-006 | QMem/QCall checks reject documented alias/effect hazards | All ownership across interrupts, exceptions and modules is proven |
| CL-007 | Hardware-interface research and proposed blueprints can be published | Proposed circuits have been fabricated or physically qualified |
| CL-008 | The exact 0.3.3 file inventory and source lineage are archived | An unavailable QFabric 0.4.2 can be reconstructed by renaming |

## Publication package, authoring and future citation

This companion release supplies four editable OpenDocument volumes, four archival-reading PDFs, a multi-chapter XeLaTeX/Overleaf source project, diagrams with editable Graphviz `.dot`, an HTML reading set and machine-readable evidence/requirements registers. No project copyright ownership or third-party licensing is changed by publication. Prior to public release, the maintainer must review all inherited notices, choose a distribution license where the ownership is clear, and obtain a DOI only when the final package is deposited; none is fabricated in advance.

Recommended citation *draft* (no invented DOI): *AXIOM QFabric, Engineering Portfolio and Native Machine Documentation, release 0.3.3, documentation edition 1.0 (2026-11-14), archived source SHA-256 `5b251248...3c049b`*. The long digest must be copied from the verification manifest in formal citations.

## External guidance and publication references

1. CERN Open Data, preservation and DOI practice: https://opendata.cern/docs/about
2. CERN Open Hardware Licence v2 (license options, not automatically adopted): https://cern-ohl.web.cern.ch/
3. Cisco technical documentation taxonomy: https://www.cisco.com/c/en/us/docs/technical-documentation.html
4. ISO/IEC/IEEE 15289:2019, documentation information items: https://www.iso.org/standard/74909.html
5. ISO/IEC/IEEE 29148:2018, requirements engineering: https://www.iso.org/standard/72089.html
6. ISO/IEC 25010:2023, product quality model: https://www.iso.org/standard/78176.html
7. FAIR Principles for Research Software: https://www.nature.com/articles/s41597-022-01710-x
8. QIR specification: https://github.com/qir-alliance/qir-spec/blob/main/specification/README.md
9. OpenQASM language specification: https://openqasm.com/language/



# AXIOM QFabric — Native Architecture, Language, Interfaces and Data Formats

**Document:** QF-ARCH-033-R1 | **Source:** frozen QFabric 0.3.3 | **Edition:** 14 November 2026  
**Boundary:** Executed native x86-64 ANF64-Q machine path and source-implemented contracts; explicitly *not* a freestanding boot certificate.

## 1. Architecture at a glance

![Inspected executed architecture](../DIAGRAMS/01_EXECUTED_ARCHITECTURE.png)

The actual program path begins in `qfabric/native/anf_qfabric_compiler.anf` and produces x86-64 native ELF objects. In the inspected runtime, CPU program and quantum-state worker exchange QISA micro-operations through an mmap shared command ring after `fork`. The worker applies exact bounded cyclotomic gates, projects actual measured outcomes and acknowledges each command. The CPU may read acknowledged C-register bits and submit conditional operations. On stop, QFabric emits a typed QFR2 record. The newer native journal and trace components operate on these actual emitted bytes.

The source makes a precise claim: the quantum-state calculation is a first-party native execution engine, not a Python/C/Rust library call. Its environment is still hosted by Linux system calls. Calling it bare-metal would conflict with the source itself; the independent QBoot/QMachine intention is documented as a future acceptance target rather than silently replacing this topology.

### 1.1 Authoritative source modules

| Contract | Actual file | Purpose |
|---|---|---|
| Native source compiler | `qfabric/native/anf_qfabric_compiler.anf` | ANF64-Q parser, lexical/CFG effects, machine encoding, source-to-QISA lowering |
| Worker and transport | `qfabric/native/qfabric_runtime.anf` | CPU/worker loop, shared command ring, RDSEED gates, QFR2 output |
| Exact-state gates | `qfabric/native/exact_gates_qfabric.anf` | Cyclotomic H/phase/controlled gates, permutation, state transforms |
| Exact measurement | `qfabric/native/exact_measurement_qfabric.anf` | Projectors, branch norms, typed measurement events |
| Static storage | `qfabric/native/qfabric_storage.anf` | Source-declared storage and ABI labels |
| QMem/QCall Basin program | `qfabric/native/programs/basin_cell_qmem_qcall.anf` | Three-qubit measured feedback using ownership and typed services |
| Source-selected Basin program | `qfabric/native/programs/basin_cell_cpu_feedback_qisa.anf` | Earlier explicit CPU-read program with three measurements |
| Native journal seal | `qfabric/native/journal/qjournal_seal.anf` | Full QFR2 bytes into QJNL0001 with bounded validation |
| Native journal replay | `qfabric/native/journal/qjournal_replay.anf` | Exact state/event comparison and replay receipt |
| Native trace inspector | `qfabric/native/journal/qstudio_trace_inspector.anf` | Verified event display; CLI, not full GUI |
| Foundation compiler | `Quantum-AXIOM-0.4/engine/native/selfhost/compiler.anf` | Inherited G11 ANF64 bootstrap and compiler generations |
| Foundation optional representation | `Quantum-AXIOM-0.4/native/optin_tableau_v2/` | Distinct explicit tableau path, not general automatic routing |

The accompanying `REFERENCE/SOURCE_MODULE_REGISTER.csv` enumerates all source and script files from the sealed original, including their byte lengths, line counts, labels and SHA-256. `REFERENCE/ALL_NATIVE_LABELS.csv` is the line-accurate complete label occurrence index; it includes generated composite sources and historical duplicates and is not an API commitment.

## 2. ANF64 machine primitives and compilation

The source represents machine operations in ANF64 textual directives. This is not interchangeable with C or a conventional managed-language API. Representative implemented primitives visible in the compiler and its input include `code`, `label`, `imm`, `addr`, `mov`, `add`, `sub`, `load`, `store`, `load8`, `store8`, `shl`, `or`, `and`, `cmp`, `test`, conditional jumps, `call`, `ret`, `syscall`, `rdtsc`, `rdseed` and byte/data directives. Numbered register arguments refer to native register-encoding order; preserve the exact compiler implementation rather than translating the numbers into an invented abstract machine calling convention.

The actual top-level binary builder takes an ANF source stream on standard input and writes a native ELF to standard output. A verified self-hosting boundary is represented by generation-to-generation byte identity under the preserved foundation compiler. This establishes deterministic code generation for those specific inputs, *not* closure of the planned all-language self-hosting milestone.

### 2.1 Source-to-native build path

```text
ANF64-Q program + qfabric_runtime.anf + exact_gates_qfabric.anf
    + exact_measurement_qfabric.anf + state storage/tableau support
    -> first-party ANF64-Q compiler
    -> native x86-64 ELF with QISA command submission
    -> actual state/event record (QFR2)
```

The selected verification script is `VERIFY_CANONICAL_033_NATIVE.sh`. Its parent `VERIFY_CANONICAL_032_NATIVE.sh` preserves 0.3.2 qualification before adding the 0.3.3 journal and trace tests. `qfabric/REBUILD_ALL_NATIVE.sh` describes the nine inherited native export products. A documentation consumer should run these only in a copied tree on a compatible host, not alter a signed preserved archive.

### 2.2 Quantum instruction forms exposed by source

The following table distinguishes *source-accepted forms* from abstract semantic promises. Each name is grounded in compiler labels or the inspected Basin program; complete gate families and optional backend features also appear in the `exact_gates_qfabric.anf` worker.

| Form | Effect | Native lowering or check |
|---|---|---|
| `qfabric` | Enable QISA emission | Establishes front-end quantum instruction context |
| `qh Qn` | Hadamard on owned qubit | Opcode 1; exact cyclotomic state gate |
| `qt Qn` / `qtdg Qn` | T phase or inverse | Opcodes 2/3; exact phase permutation |
| `qcx Qa Qb` | Controlled bit flip | Opcode 4; requires distinct live owners in a scoped region |
| `qx Qn` / `qz Qn` | Pauli bit/phase | Opcodes 5/6 |
| `qccz Qa Qb Qc` | Three-controlled sign | Opcode 7; aliasing and live-owner checks |
| `qmeas Cn Qm` | Measure and record Cbit | Opcode 8 with selector 2; supports bounded unbiased rational sampler |
| `qmeas0` / `qmeas1` | Selected branch measurement | Opcode 8 with selector 0 or 1; explicit conditional projection |
| `qif1 Cn qx|qz|qt|qtdg|qh Qm` | True-branch conditional native gate | Requires prior measurement effect for Cn |
| `qif0 Cn ...` | False-branch conditional native gate | Requires prior measurement effect for Cn |
| `qregion` / `qend` | Open/close lexical QMem scope | Region ownership state checked at bounded control-flow joins |
| `qown Qn` | Acquire unique owner | Slot occupancy and region checks |
| `qpass Qn` | Transfer owned state to parent | Unique transfer, no duplicate alias |
| `qrelease Qn` | Release live owned state | Cannot leave live ownership at protected region end |
| `qcall BELL Qa Qb` | Bell entangling service | Emits H(Qa), CX(Qa,Qb) |
| `qcall GHZ Qa Qb Qc` | Three-qubit GHZ service | Emits H(Qa), CX(Qa,Qb), CX(Qa,Qc) |
| `qcall UNBELL Qa Qb` | Inverse Bell service | Emits CX(Qa,Qb), H(Qa) |
| `qcall UNGHZ Qa Qb Qc` | Inverse GHZ service | Inverts GHZ entangling sequence |
| `qcall READ Cn` | Typed acknowledged classical observation | Requires measured Cn; returns 0/1 in native R0 |
| `qcall RESET Cn Qm` | Measured reset | Emits QISA measurement Cn,Qm then conditional X(Qm) |

These are a documented subset of actual accepted source forms and the verified service additions, not a generated promise of an exhaustive language grammar. Full native entry points/labels and source files are indexed in the accompanying machine-readable annex; the inherited foundation's separate language and packet formats retain their own documents.

## 3. QMem ownership and effect rules

The optional-scoped QMem model was introduced to prevent accidental duplication or unbounded use of a quantum-state capability. It tracks a compile-local register of ownership slots. The 0.3.2 compiler adds exact snapshots of **2,048 owner slots plus measured-Cbit effects** at control-flow joins; up to **256** snapshots are admitted in the bounded profile. The negative test corpus demonstrates that a branch skipping `qrelease`, a read of Cn before measurement, a jump out of scope, or a return/call through live ownership must refuse without a runnable executable.

This static model is particularly important when entangled states are manipulated by CPU-dependent branches: two branches may not reconverge with contradictory sets of live owners or measurement effects. The source-visible control-flow restrictions are bounded and are not a full formal proof for arbitrary interrupts, self-modifying code, interprocedural exceptions or unbounded dynamic handles. Those are M1 acceptance gaps.

### 3.1 A complete source-backed pattern

```text
qfabric
qregion
qown Q0
qown Q1
qregion
qown Q2
qpass Q2
qend
qcall BELL Q1 Q2
qh Q0
qt Q0
qccz Q0 Q1 Q2
qmeas C0 Q0
qmeas C1 Q1
qcall READ C1
... conditional native CPU feedback ...
qrelease Q2
qrelease Q1
qrelease Q0
qend
```

The actual complete Basin program is `qfabric/native/programs/basin_cell_qmem_qcall.anf`; the shortened presentation above is an explanatory excerpt and must not be substituted for that source as a build input.

### 3.2 QCall READ and QReset ABI

`qcall READ Cn` checks the recorded measurement-effect bit at compile time. Its lowering sets a native Cbit mask and calls `qcpu_read_classical`, whose worker-acknowledged shared classical word is read without a new host callback. The source comments specify **R9 = typed Cbit mask; R0 = 0 or 1** as the QCall READ ABI. The application is therefore not required to calculate its own mmap offsets to observe the syndrome.

`qcall RESET Cn Qm` does **not** clear a host-side array. It requires a fresh classical destination Cn and an owned Qm, then lowers to measured `qmeas` plus a conditional X. The result is a definite post-measurement qubit state accompanied by a real measurement event; this is a nonunitary operation with an observable classical effect, unlike the reversible inverse services.

## 4. Native fabric protocol

The inspected runtime uses an SPSC command ring in a 32,768-byte mmap region. A command slot occupies **two aligned 64-bit words**. One word includes the low eight opcode bits and packed qubit/classical operands; the worker acknowledgment uses producer/consumer counters. Source comments identify bit positions: op bits `[0..7]`, primary qubit `[8..18]`, second operand `[19..29]`, third operand/selector `[30..40]`. This is the current host-execution ABI, not a PCIe/MMIO or physical quantum-device bus specification.

The runtime first checks CPU features with CPUID. It accepts the RDSEED instruction only when the identified host supports it. The command worker applies live state gates and measurement, stores the classical word, and publishes the acknowledgment before the CPU proceeds. Unsupported opcodes, invalid register indices, alias hazards, impossible selected measurement branches and bounded budget overruns are rejection paths.

### 4.1 CPU and quantum instruction path

![Source-anchored Basin measurement and feedback](../DIAGRAMS/02_QISA_FEEDBACK.png){ width=78% }

At QISA measurement, a worker computes exact branch norms, and the resulting classical Cbit is communicated back. The CPU's native control flow can then issue X, Z, T, Tdg or H according to the verified syndrome. For the three-qubit Basin experiment the third measurement follows corrections to Q2, and a further Q0 correction is conditioned on C2. A deliberate mutation of that read was reported to alter the final native state, demonstrating a genuine causal dependency.

### 4.2 Native limitations and bounds

| Resource | Verified bounded contract | Consequence |
|---|---|---|
| Exact-state register | Current worker width 1–8 qubits | Does not imply arbitrary large amplitude vectors |
| Classical measurement slots | C0 through C63 with distinct mask storage | High-Cbit boundary tests include C37 and C63 |
| Command ring | 64 occupied slots before refusal | Source-defined bounded producer/worker queue |
| QJournal events | At most 64 events for journal capsule format | Longer runs require a new versioned format/streaming contract |
| Journal width | 1–8 qubits, complete state `2^n` rows | Journal not a general large-state dump format |
| QMem exact join snapshots | 2,048 ownership slots × bounded 256 labels | 257-join stress case refused without output |
| Opt-in tableau | Separate tested width up to 2,048 | May never silently replace a general non-Clifford path |
| Host | Linux-hosted syscalls `mmap`, `fork`, `wait4`, `write` | M2 freestanding boot is not closed |

Source-defined checks and tests take precedence over extrapolation. Some bounds in different inherited foundation executors are distinct; do not merge their stated widths or performance results into a single universal machine claim.

## 5. QFR2 — exact result ABI

The 0.3.x worker writes a **10-word (80-byte) little-endian u64 header**, followed by each complete state coefficient row (32 bytes: four signed 64-bit cyclotomic coefficients) and a set of **64-byte typed measurement events**. The exact-state profile's total frame length is

$$L_{\mathrm{QFR}}=80+32\cdot 2^n+64\cdot M,$$

where `n` is the number of state qubits and `M` is the event count. The 0.3.3 trace inspector validates this equation before displaying any event.

### 5.1 Header word layout

| Offset | Word | Meaning from source |
|---:|---:|---|
| 0 | 0 | QFR magic `355110488238` |
| 8 | 1 | Output format version (`2` exact-state, `3` optional tableau result) |
| 16 | 2 | Requested qubit width |
| 24 | 3 | Completed producer command sequence counter |
| 32 | 4 | Emitted measurement-event count |
| 40 | 5 | Exact-state normalization/H-count field |
| 48 | 6 | Classical measurement-bit word |
| 56 | 7 | State row count (normally `2^n` in exact profile) |
| 64 | 8 | Worker entropy-read counter |
| 72 | 9 | Elapsed host RDTSC cycles across the native job |

The header layout is derived by reading the actual `finish_cpu` exporter and cross-checking a native QFR in the archive. It is a source-backed snapshot for 0.3.3; future incompatible fields require explicit format versioning.

### 5.2 State row and event layout

For each basis index `j`, four signed little-endian 64-bit integers are stored as `(a0,a1,a2,a3)`, representing the coefficient `a0+a1 ω+a2 ω²+a3 ω³` under the documented common normalization. The array has `2^n` such rows, not a compressed list of nonzero coefficients. No floating-point approximation is introduced by serialization.

The first 40 bytes of each typed event are at offsets `0,8,16,24,32` within the 64-byte record: instruction step, qubit index, Cbit index, selected outcome and denominator/weight value. Remaining native fields are retained verbatim as additional source-specific event payload and must not be overwritten by a generic formatter. A recorded Basin history `000` has three step labels `(12,13,14)` for Q0→C0, Q1→C1 and Q2→C2. The source journal inspector verifies strictly increasing event steps.

An actual 528-byte Basin QFR2 consists of 80 header bytes + 8×32 exact-state bytes + 3×64 event bytes. The machine-readable `QFR_RECORD_INDEX.csv` records the individual width, event count, state count, cycles and file hash for the entire available `.qfr` corpus, including intentionally malformed test products where present.

## 6. QJournal-1 and replay ABI

![Binary result and journal capsule structure](../DIAGRAMS/03_RECORDS.png)

`qjournal_seal.anf` accepts a complete validated QFR2 input and prefixes a **48-byte** `QJNL0001` capsule. The header contains six u64 words: magic, journal version, original QFR length, event count, state count and a **FNV-1a 64-bit** error-detection digest. The QFR bytes follow without normalization. `qjournal_replay.anf` accepts a capsule plus a separately generated native QFR2 and checks the complete original state and event content for equality.

The sole tolerated mismatch is the elapsed-RDTSC word at QFR header bytes `[72..79]`. Corrupt journal bytes, wrong version, invalid widths and event order, mutant quantum/classical content or truncated inputs are refused without a success record. The acceptance script checks that the emitted QJREPLAY certificate is 40 bytes. Neither FNV nor this certificate is an authenticated proof or a durable power-loss journal.

### 6.1 Studio trace ingress

`qstudio_trace_inspector.anf` reads a complete, validated capsule. It checks the declared frame size and event contents *before* printing visible rows; a corrupted capsule yields no misleading trace. The CLI output includes:

```text
step=12 Q0 -> C0 = 0
step=13 Q1 -> C1 = 0
step=14 Q2 -> C2 = 0
```

This observed trace is from a selected Basin history and illustrates the output fields, not a universal outcome. The 0.3.3 suite verifies 93 real journal histories; editor, project models, source-level breakpoints, a GUI and independent display/input are missing.

## 7. Determinism, replay and entropy contracts

A selected measurement requests a specified branch and can be checked exactly against independent fixtures without consuming entropy. In contrast, when the actual measurement selector requests hardware sampling, `worker_entropy_measure` gates CPUID/RDSEED, computes two exact branch weights and only accepts the bounded rational case. It builds a bitmask to generate a candidate integer range, rejects candidates outside the true total weight, and compares the accepted integer to the zero-branch weight. It retries at most 128 times and refuses without fallback when no legal accepted word is drawn.

The replay contract is about equality of observed quantum and classical records under an independently obtained execution, not reproduction of the original RDSEED word. The native result records an entropy-read count, **not the original full entropy words**. A future authenticated journal with entropy provenance would need a versioned event schema and a separately accepted integrity/authenticity design; this is still an open M4 gate.

## 8. Compatibility boundaries and versioning rules

- A QFR2 exact-state reader must check magic, version, width, `2^n` row count, frame size, event count, each event index and nonzero accepted denominators. Unknown versions are failures, not reasons for best-effort parsing.
- A journal reader must validate QJNL0001 before using its original payload, including the capsule length, FNV checksum and inner QFR2 schema. The checksum cannot be called a cryptographic signature.
- An optional tableau profile is a separate executor with different output semantics; never reinterpret its digest as a full complex vector.
- The historical QFabric 0.2.1 ZIP, 0.3.0 ZIP, 0.3.1 ZIP and G11/R3 foundation objects are preserved sources. Version numbers of embedded foundation components are not QFabric package versions.
- Current native ELF still depends on host system-call ABI, even if its source is ANF64 rather than C. A freestanding QBoot publication must include an independently captured first instruction and a separate machine/system ABI proof.

## 9. Engineering checklist for a new API or opcode

A new native service must document the source token, syntax, owner/borrow requirements, typed classical effects, opcode and operand packing, exact mathematical transform, possible error states, replay output, runtime budgets, independent oracle and explicit negative corpus. It must produce an independently verifiable versioned artifact. The source path, hash, test command, result and external hardware applicability must be added to the claim register.

## 10. Source reference and publisher notes

All contracts in this book are grounded in `qfabric/native/`, `qfabric/native/programs/`, `qfabric/native/journal/`, the 0.3.3 acceptance scripts and embedded provenance. The full label and file indexes are machine-readable companion annexes. The inherited architecture SVGs are copied into `DIAGRAMS/INHERITED_ORIGINALS/` with their original byte identity, while the six new diagrams in this publication are explanatory publication figures with explicit executed/proposed labels.



# AXIOM QFabric — Mathematical Semantics, Exact Vectors and Verification Evidence

**Document:** QF-MATH-033-R1 | **Anchor:** 0.3.3 canonical source and typed original witnesses  
**Evidence policy:** Exact source-derived mathematics, recorded test evidence and proposed future proofs are separated. No external physical measurement is inferred from the CPU engine.

## 1. Mathematical objects and result equivalence

The bounded native exact-state lane stores a complex amplitude for every computational-basis index. Its chosen algebraic basis is cyclotomic rather than a normal floating-point approximation. Let

$$\omega=\exp(i\pi/4),\qquad \omega^4=-1,\qquad \mathbb{Z}[\omega]=\{a_0+a_1\omega+a_2\omega^2+a_3\omega^3\mid a_j\in\mathbb{Z}\}.$$

A state with `n` logical qubit indices and a shared normalization exponent `h` is represented in the bounded source model as

$$|\psi\rangle=2^{-h/2}\sum_{b=0}^{2^n-1}\left(a_{b0}+a_{b1}\omega+a_{b2}\omega^2+a_{b3}\omega^3\right)|b\rangle.$$

Each vector row is four signed 64-bit integers in the machine output. The exponent `h` belongs to the typed result header, not a hidden floating-point correction. The algebra must be kept exact when comparing states; converting to complex128 is an optional *independent oracle* and must carry declared numerical tolerance rather than claim binary identity.

This mathematical description follows the source comments in `qfabric/native/exact_gates_qfabric.anf`, the QFR writer, and the eight explicit Basin fixtures in `qfabric/basin/independent_analytic_vectors/ANALYTIC_REFERENCE.json`. It does not assert that all planned tensor, observable or high-width paths use this same representation.

### 1.1 Basis indexing and native rows

For a width-3 example, basis indices are `0..7`. Each row occupies 32 bytes as four consecutive signed 64-bit integers. A complete width-3 vector therefore uses 256 bytes of amplitude rows. An actual QFR selected Basin frame includes three 64-byte measurement events and an 80-byte header, giving 528 total bytes. A 256-byte `.exact256` witness encodes the state component alone, not the complete eventful QFR record.

## 2. Gate algebra and dataflow

The implemented exact gate engine provides basic Clifford and non-Clifford operations and source-linked multi-qubit permutations. Below is a concise mathematical reference for the verified forms; gate ordering follows the QISA program, while internal normalization and integer overflow handling follow the first-party source.

### 2.1 Single-qubit transformations

$$X=\begin{pmatrix}0&1\\1&0\end{pmatrix},\quad Z=\begin{pmatrix}1&0\\0&-1\end{pmatrix},\quad H=\frac{1}{\sqrt2}\begin{pmatrix}1&1\\1&-1\end{pmatrix}.$$

$$T=\begin{pmatrix}1&0\\0&\omega\end{pmatrix},\quad T^\dagger=\begin{pmatrix}1&0\\0&\omega^{-1}\end{pmatrix}.$$

For a target qubit `q`, X permutes the pair of basis rows whose `q` bits differ; Z multiplies states with bit `q=1` by `-1`; T/Tdg rotate the exact cyclotomic coefficient basis. H mixes paired rows with an additional factor of `1/sqrt(2)` represented through the shared normalization counter. The source also contains Y, S, Sdg, SWAP, CZ and CCX entry labels; their existence in the worker does not imply each is exposed as a public source-language token in every frontend.

### 2.2 Controlled operations

For a basis vector of bits `a,b,c`, the implemented gate families include

$$\operatorname{CX}_{a,b}|a,b\rangle=|a,b\oplus a\rangle,$$

$$\operatorname{CZ}_{a,b}|a,b\rangle=(-1)^{ab}|a,b\rangle,$$

$$\operatorname{CCZ}_{a,b,c}|a,b,c\rangle=(-1)^{abc}|a,b,c\rangle.$$

The three-qubit Basin combines CCZ with interleaved H, T and Tdg. Because these transforms do not all commute, the experiment is not reducible to an idle phase accumulator. The reference corpus tests the resulting full cyclotomic state after selected histories, rather than only an output bit or gate count.

### 2.3 Entangle and uncompute services

The typed services reduce to actual QISA operations:

$$\mathrm{BELL}(a,b)=\mathrm{CX}_{a\to b}\,H_a,$$

$$\mathrm{UNBELL}(a,b)=H_a\,\mathrm{CX}_{a\to b},$$

$$\mathrm{GHZ}(a,b,c)=\mathrm{CX}_{a\to c}\,\mathrm{CX}_{a\to b}\,H_a,$$

with inverse sequences written in reverse gate order. By unitarity of H and CX, properly ordered inverse services satisfy

$$U_{\mathrm{Bell}}^\dagger U_{\mathrm{Bell}}=I,\qquad U_{\mathrm{GHZ}}^\dagger U_{\mathrm{GHZ}}=I.$$

The recorded 0.3.2 acceptance checks all eight computational-basis inputs for the width-3 GHZ inverse. That is a strong finite exact test of this particular implementation and width; it does not prove universal reversible compilation or safe ancilla management for arbitrary programs.

## 3. Measurement and conditional state

For an ideal state `|ψ⟩`, let `P_{q,b}` be the projector onto outcome `b ∈ {0,1}` on qubit `q`. The Born weight before normalization is

$$w_b=\langle\psi|P_{q,b}|\psi\rangle,\qquad p_b=\frac{w_b}{w_0+w_1}.$$

Where the selected branch has nonzero weight, the conditional state is

$$|\psi_b\rangle=\frac{P_{q,b}|\psi\rangle}{\sqrt{w_b}}.$$

The source's exact measurement helper computes projected states and unnormalized weights. An explicitly selected source instruction (`qmeas0`, `qmeas1`) requests one legal outcome; a genuine entropy-selected `qmeas` chooses a branch based on a sampled word. These are distinct experimental modes and must be identified separately in an evidence record.

### 3.1 The rational-weight contract

The exact arithmetic can produce weight components of the form

$$w_b=A_b+B_b\sqrt2.$$

For **both `B_0=B_1=0`** and nonnegative integer `A_0,A_1`, the worker admits hardware sampling if `0 < A_0+A_1 ≤ 2^{62}`. It checks arithmetic overflow before creating a finite selection interval. This is a constrained, explicitly defined probability class, not arbitrary algebraic probability sampling.

For nonzero irrational terms, the source currently **refuses**. No untested limiting-precision scheme is relabeled exact. A future sampler might use an independently proved bitstream algorithm with a bounded refusal policy; such a design would be a separate M4 feature with explicit proof and error/test budgets, not a modification of the current result.

### 3.2 Proof of the admitted rejection sampler

Let `D=A_0+A_1`, with `1 ≤ D ≤ 2^62`. Set `R=2^{ceil(log2 D)}` and mask each fresh RDSEED word to the range `[0,R-1]`. If the masked value `x` satisfies `x ≥ D`, reject and request a new word. Otherwise select branch zero when `x < A_0`, and branch one when `A_0 ≤ x < D`.

Assuming each masked hardware word is uniform over `[0,R-1]`, conditional on acceptance every integer in `[0,D-1]` has equal probability; hence

$$\Pr(0\mid\text{accepted})=\frac{A_0}{D},\qquad \Pr(1\mid\text{accepted})=\frac{A_1}{D}.$$

Mask-and-reject therefore avoids the modulo bias that would arise from simply computing `x mod D` when `D` is not a power of two. The code enforces a **128-attempt upper bound** and refuses if no accepted word arrives, or RDSEED is unavailable/exhausted. This bounded failure probability is a necessary part of the profile, so the contract is *unbiased conditional on acceptance* and does not promise termination for every possible hardware sequence. RDSEED quality certification is outside this result.

### 3.3 Third Basin measurement

The preserved source analysis records exact unnormalized weights **2/8 and 6/8** at the third Basin measurement, giving conditional probabilities **1/4** and **3/4**. A 256-run native hardware-RDSEED campaign recorded **54 zero outcomes and 202 one outcomes**. Those observed frequencies do not independently certify a random-number source or external quantum behavior; they show that real hardware entropy is entering the bounded native branch-selection path and that measured outcomes are collected, rather than fixed by a forced half-and-half branch.

## 4. Complete independent Basin reference vectors

The fixture source uses 5 Hadamards and identifies selected histories as bit strings `C0 C1 C2`. The listed coefficients are *source-provided nonzero cyclotomic rows*, not floating approximations. Exact expected `.exact256` files are indexed by SHA-256 in the companion JSON and CSV registers.

| History | Nonzero basis | Coefficients `(a0,a1,a2,a3)` | Witness basename |
|---|---:|---|---|
| 000 | 0 | (0, 1, 0, -1) | `expected_000.exact256` |
| 001 | 5 | (1, 2, -1, 0) | `expected_001.exact256` |
| 010 | 2 | (0, -1, 0, 1) | `expected_010.exact256` |
| 011 | 7 | (-1, 2, 1, 0) | `expected_011.exact256` |
| 100 | 1 | (0, 1, 0, -1) | `expected_100.exact256` |
| 101 | 4 | (1, 2, -1, 0) | `expected_101.exact256` |
| 110 | 3 | (0, -1, 0, 1) | `expected_110.exact256` |
| 111 | 6 | (-1, 2, 1, 0) | `expected_111.exact256` |

The complete fixtures have all eight basis rows including the zeros; a presentation table showing only nonzero rows must not be used as a replacement for the original witness bytes. The accepted comparison checks all 8 × 4 integer coefficient fields in each history.

### 4.1 Verified illustrative record

One original selected Basin `000` QFR2 file is 528 bytes and has header words:

```text
magic=355110488238; version=2; width=3; completed_sequence=16
measurement_events=3; normalization_count=5; classical_word=0
state_rows=8; accepted_rdseed_count=0; elapsed_cycles=variable
```

The three actual binary measurement event tuples begin with:

```text
step 12: Q0 -> C0, observed 0
step 13: Q1 -> C1, observed 0
step 14: Q2 -> C2, observed 0
```

That example was taken from the archived `qfabric/qjournal/qualification/basin_000.extracted_qfr` bytes. The RDTSC elapsed value in the historical record is run-specific and is intentionally not an invariant in journal replay.

## 5. QReset as an observable quantum operation

The source `qcall RESET Cn Qm` performs a measurement of Qm, records the actual outcome into Cn, and uses a conditional X to map a measured one to zero. For any pre-measurement state with possibly entangled environment, the operation is not unitary on the target alone. The conditional post-measurement state is recorded and testable. This is not equivalent to clearing a classical variable, discarding an amplitude vector or silently preparing a new fake output.

The 0.3.1 evidence reports 48 fresh RDSEED-backed QReset runs, with full-state comparisons to selected independently specified branches. The underlying effect order—measure, acknowledge classical syndrome, conditionally correct—must be preserved in the compiler and any future optimization. In particular, commuting a CPU observation across the measurement would change the semantics of the program.

## 6. Quantum/classical feedback correctness

![Executed source-anchored Basin control](../DIAGRAMS/02_QISA_FEEDBACK.png){ width=78% }

The source implements a strict causal sequence: a gate changes the exact state; measurement produces a classical bit, an event and a conditional state; the worker acknowledges the classical result; the CPU reads it; the CPU selects subsequent QISA gates. The true input to feedback is the acknowledged C-register word, not a reconstructed model of the selected history. A source mutation that changes which Cbit is read is expected to produce a different final quantum state when the corresponding bits differ, and this effect was covered by the accepted 0.3.1 mutation campaign.

### 6.1 Trace-equivalence versus state-equivalence

A useful verification distinction for future extensions is:

1. **State equivalence:** all native cyclotomic coefficient rows and normalization fields match an independent expected state.
2. **Effect equivalence:** measurement order, measured qubit, destination Cbit, observed result, and permitted selected-branch weights match.
3. **Control equivalence:** the subsequent CPU and QISA gate sequence depends on the actual recorded Cbit as specified.
4. **Replay equivalence:** the persisted result and an independently obtained second result match in all quantum/classical fields, with only explicitly variable timing exempted.
5. **Physical causality:** an independently powered device produces calibrated externally measured outputs in response to a controlled intervention. The current QFabric record does **not** satisfy this fifth level.

The first four levels are different evidence obligations. The fifth cannot be inferred from the others.

## 7. Test portfolio and negative-case matrix

| Gate group | Positive evidence | Negative/adversarial behavior |
|---|---|---|
| Native compiler generation | Byte-identical generation-linked output for targeted programs | Invalid syntax, invalid ownership or effects refuses without executable |
| Basin exact output | 8/8 selected histories; 24 hardware entropy reruns; complete state/event fixtures | Source feedback mutation changes output; illegal Cbit read refused |
| Born sampler | Unbiased rational selection algorithm, real RDSEED inputs, 256 recorded sample outcomes | Missing CPU feature, unsupported irrational term, zero/overflow weight, retry exhaustion refuse |
| QMem control-flow | Exact owner/effect joins, 255 joins with valid QISA instruction | 9 previously accepted unsafe branches rejected; 257 joins refuse |
| BELL/GHZ inverses | QISA-equivalent lowering, 8/8 width-3 inverse basis checks | Alias, owner omissions and invalid operations rejected |
| QReset | Measurement + conditional X and fresh RDSEED state witnesses | Cbit reused or read early, unowned target rejected |
| QJournal-1 | 93 complete native capsules and exact-state replays | Header/version/width/event/denominator damage, truncated QFR, corrupted journal, state/event/classical mutation refused |
| Trace ingress | 93 native measured traces interpreted by ANF64 source | Corrupted journal produces no partial misleading trace |
| Inherited foundation | 9 native exports and signed original source hashes | Full independent freestanding/physical acceptance not available |

### 7.1 Reader's verification procedure

Run the full native suite from an isolated extracted copy. The historical command is:

```sh
sh VERIFY_CANONICAL_033_NATIVE.sh
```

The verifier invokes earlier version gates, the native QJournal supervisor, the native trace inspector and the frozen foundation SHA check. Its `CONTINUATION_CONTROL/0_3_3_ACCEPTANCE/` directory contains individual logs. All logs, compiler outputs and immutable source pins should be preserved with the published package; if the host processor lacks the instruction support assumed by the verified profile, record an environmental refusal rather than replacing RDSEED with a pseudorandom generator.

### 7.2 A scientifically meaningful change record

When a future source revision changes a native gate, measurement, journal schema or QCall contract, the change dossier should contain: parent and child source hashes; affected labels; the exact algebraic claim; at least one independent oracle; all complete output vectors; negative input cases; machine and host hardware identification; raw RDSEED-event provenance where introduced; timing methodology; and explicit acceptance/decline against the versioned gate. A mere changed executable hash is not a scientifically meaningful proof of equivalence.

## 8. Why this is not a claim of physical qubits

A mathematical complex state executed by native CPU instructions is still a mathematical state, even when the instruction stream is self-hosted and the random draws are supplied by silicon RDSEED. Physical-qubit evidence requires an independent device and a documented physical encoding, preparation, controlled gate, readout, calibration, uncertainty, instrument timestamps and power/clock isolation. The current dataset contains no such independently instrumented external apparatus. It would be unsound to describe the CPU-native state as physical entanglement or to compare RDTSC cycles to hardware-qubit gate time without a shared measured metric.

This precision protects the interesting engineering result. Exact source-to-native causal quantum-state computation and its measured classical effects are real and inspectable on their own terms; claiming unmeasured physical hardware would weaken, not strengthen, the publication.

## 9. Performance and uncertainty reporting rules

RDTSC timing counts cover the complete job and may include host scheduling and worker transport, not an isolated physical gate delay. Any performance chart must identify CPU model and CPUID flags, clock behavior, affinity, warm-up, input family, source commit, number of repetitions, failure count and raw samples. Report median, spread and outliers with clearly specified estimators; never calculate quantum advantage solely by dividing one unrelated benchmark number by another.

For the 256-run branch campaign, publication should show the raw count table and exact theoretical 1/4:3/4 distribution before any statistical inference. A sample histogram is not a proof of entropy-source independence; a formal randomness assessment would require a separately designed study and, for applicable standards, independent validation.

## 10. Machine-readable annexes and verification authority

The documentation companion includes:

- `EVERY_FILE_SHA256.csv`: exact source-tree inventory and cryptographic file identity.
- `SOURCE_MODULE_REGISTER.csv`: all recognized `.anf`, `.S`, `.sh`, AXIR-family source locations and label counts.
- `ALL_NATIVE_LABELS.csv`: 47,909 line-accurate label occurrences (many are generated/historical, not distinct functions).
- `VECTOR_AND_BINARY_WITNESSES.csv`: all selected vector, binary packet, history and evidence suffixes with hashes and sizes.
- `QFR_RECORD_INDEX.csv`: 605 original QFR files, typed header summary when parseable, and per-file hash.
- `QJOURNAL_RECORD_INDEX.csv`: 100 original `.qj` files with version/length/event fields when parseable.
- `ANALYTIC_REFERENCE_ORIGINAL.json`: source-preserved complete Basin history fixture index.
- `ALL_45_REQUIREMENTS_TRACEABILITY.csv`: 38 R2/R3 milestones and seven machine-specific gates, including full original acceptance text.

The annexes are authoritative for file identity, not independent verification of any physics outside the already recorded tests. Source-backed tests and analytical derivations must remain distinguishable from the publisher's new editorial diagrams and any proposed hardware design.



# AXIOM QFabric — Release Operations, Independent-Machine Blueprint and Milestone Closure

**Document:** QF-OPS-033-R1 | **Source:** canonical 0.3.3 | **Edition:** 14 November 2026  
**Control statement:** All executable requirements and machine proposals in this volume are either directly source-anchored or explicitly labeled future acceptance. Publication is not a certificate of freestanding boot, physical qubits, ISO conformity or complete Studio.

## 1. Documentation package and installation order

A professional toolkit should not force readers to infer a supported platform from a glossy overview. This publication therefore has separate volumes for the portfolio and claim scope, the actual interfaces, exact mathematics/evidence, and operational/release/engineering obligations. This follows the useful separation seen in Cisco's configuration manuals, command references, release notes and troubleshooting, combined with the scientific provenance/metadata emphasis of CERN Open Data and the information-item framework of ISO/IEC/IEEE 15289.

### 1.1 Reading order by role

| Reader | Start here | Continue with |
|---|---|---|
| Project evaluator | Portfolio, scope and controlled claims | Scientific evidence; verification report; source SHA inventory |
| Native machine author | Architecture and ABI | QMem/QCall contract; original `.anf` sources; 38+7 acceptance ledger |
| Quantum mathematics reviewer | Exact-state section | Original eight exact vectors; all source/fixture hashes; mutation corpus |
| Release engineer | This operations volume | `README_FIRST_QFABRIC_033.md`, `FINAL_RELEASE_VERIFICATION.json` and full ZIP inventory |
| Hardware designer | Proposed HIL skeleton below | External instrument acceptance plan, CERN/ KiCad references and owner-approved licensing |
| Studio implementer | QStudio trace-ingress subsection | Real QFR2/QJournal schemas, source-level map gap and independent-machine UI gate |

The documentation companion is **separate from the sealed machine release**. Neither package mutates the compiler, runtime, test traces, QJournal capsules, signed G11 foundation or preserved predecessor ZIPs.

## 2. As-delivered source and environment

The observed 0.3.3 machine is source-compiled to native x86-64 ELF. Its inherited runtime uses Linux mmap/fork/wait4/read/write, a bounded command ring and CPUID/RDSEED; these are a documented current hosting boundary. The exact operating environment must be recorded for any fresh reproduction. Native code in ANF64-Q is not the same as an operating-system-independent first instruction.

**Practical prerequisites for reproducing the recorded test path:** an x86-64 Linux host; a CPU offering the required CPUID/RDSEED instructions; the entire extracted canonical archive; a writable disposable directory; a Bourne-compatible shell and standard verification utilities used by the scripts. These are prerequisites to the *existing* suite, not a new implementation platform specification.

### 2.1 Archive verification and safe extraction

From the directory containing the supplied official ZIP:

```sh
sha256sum AXIOM-QFabric-0.3.3-COMPLETE-NATIVE-QJOURNAL-STUDIO-CANONICAL.zip
unzip -t AXIOM-QFabric-0.3.3-COMPLETE-NATIVE-QJOURNAL-STUDIO-CANONICAL.zip
```

The exact expected canonical hash is

```text
5b2512485121b46c52be63977c7a3c03420992283179490acc4a4743003c049b
```

Do not run any native binary until both its origin and the supported runtime environment have been verified. Extract the ZIP into a clean, disposable working directory. Preserve a read-only original or a separately validated archive checksum. The full released tree contains **3,196 files and 592,772,360 bytes** of file payload; the ZIP also contains directory records that are not counted as files.

### 2.2 Native qualification command

```sh
cd AXIOM-QFabric-0.3.3
sh VERIFY_CANONICAL_033_NATIVE.sh
```

This command chains the 0.3.2 inherited acceptance, 0.3.3 ANF64 QJournal tests, Studio trace-ingress tests and original source pin checking. It may write logs, compiled outputs and temporary records. Do not execute it on the only preserved master; do not consider a historic PASS receipt sufficient to claim that the reader's current machine passed.

The source supervisor is `VERIFY_CANONICAL_033_NATIVE.sh`; its mandatory children are `qfabric/VERIFY_QJOURNAL_NATIVE.sh`, `qfabric/VERIFY_QSTUDIO_NATIVE_TRACE.sh` and the inherited `VERIFY_CANONICAL_032_NATIVE.sh`. The original 0.3.3 acceptance log and archive verification JSON are included in the parent release.

## 3. Reproducible release process

1. **Freeze identity:** pin parent ZIP SHA-256, exact source-tree file inventory, compiler generation, host CPU feature results and appropriate release date.
2. **Build in disposable tree:** run native compiler self-host identity and QISA binary rebuild without replacing inherited signed artifacts.
3. **Check semantics:** verify complete cyclotomic vectors, measurement event ordering, owner/effect refusals, actual CPU feedforward and negative mutational tests.
4. **Check entropy:** run genuine RDSEED-supported measurement tests; report unsupported or exhausted hardware as refusal rather than substitute a PRNG.
5. **Check journal:** seal actual complete QFR2 bytes, replay against an independently obtained record, reject state/event/classical corruption and invalid structural fields.
6. **Check Studio ingress:** inspect genuine capsules with native ANF64 inspector; verify that corrupted capsules produce no partial trace.
7. **Repackage and re-extract:** inventory all paths and hashes, verify split parts individually, reconstruct, then rerun full acceptance against the reconstructed tree.
8. **Publish clear status:** record completed partial milestones separately from closure of all acceptance conditions. Preserve known limitations, signatures and license notices. Do not silently promote a development artifact to a hardware-certified release.

### 3.1 Archival records required at publication

Every release should include an archive hash, source files with hashes, a build manifest, compiler-stage identities, a supported platform matrix, a test result with exact commands and exit codes, negative-case inventory, versioned format/ABI contracts, full raw measurement records, interpretation of measured timing, an updated requirements ledger, preserved external references and a change history. If any of these is absent, identify the missing part rather than fabricate an empty success header.

The provided `REFERENCE/` indexes are documentation-time catalogs extracted from the sealed 0.3.3 source. They are suitable inputs for an archival repository or DOI deposition after owner review, but they do not themselves create a DOI or guarantee reproducibility on unknown processors.

## 4. Native operation and troubleshooting reference

| Symptom or observation | Source-specific check | Interpretation/response |
|---|---|---|
| Compiler refuses early QCall READ | Check that the Cbit is measured on all paths before the call | This is a required effect safety property; do not suppress the error |
| Compiler refuses unsafe join | Inspect owner inventory and measured-Cbit effect at both incoming paths | Legal source must restore identical capabilities/effects before merge |
| Program rejected after too many joins | Check 256-bounded exact snapshot contract and whether the source emits a real gate | Preserve limit or implement a new independently qualified profile |
| RDSEED-dependent program fails | Check hardware CPUID feature, bounded RDSEED retry and norm legality | No pseudorandom or forced-outcome fallback is permitted |
| Irrational Born probability refused | Check exact `B` terms in A+B√2 branch weights | Native source deliberately refuses outside rational profile |
| Journal seal rejects QFR | Check magic, format version, width, row/event count, length, qubit/Cbit and denominator | Repair the upstream source, not the journal bytes |
| Replay rejects after a new run | Compare every typed quantum/classical byte except declared elapsed RDTSC | A mismatch is a scientific observation or format incompatibility; do not coerce success |
| Trace inspector prints nothing | Validate complete QJournal envelope, FNV digest and QFR2 record | The no-output refusal prevents displaying invented partial telemetry |
| Optional tableau output differs from exact state | Check explicit selected profile and different output ABI | Do not reinterpret tableau digest as a complete complex vector |
| ELF fails outside Linux | Read the actual syscalls in `qfabric_runtime.anf` | This is current hosting dependence, not evidence of a broken QBoot image |
| High Cbit anomaly | Check C0..C63 dedicated classical mask table and C37/C63 regression | Do not reuse qubit mask storage for classical word indexing |

## 5. Planned independent machine — architecture not yet completed

![Required proposed hardware and freestanding integration blocks](../DIAGRAMS/04_PHYSICAL_HIL_TARGET.png)

A fully independent AXIOM machine needs a genuine first-party boot path, not a Linux-hosted ELF with a different filename. The design target is CPU-to-QISA-to-CPU causal operation through QBoot, QMem, QCall and a bounded quantum execution/measurement path, with an explicit way to choose between CPU-native state execution and any separately instrumented external physical quantum device. These two environments must have distinct provenance, timing and result formats.

### 5.1 QBoot / QMachine acceptance checklist (proposed)

- Identify the physical target (CPU/board, firmware environment, reset vector, supported instruction set), including power-on state and documented first instruction.
- Specify a freestanding binary format and relocation/memory map; eliminate `mmap`, `fork`, `wait4`, `write` and other Linux ABI dependencies from the boot/runtime path rather than renaming them.
- Define first-party memory ownership and QCall service dispatch, static/dynamic handle generations and revocation; prove no invalid alias or stale-handle service call can escape.
- Design worker/command progression, memory ordering, interrupts and clock sources as a *machine contract* and test the actual instruction trace on the selected target; do not make a generic OS scheduler a substitute.
- Retain CPUID and RDSEED/RDRAND feature and provenance gates, with explicit refusal when unsupported. Entropy is not proof of quantum device operation.
- Establish a freestanding QJournal persistence/flush/recovery protocol with independently tested fault injection and authentic record chaining.
- Cold-boot on the named board with an external measurement instrument capturing reset and first observable action. Release evidence must include the board and firmware identities, power cycle record, trace and reproducible workload.

The current archive contains none of the required independently proven freestanding machine evidence. This is an **open M2 acceptance** contract.

## 6. Physical HIL engineering skeleton — deliberately not a fabricated circuit

A physical HIL demonstrator requires a separately powered and identified device, characterized control/readout transduction, independent measurement instruments and a repeatable intervention protocol. The available source tree contains no `.kicad_sch`, `.kicad_pcb`, Gerber, BOM, calibrated controller wiring map or oscilloscope capture establishing physical qubits. The proposed diagram therefore marks *unselected* hardware blocks as planned.

### 6.1 Engineering interface boundary record

| Boundary | Required recorded fields before hardware design | Present state |
|---|---|---|
| Processor to controller | CPU/board, logic levels, pins, maximum rates, isolation, deterministic pulse timestamps, error response | Not fixed in source |
| Controller to physical device | Device type, physical encoding, material/coupling, preparation/readout, control pulse amplitudes and limits | Not identified |
| Independent reference clock | Source, frequency, phase/drift/jitter, synchronisation diagram, calibration certificate | Not identified |
| Power and protective earth | Supplies, maximum voltages/currents, fuses, ESD, emergency stop, isolation, earth/ground drawing | Not identified |
| Readout chain | Sensor modality, bandwidth, gain, noise floor, ADC/instrument model, reference calibration | Not identified |
| Instrument evidence | Raw waveforms, timestamps, intervention ID, capture settings, uncertainty and independent reproduction | Not available |
| Machine interface | Versioned QCall/device ABI, timeout/fail-closed behavior, journal correlation and source IDs | Proposed |

A true schematic requires concrete and safe electrical parameters; this publication does **not** invent resistor/capacitor values or wire a nonexistent physical qubit to an unqualified controller. It provides editable Graphviz block drawings, a hardware-interface register and a required capture schema as the usable engineering skeleton.

### 6.2 Physical claim test protocol (proposed)

1. Select and independently identify the physical apparatus and the observed degree of freedom used as a qubit; measure preparation, coherence and readout visibility independent of the CPU state engine.
2. Draw, review and version a real controller/electronics schematic with isolation and instrument access points. Preserve both native editable CAD and neutral PDF/netlist/BOM exports.
3. Demonstrate controlled state preparation and at least two distinguishable interventions with raw captured readout traces and negative controls. A sampled CPU entropy bit cannot replace these traces.
4. Capture times synchronously from the processor command, external controller and independent instrument; record synchronization uncertainty, not only RDTSC cycles.
5. Compare observed distributions to a preregistered physical model with independent calibration and uncertainty bounds. Preserve failures and calibration drift.
6. Repeat with apparatus disconnected; ensure the machine reports unavailable physical device rather than silently substituting an internally computed complex-state result.
7. Release full source, controller firmware, KiCad CAD, instrument settings, raw waveforms, calibrated result, approvals and independent reproduction. Only then assess M5 closure.

### 6.3 Existing external engineering resources (references, not embedded machine hardware)

- CERN KiCad component libraries: https://gitlab.com/ohwr/cern-kicad-libs — public symbols/footprints for electronics design; not a ready-made quantum computer.
- CERN Open Hardware Licence v2: https://cern-ohl.web.cern.ch/ — licensing family with permissive and reciprocal variants; use requires owner choice, license notices and careful third-party attribution.
- KiCad official schematic workflow: https://docs.kicad.org/master/en/getting_started_in_kicad/getting_started_in_kicad.html — how to create and verify an actual circuit schematic and PCB layout.
- CERN Open Data preservation model: https://opendata.cern/docs/about — rationale for publishing machine-readable datasets alongside analysis software and documentation.

## 7. M6 — separate 3,072-site quantum reservoir

This requirement belongs to a separate preserved research/source family and is not a renamed Basin-cell. The current 0.3.3 archive did not yield an accepted native integration of that distinct full source line, and its M6 ledger is **OPEN**. Correct integration requires recovery of the exact archival bytes, hashes and original observables, followed by a typed QISA/state interface and independent per-site qualification.

Do not create 3,072 placeholder nodes in Studio and label them tested reservoir dynamics. A genuine accepted integration must identify its independent state variables, update rule, boundary conditions, observables, source compiler, reproducibility and actual measured output; any physical-versus-computed boundary must be explicit.

## 8. M7 — first-party QStudio product acceptance

![Actual trace ingress versus proposed Studio capabilities](../DIAGRAMS/06_STUDIO_ACCEPTANCE.png)

The **existing** 0.3.3 native trace inspector is a working, source-backed, ANF64 command-line component. It reads a validated QJournal-1 and prints real recorded steps, Cbit destinations and outcomes. Its 93/93 accepted histories are an important base, but there is no verified fully interactive native Studio executable with editor, menus, debugger, source map, native input/display, session persistence and device interface.

A *complete* Studio should be engineered as an instrument for actual source and machine state, not a decorative visualization.

### 8.1 Product workflow to satisfy M7 (proposed)

The acceptance project must be a real multi-module ANF64-Q project opened from disk. The operator edits a source file, compiles it using the first-party compiler, sees exact source-linked diagnostic locations, executes the emitted QISA machine image, pauses at a declared source/QISA effect boundary, inspects owned QRegion handles and recorded measured Cbits, then opens the resulting QJournal and compares the complete exact-state witness. The user must save/close/reopen the project and recover the same source history. The test must include a deliberate invalid owner/measurement error, a corrupted journal and a disconnected physical-device profile, with explicit refusal rather than fabricated UI results.

### 8.2 Mandatory Studio subsystems (proposed)

| Subsystem | Inputs from current source | Missing work and independent acceptance |
|---|---|---|
| Native editor/project model | ANF64-Q text and source hashes | Real editing/save/reopen, deterministic imports, multiple modules |
| Compile/build console | First-party source compiler and native result | Source maps, typed diagnostics and build provenance; no fake completion notices |
| Measurement viewer | Implemented journal trace CLI, QFR2 events | Connected timeline, exact selected-state visualization and unsupported-profile refusal |
| State/owner inspector | QMem owner/effect checks | Runtime state handles and source-linked transition history |
| Debugger | Native labels, instruction addresses, QISA sequence | Pause/step/replay provenance with illegal backward effect rejection |
| Device panel | HIL proposal only | Real separately measured hardware identity and calibration status |
| Portable native display/input | None verified | Independent machine UI, keyboard/pointer/screen drivers and cold-boot acceptance |
| Session recovery | Journal not durable | Authenticated storage, crash recovery and full state/working-tree reconstruction |

### 8.3 Source-level connection before visual design

Each visible measurement, state amplitude, error banner and resource reading must be obtained from a validated native event with an ID traceable to source and journal bytes. Add a source-map format before building timeline interactions; never reconstruct qubit identities by guessing from output row order. If the event stream lacks the fields required for a requested visual, treat it as a schema requirement and preserve the original engine/source rather than inventing telemetry.

## 9. Full R2/R3 and QFabric milestone control

This release preserves **38 broad milestones** (P00–P19 and Q00–Q17) plus seven separate machine-specific gates (M1–M7). The source ledger reports **zero fully closed** broad acceptance gates. The machine-specific ledger reports M1/M3/M4/M7 as `VERIFIED_PARTIAL` and M2/M5/M6 as `OPEN`. These are independent namespaces and must not be merged by matching numeric suffix alone.

The complete original acceptance language, prerequisites and source statuses for all 45 identifiers are preserved without paraphrase loss in `REFERENCE/ALL_45_REQUIREMENTS_TRACEABILITY.csv` and the two original JSON ledgers. The next tables give a compact document-navigation index; full acceptance requires fulfilling the original written gates, not only adding one new positive test.

### R2 P-series: P00–P19

| ID | Original milestone title | Baseline status | Final gate |
|---|---|---|---|
| P00 | Frozen baseline and recovered source map | PARTIAL | OPEN |
| P01 | AXIR and existing engines connected | PARTIAL | OPEN |
| P02 | AXIOM language foundation | PLANNED | OPEN |
| P03 | Quantum expressions, ownership and effects | PLANNED | OPEN |
| P04 | Verified pass engine | PLANNED | OPEN |
| P05 | Target legality, placement and schedule | PLANNED | OPEN |
| P06 | Native ABI and portable host code generation | PLANNED | OPEN |
| P07 | Fortran native integration and lowering | PLANNED | OPEN |
| P08 | Broader language compatibility | PLANNED | OPEN |
| P09 | Deterministic reusable compilation | PLANNED | OPEN |
| P10 | Native hybrid runtime | PLANNED | OPEN |
| P11 | Interchange and scientific numerical workloads | PLANNED | OPEN |
| P12 | Safe uncomputation and resource synthesis | PLANNED | OPEN |
| P13 | Logical quantum and fault-tolerant compilation | PLANNED | OPEN |
| P14 | Wider executors and heterogeneous targets | PARTIAL | OPEN |
| P15 | Formal semantics and adversarial qualification | PARTIAL | OPEN |
| P16 | Language self-hosting progression | PARTIAL | OPEN |
| P17 | Developer application | PLANNED | OPEN |
| P18 | Device execution and physical research | PLANNED | OPEN |
| P19 | Performance, publication and release | PLANNED | OPEN |

The complete original requirement, dependencies, tests and acceptance statement for every identifier are preserved verbatim in the companion source ledger and CSV.

### R3 Q-series: Q00–Q17

| ID | Original milestone title | Baseline status | Final gate |
|---|---|---|---|
| Q00 | Baseline | PARTIAL | OPEN |
| Q01 | Semantics and taxonomy | PLANNED | OPEN |
| Q02 | Native semantic IR seam | PARTIAL | OPEN |
| Q03 | Scalable exact tableau | PARTIAL | OPEN |
| Q04 | Alternate stabilizer paths | PLANNED | OPEN |
| Q05 | CPU kernels | PLANNED | OPEN |
| Q06 | Near-Clifford | PARTIAL | OPEN |
| Q07 | Tensor execution | PLANNED | OPEN |
| Q08 | Observable execution | PLANNED | OPEN |
| Q09 | Restricted special engines | PARTIAL | OPEN |
| Q10 | Certified dispatcher | PLANNED | OPEN |
| Q11 | Verified transforms | PLANNED | OPEN |
| Q12 | Native self-host and artifacts | PARTIAL | OPEN |
| Q13 | Science and language integration | PLANNED | OPEN |
| Q14 | Journals and entropy | PLANNED | OPEN |
| Q15 | Adversarial/formal qualification | PARTIAL | OPEN |
| Q16 | Native product | PLANNED | OPEN |
| Q17 | Release and publication | PLANNED | OPEN |

The complete original requirement, dependencies, tests and acceptance statement for every identifier are preserved verbatim in the companion source ledger and CSV.

### QFabric machine gates M1–M7

| ID | Current classification | Implementation/evidence and remaining boundary |
|---|---|---|
| M1 — QRegion/QMem/QCall ownership and ABI | VERIFIED_PARTIAL | General interprocedural/exception/interrupt ownership; dynamic versioned handle generations and revocation; runtime region isolation; freestanding QCall ABI |
| M2 — Independent QBoot and QMachine | OPEN | Boot image without Linux mmap/fork/wait4/write; trusted first instruction; QMachine memory/scheduling/interrupt/clock devices; baremetal execution independently traced |
| M3 — Quantum representations and state machine | VERIFIED_PARTIAL | Scalable non-Clifford and tensor/observable modes; certification and conversions; complete QState/QHistory semantics; legal dispatch |
| M4 — Exact measurement, entropy and replay | VERIFIED_PARTIAL | Algebraic nonrational exact Born sampling or certified refusal; entropy-exhaustion proof; cryptographically authenticated durable chained journal; recorded original RDSEED word provenance; OS-free live QJournal recovery |
| M5 — Externally measured physical HIL | OPEN | Identified separately powered physical qubit apparatus, gate/readout physics, electrode/controller bridge, synchronized independent instruments |
| M6 — Separate 3072-site native quantum reservoir | OPEN | Recover exact full reservoir bytes/provenance and implement source-linked typed QISA bridge; independent observables and acceptance |
| M7 — Real connected native QStudio and release | VERIFIED_PARTIAL | First-party full standalone editor/compiler debug UI, structured source maps, device instrumentation, independent native display/input, multi-module edit/compile/step/save/reopen session and crash recovery |

The seven machine-specific IDs are independent of the R2/R3 P/Q families. Their full recorded progress and individual acceptance requirements are in `QFABRIC_M1_M7_ORIGINAL.json`.


## 10. Engineering quality and external standards mapping

A strong documentation process may be **informed by** standards without claiming compliance. ISO/IEC/IEEE 15289:2019 identifies document information-item types; ISO/IEC/IEEE 29148:2018 describes requirements and traceability; ISO/IEC 25010:2023 supplies a quality-characteristic taxonomy; and the FAIR4RS guidance supports version-specific persistent metadata for scientific code. None of these texts has been copied wholesale into the project, and this documentation does not assert an audit or certification.

| Publication feature | External practice reflected | Concrete artifact here |
|---|---|---|
| Controlled release record | Cisco release notes and ISO/IEC/IEEE information-item discipline | Canonical ZIP hash, change/status matrix, publication control |
| Traceable requirements | ISO/IEC/IEEE 29148 | 38+7 canonical ledger, full acceptance statement and dependency index |
| Separate user and command manuals | Cisco technical documentation organization | Portfolio; native command/ABI reference; operating/verification guide |
| Evidence preservation | CERN Open Data / FAIR4RS | Original vector/QFR/QJournal source hashes, raw archive and machine-readable registries |
| Quality evaluation | ISO/IEC 25010:2023 | Explicit limitation/negative/acceptance matrix and release qualification |
| Open hardware discipline | CERN-OHL/ KiCad | Proposed hardware interface fields and CAD publishing requirements |
| Reproducible scientific writing | LaTeX/Overleaf | Editable source, bibliography and compiled PDFs |

## 11. Publication, legal and citation governance

Do not attach a new CERN OHL license to existing source without a proper ownership review. Some embedded original source and dataset notices may require retention and attribution. The hardware license may differ from the machine code, documentation and third-party mathematical reference data. Before release, prepare an SPDX-style component inventory, confirm copyright holders/attribution, remove any secrets from logs, verify original G11 signing status, and check a clean fresh extract.

If publishing in a repository or institutional archive, a durable archival identifier and suggested citation should be assigned only after the actual record is deposited. Preserve the full native source, exact test inputs/outputs, documentation and date of the verification snapshot. Provide a provenance note for every derived figure or performance table.

## 12. Documentation-release acceptance checklist

- [x] Exact 0.3.3 canonical archive identified by source hash and inspected.
- [x] Core native architecture and formats described using the actual source.
- [x] Complete machine-readable path and SHA inventory included.
- [x] Native label, vector, QFR and journal register included.
- [x] 38+7 milestone ledgers preserved without claiming closure.
- [x] Executed and proposed architecture diagrams visibly separated.
- [x] OpenDocument, LaTeX/Overleaf and readable PDF publications authored.
- [ ] Owner-reviewed software/hardware/documentation licensing and attribution.
- [ ] Independently cold-booted, instrumented OS-free QMachine hardware.
- [ ] Physical-qubit HIL data, calibration and raw instrument records.
- [ ] Complete first-party Studio acceptance workflow on identified hardware.
- [ ] Broad R2/R3 and machine-specific acceptance gates all individually closed.

The unchecked engineering items are not publication formatting defects; they are real project research and engineering milestones requiring additional source implementation and physical/operational evidence.

## 13. References and source scope

- Local authority: the frozen QFabric 0.3.3 ZIP; `qfabric/native/*`, `qfabric/native/journal/*`, `CONTINUATION_CONTROL/*`, `VERIFY_CANONICAL_033_NATIVE.sh`, original witness folders and native qualification logs.
- External publication organization: https://www.cisco.com/c/en/us/docs/technical-documentation.html ; https://www.iso.org/standard/74909.html ; https://www.iso.org/standard/72089.html ; https://www.iso.org/standard/78176.html
- Scientific preservation: https://opendata.cern/docs/about ; https://www.nature.com/articles/s41597-022-01710-x
- Hardware engineering: https://cern-ohl.web.cern.ch/ ; https://gitlab.com/ohwr/cern-kicad-libs ; https://docs.kicad.org/master/en/getting_started_in_kicad/getting_started_in_kicad.html





\newpage

# Part II. Separate QWatch-1 0.3.4 source-audited publication

# AXIOM QFabric 0.3.4 — QWatch-1 native engineering and mathematical contract

**Edition 1.0 | 14 November 2026 | Source-audited incremental release**

## 1. Relationship to the QFabric machine

QWatch-1 is an **additive first-party ANF64 verification path**. It does not substitute for the native QISA, exact-state engine, measured feedback or hardware RDSEED paths in the frozen 0.3.3 machine. Its input is a sequence of genuine `QJNL0001` capsules previously produced from native `QFR2` state and measurement records. It produces a deterministic binary **PONG** receipt after validating *every* capsule in the sequence. All source and output binaries are compiled through the existing ANF64-Q/G11 native compiler chain. No C, Rust or Python application runtime is used.

The original releases, signed foundation and old execution witnesses retain their own canonical identities. The new candidate does not claim external qubit measurement, physical entanglement, an OS-free boot, a fully working visual Studio or closure of any broad roadmap gate.

## 2. Sources and proof anchors

The machine-owned sources and their actual location relative to `qfabric/` are:

- **Native QWatch:** `native/watch/qwatch_chain.anf`.
- **Original QJournal-1:** `native/journal/qjournal_seal.anf` and `native/journal/qjournal_replay.anf`.
- **Existing Studio trace ingress:** `native/journal/qstudio_trace_inspector.anf`.
- **First-party compiler:** `bin/anf-qfabric.x86_64`, with independent frozen G11 compiler image `anf_stage3.x86_64` under `Quantum-AXIOM-0.4/engine/native/selfhost/`.
- **Source-linked measurement records:** `qjournal/qualification/` containing the 8 Basin, 5 GHZ/Bell, 64 RDSEED and 16 fresh-RDSEED capsules used in this test.
- **Native acceptance:** `VERIFY_QWATCH_NATIVE.sh`; optional independent test-only reference `qwatch/verify_qwatch_reference.py`.
- **Source-preservation and qualification receipts:** `CONTINUATION_CONTROL/0_3_4_ACCEPTANCE/` from the release root.

No source is inferred from a screenshot. All the preceding files were inspected in the recovered 0.3.3 tree and the generated new 0.3.4 candidate. See `SOURCE_PATH_INDEX.txt` for the full, unabridged paths.

## 3. QJournal and QFR binary formats

QWatch consumes a byte stream of consecutive, **complete** QJournal-1 records. A record consists of a 48-byte little-endian capsule followed by an original `QFR2` frame.

| Offset (bytes) | Width | QJournal-1 field | Requirement |
|---:|---:|---|---|
| 0 | 8 | `QJNL0001` magic | Exact bytes |
| 8 | 8 | Version | 1 |
| 16 | 8 | QFR payload byte count | 80..32768 |
| 24 | 8 | Measurement event count | 0..64 |
| 32 | 8 | Exact quantum-state entry count | `2^n` for `n` QFR qubits |
| 40 | 8 | FNV-1a-64 digest | Digest of *all* QFR2 payload bytes |
| 48 | variable | Original QFR2 payload | No replacement/normalization |

QFR2 declares 1..8 qubits and an 80-byte header. The exact frame length in this bounded profile is:

$$
L_{\mathrm{QFR}} = 80 + 32\,2^n + 64\,e,
\quad 1\le n\le8,\quad 0\le e\le64.
$$

QWatch validates QFR magic/version, declared state count, event count, exact byte length and every typed event: strictly increasing QISA instruction steps, valid qubit and C-bit indices, outcome in `{0,1}`, and nonzero recorded probability denominator. A corruption in a later frame prevents **all** PONG output, including receipts for earlier valid frames.

## 4. Deterministic PONG certificate

Upon valid end-of-stream QWatch emits exactly **48 bytes** with six unsigned little-endian 64-bit fields:

| Offset | Field | Value |
|---:|---|---|
| 0 | Magic | ASCII `QWPG0001` |
| 8 | Version | 1 |
| 16 | Record count | 1..128 |
| 24 | Input bytes | Entire serialized QJournal sequence |
| 32 | Event sum | Sum of verified native QFR event counts |
| 40 | Chain checksum | FNV-1a-64 of **every capsule byte in source order** |

The bounded stream is at most 262,144 bytes. It is evaluated sequentially; there is **no hidden worker scheduler**, external queue, mutable host memory representation of quantum states or unverified probability generator in QWatch.

For an input byte stream `b_0..b_(N-1)`, QWatch uses the standard FNV-1a recurrence:

$$
h_0=14695981039346656037,\qquad
h_{i+1}=\bigl((h_i\oplus b_i)\times1099511628211\bigr)\bmod2^{64}.
$$

The checksum changes when correctly framed records are reordered, but **reordering by itself is not refused**. A trusted independent expected PONG or external authenticated commitment is necessary for provenance checking. FNV-1a is an accidental corruption detector and is **not collision-resistant, authenticated, or a digital signature**. A malicious producer able to rewrite both data and checksum can defeat it. The QWatch receipt is not evidence that quantum hardware existed or that the original entropy word was preserved.

## 5. Native verification and actual measured input vectors

The native candidate was compiled by both ANF64-Q and the frozen G11 compiler, yielding byte-identical 5.8 KB native executables. The independent reference verifier is outside the quantum runtime. Its corpus consists of original *actual* QJournal capsules:

- 8 Basin selected quantum histories, 5 GHZ/Bell original coherent or measured histories;
- 64 preserved RDSEED-backed GHZ measurements and 16 previously recorded fresh RDSEED measurements;
- 93 individual receipt checks, valid 2/64/93/128-record sequences, and distinct reverse-order commitments;
- 22 negative/refusal inputs, including corrupted capsule magic, version, payload length, state/event counts, version repair with recalculated FNV, invalid measurement field values, truncation, unwanted trailing bytes, 129 records and oversized input;
- explicit check that a bad second record produces **zero** PONG output rather than an apparently valid first-record receipt.

The inherited 0.3.3 test suite was also rerun successfully in the mutable candidate. Sixteen new native RDSEED QFR files were copied to the 0.3.4 acceptance folder before all 3,196 original archive files were restored byte-for-byte; this avoids rewriting preserved evidence. These fresh inherited executions are **not** counted again as a new QWatch quantum backend.

### Reproduction

```sh
# From the 0.3.4 root: real first-party ANF64 code + native-only smoke test
sh qfabric/VERIFY_QWATCH_NATIVE.sh

# Optional independent test-only oracle and adversarial corpus
AXIOM_QWATCH_EXTERNAL_ORACLE=1 sh qfabric/VERIFY_QWATCH_NATIVE.sh

# Caution: inherited tests rewrite generated output in the current working tree.
sh VERIFY_CANONICAL_034_NATIVE.sh
```

## 6. Remaining acceptance gates and boundaries

QWatch advances **M4 / Q14 / P10** source-backed journal semantics and deterministic ordered evidence checking. It does not complete those gates. M4 still needs an authenticated durable journal, original entropy provenance, nonrational Born sampling semantics, entropy-exhaustion proofs and OS-free recovery. This source still compiles native executables for the existing Linux-hosted ELF environment. No new Linux library is introduced, but QWatch does **not** eliminate the inherited `mmap` / `fork` / `write` host boundary.

M1 path-sensitive QMem still needs dynamic generations and revocation, protected runtime handles and interprocedural/interrupt ownership. M2 independent cold boot requires physical target and real boot/interrupt evidence. M3 requires scalable and certified representation transitions with no hidden tableau fallback. M5 needs real externally powered qubit apparatus and independent instruments. M6 requires the independently located 3,072-site payload and a typed bridge, not a replacement with the three-qubit Basin experiment. M7 still needs a full connected first-party Studio, source-level debug and an actual end-to-end open/edit/build/step/save/reopen acceptance recording.

The exact **38 R2/R3** milestones and **7 QFabric M1–M7** milestone statuses are kept in separate canonical JSON ledgers. **Zero full gates are marked closed in this 0.3.4 increment.**

## 7. Watchdog and physical-system design readiness

The name **QWatch-1** describes an *input-driven verifier*: it does not run continuously, schedule its own future invocations, autonomously restart a process or ping ChatGPT. Its binary PONG is issued only after valid input. Turning it into a standalone machine heartbeat requires a separately specified AXIOM-native interrupt/timer source, a protected region, monotonic journal epochs, a trusted boot sequence, bounded fault escalation, verified output channels and hardware trace evidence. No board netlist or schematic is fabricated by this release.

## 8. Open-source release engineering checklist

Keep license and provenance for inherited AXIOM/G11 signatures, research datasets and third-party benchmark vectors; publish hashes of the original 0.3.3 and 0.3.4 volumes; expose the full ANF64 source, native executables, independent tests and limitation register; retain the machine/HIL boundary diagram as **planned** until measured. Future hardware-specific claims must cite device identity, independent power, calibrated instrument sessions, interventions and uncertainties.

![Source-grounded QWatch-1 event and receipt flow. Dashed physical lane is a future target, not implemented hardware.](../DIAGRAMS/07_QWATCH_034_CHAIN.png)


\newpage

# Part III. Studio R1 integration and measured verification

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
