# Quantum AXIOM: the next engineering volume

**Planning baseline:** G11 engine, g11.1 distribution, 13 November 2026. This is a work plan, not a claim that its proposed features exist. The signed G11 engine is the comparison baseline; implementation starts in a separate G12 working tree. The complete G11.1 source and technical dossier archive has SHA-256 `fdbac816eb306ce8e3b5b16822d963120ee3afc664911a1fcc558246227c560d`.

## What makes a compiler system substantial

A mature compiler connects many independently useful inputs to many targets through a representation whose meaning can be checked. It has typed operations, diagnostics, analyses, legal rewrites, target constraints, object formats, a runtime contract, an extension interface, a stable command interface, meaningful test oracles, and maintenance rules. More code and more named backends do not create this connection. A second frontend is useful when it executes the same corpus through the same IR and can identify unsupported constructs precisely. A backend is real when it produces legal target instructions and those instructions execute against an independently checked contract.

For a quantum toolchain, target constraints also include gate sets, qubit connectivity, measurement, reset, feedback, durations and concurrency. Compilation must preserve measurement and classical control semantics. A target profile cannot imply access to a physical QPU. A backend may emit a validated program without a hardware execution receipt; those achievements must be labeled separately.

Research basis: [LLVM target-independent code generation](https://llvm.org/docs/CodeGenerator.html), [LLVM backend development](https://llvm.org/docs/WritingAnLLVMBackend.html), [MLIR pass infrastructure](https://mlir.llvm.org/docs/PassManagement/), [QIR specification](https://github.com/qir-alliance/qir-spec/blob/main/specification/README.md), [OpenQASM language specification](https://openqasm.com/), [IBM Quantum transpiler stages](https://docs.quantum.ibm.com/guides/transpiler-stages) and [target constraints](https://docs.quantum.ibm.com/guides/transpile). These are comparative engineering references, not a proposal to copy their architecture or market an unsupported hardware backend.

## What the current source actually contains

| Existing path | Verified scope | Consequence for G12 |
|---|---|---|
| `engine/native/selfhost/compiler.anf`, `build_selfhost.py` | Native ANF64 compiler, three self-compilation generations; machine seed output | Preserve and requalify, then integrate through an explicitly versioned boundary |
| `engine/native/machine/quantum_machine.anf`, `reverse_history.anf`, `MACHINE_ABI.md` | 32 virtual stabilizer qubits, checked guest ISA, sixteen tested guest levels, complete retained history | One executable backend and its journal contract |
| `engine/native/dense/source/native_q_compile.S`, `native_q_execute.S`, `DENSE_PACKET_ABI.md` | QVU1, Q30 dense profile, measurement, reset and feedback; native execution bounded at twenty qubits | Second backend with distinct numerical and history semantics |
| `engine/native/clifford/native_clifford_compiler.py` | Offline lowering of direct Clifford source | Connect it through the new IR only when semantic equivalence is demonstrated |
| `engine/evidence/native_machine_acceptance.json` | 51 machine programs, 728 full frame comparisons, 51 inverse round trips, twelve restored seed generations | Reuse as frozen regression corpus and grow independent comparisons |
| `engine/docs/LANGUAGE.md` | Dense syntax and explicit capacity limits | Parse and type this existing syntax first before inventing a new one |

**Current missing connection:** The source inspected does not establish one versioned, typed, target-independent quantum IR shared by the ANF64 machine seed, QVU1 dense path, and external frontends. There is no demonstrated general OpenQASM or QIR importer, target-aware routing/scheduling pipeline, or physical QPU execution. The G12 work must make each connection executable and testable, not label existing unrelated formats as a single IR.

## Ground rules for the work

1. Freeze G11 bytes and evidence. Develop G12 in a separate tree with an explicit version and migration notes. No silent rewrite of signed snapshots or fabricated signature.
2. Every milestone delivers an executable path from a real input to a real output, an independently checkable semantic result, negative tests and docs. No empty adapters, stubs, mocks, assumed hardware, or success based on log text alone.
3. Run the smallest relevant test after each edit, fix its failure, then run the milestone corpus and the prior release regression suite. Save actual commands, exit codes, input/output hashes and environment in a machine-readable receipt.
4. Determinism means identical compilation bytes for identical source, compiler version and explicit target profile. Measurement or RDSEED may remain nondeterministic at runtime; record/replay is explicit and verified rather than silently substituted.
5. Preserve exact versus approximate arithmetic in types and receipts. A fixed-point dense result cannot be advertised as exact stabilizer algebra. An optimizer may rewrite across measurement or feedback only after a proof or independent equivalence oracle covering those semantics.
6. Features are counted as complete only when exercised from a clean extracted G12 distribution. New source, tests, docs and outputs belong to that same distribution. A private key stays outside it.

## Milestone sequence

### 0. Baseline and contract freeze

**Implement:** Create G12 working tree from the full G11.1 source. Inventory each executable path, CLI, packet format, ABI and report. Save the two shipped package hashes and G11 signed inventory identity. Run G11 verification on a disposable copy and collect command receipts. Define a `g12` format namespace without modifying G11 packet magic or signed bytes.

**Gate:** Every frozen G11 test and extracted app operation still passes. The evidence map distinguishes G11 native machine, dense and Clifford paths. A failed baseline becomes a fix task before any new IR work. **Output:** `docs/g12/BASELINE.md`, source map, executable receipt JSON.

### 1. One typed AXIR with two real lowering paths

**Implement:** Versioned binary and readable AXIR, with explicit qubit, classical bit, measurement result, resource ownership, control region, source location and target profile types. Give gates, measurement, reset, feedback, guest call and history boundaries defined effects. Include verifier, canonical serializer/deserializer, inspector and error codes. Lift the existing machine dialect and dense QVU1 source into AXIR; lower an explicitly supported AXIR subset back to each native engine. Unsupported combinations must fail at compilation with a specific reason. Start with a common Clifford plus classical subset; preserve dense-only features as typed operations without pretending the stabilizer backend supports them.

**Gate:** A fixed corpus of actual machine and dense programs round trips through parse → AXIR → verify → serialize → parse → lower → execute. Compare final canonical tableau or Q30 state, measurement records and return codes against the original direct compiler. Invalid ownership, qubit range, use-before-measurement, forbidden guest operation, malformed packet and feedback dependency each fail before code emission. Serialized AXIR bytes and diagnostic locations are reproducible. Run the G11 regression suite. **Output:** native AXIR library/CLI, format/semantics document, semantic diff receipt.

### 2. A verified transformation engine

**Implement:** Deterministic pass driver with explicit preconditions and post-verification. Begin with genuine useful rewrites: cancelling inverse gates when valid, commutation only with proven conditions, Clifford sequence normalization, dead classical calculations that cannot affect observables, and target basis translation. Preserve measurement, entropy, reset, guest and journal effects as barriers until a specific rule proves it can cross them. Emit before/after IR hashes, rule identifiers, costs and legal target result. Define opt levels by actual pass lists, not marketing names.

**Gate:** For each rewrite, run an independent small-state oracle over exhaustive inputs where tractable and seeded larger corpora otherwise. Compare tableau exactly or dense outputs with an explicit fixed-point tolerance, including measurement distributions/replay for dynamic programs. Negative cases demonstrate refused unsafe rewrites. Differential tests rerun the emitted native programs. Reject a pass when an invariant fails and keep the original unoptimized program usable. **Output:** pass implementations, invariants, tests and per-pass change receipts.

### 3. Target profiles, routing and scheduling

**Implement:** Versioned target profile containing exact native gates, site count, connectivity, directionality, supported dynamic operations, durations, alignment and calibration identity when relevant. Build a validator, qubit layout/routing pass and dependency scheduler. First apply a declared logical connectivity constraint to programs that are actually compiled and executed by the AXIOM native engine; the profile describes a digital target policy, not fictional hardware. The existing native machine and dense executor receive truthful local profiles without invented physical timing or fidelity. A hardware profile must come from authenticated device metadata when available. Profile inputs must fail when incomplete for the requested transformation.

**Gate:** For every emitted operation, prove target gate, site, edge and timing legality. Execute routed circuits on an independent ideal oracle and compare semantics with the unrouted input, including directional gates and feedback. Compare schedules against dependency constraints; reruns produce byte-identical output and pass traces. Reject impossible routes or unsupported measurement latency. **Output:** profiles, routing/scheduling tools, legality checker and executed evidence.

### 4. External language and SDK path

**Implement:** Add a documented, conformance-tested OpenQASM 3 subset importer and exporter that covers types, gates, measurement, reset and supported classical conditions. Reject unsupported syntax with a location; never silently erase timing, pulse instructions or control flow. Build a Rust library and CLI around the same AXIR C ABI, with ownership-safe handles and versioned API; expose a Python package as a real binding to that library. A Python circuit builder and Rust builder are explicit APIs, not claims to lift arbitrary Python/Rust programs automatically. Both must call the same verifier, passes and native lowerers. Preserve ANF64 self-hosting and test it through the G12 packaging path.

**Gate:** Golden source round trips for supported syntax, parser rejection corpus, Rust and Python SDK programs compiling to byte-identical AXIR, and execution equivalence across both native profiles where legal. Exercise a user project installed from a clean package. Failure to build either binding blocks claiming that language supported. **Output:** usable `axiom` CLI, Rust crate, Python wheel/source distribution, conformance matrix and examples that actually run.

### 5. Interchange and wider execution without false universality

**Implement:** Evaluate QIR input/output against the current published profile; implement one coherent supported profile end to end if its runtime operations can be mapped with preserved semantics. For wider digital execution, first measure resource growth and choose a concrete representation, such as a bounded tensor contraction path with an explicit truncation/error policy or an exact limited circuit decomposition. Build it as a third genuinely executing backend only when a meaningful supported corpus and independent oracle exist. Do not route a 32 qubit non-Clifford statevector into the twenty qubit dense engine or advertise 256 executable qubits because the packet can encode their indices.

**Gate:** Interchange validator plus compiled and executed cross-language programs for every claimed operation. Wide backend reports memory, error policy and numerical validation; refusal when the bound is exceeded. Cross-check small overlap circuits against dense and stabilizer engines. **Output:** interoperability profile and, if qualified, a third executor with scope table. A failed feasibility study yields a documented result and a corrected milestone design, not a claimed backend.

### 6. Actual device connection only on actual access

**Implement:** When a physical provider or local device with credentials is available, consume its current capability/calibration metadata, translate AXIR into its accepted ISA, submit a real job, retain immutable job ID and raw result, and compare a calibrated reference circuit with an ideal baseline. Separate a validated offline emitter from a device execution claim. Keep credentials outside artifacts and never require a cloud account to use the native engine.

**Gate:** One independently retrievable hardware receipt, target metadata hash, source hash, compiled instruction hash, raw counts and failure modes. If access is absent, the milestone remains unclaimed while the earlier offline toolchain can still release. No simulator result is relabeled as qubit hardware.

### 7. Product and release qualification

**Implement:** Consistent CLI help/errors, versioned ABI and migration guide, debugger and IR inspection of real execution traces, source maps, reproducible build, license and dependency notices, cross-platform matrix, artifact signatures using an owner-controlled external key, software bill of materials, release notes and issue templates. GUI or Studio work begins only after the CLI and semantic APIs are stable; it must visualize actual IR and trace files. Define performance benchmarks against fixed workloads and environment, without mixing exact/approximate or simulated/hardware results.

**Gate:** Fresh extraction builds and executes every claimed platform/backend, per-file hashes and signature checks, API compatibility tests, docs command replay, security and malformed input tests, and a release matrix marking each claim PASS, FAIL or NOT TESTED. Observe a successful remote workflow and verify assets from the same commit before tagging as published. **Output:** one coherent G12 source tree, app-only and complete archives, evidence, user guide and maintainer guide.

## Immediate next turn: first vertical slice

1. Extract the frozen G11.1 complete volume into a separate G12 working tree; run the existing suite and record hashes. Do not modify the original signed engine.
2. Implement a small, complete AXIR v1 for `H`, `S`, `SDG`, `CX`, `MEASURE`, `RESET`, classical condition and guest effect markers, with a verifier and serialization. If either native backend cannot legally express an operation, the backend refuses with a stable diagnostic. An IR operation need not be supported by every target.
3. Connect one real source program from each current profile through AXIR to its existing executable backend. Run and compare native results. Extend by one operation at a time, test and fix immediately, then broaden to the corpus.
4. Persist the implementation, tests and receipt in G12 only when clean extracted rebuilds reproduce the results. Update this plan from measured gaps and continue to milestone 2.

This order creates a usable shared compiler spine before language count or backend count grows. Milestones 1 and 2 are the first product value; broader input support, new target paths and a developer Studio become meaningful after their semantics are shared and verified.
