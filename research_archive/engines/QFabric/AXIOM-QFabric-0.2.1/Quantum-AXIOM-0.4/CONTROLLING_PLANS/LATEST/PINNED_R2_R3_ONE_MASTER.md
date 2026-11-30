# Quantum AXIOM — Pinned Consolidated R2 + R3 Master Specification

Date: 2026-11-13. Source authority: exact original R2 six-file archive + R3 fourteen-file archive + G11.1 source distribution.

## Controlling reconciliation (not a new scope change)

- **Native implementation path:** self-hosted AXIOM language on existing ANF64 native bootstrap; higher-level AXIOM source language is **not** assembly-only. ANF64 is a low-level accepted language and x86-64 assembly an optional proven-kernel optimization; neither is the entire language product.
- **Other languages are core product requirements, not optional marketing:** Fortran first, then Ada, Pascal, Forth, supported Rust/Zig/Nim and interoperability according to P07/P08. Each is qualified separately as full source lowering vs native FFI vs optional external toolchain.
- **Architecture:** typed expression/effect and ownership language, verified AXQIR-S/P/R, theorem-eligibility analysis, exact stabilizer and bounded non-Clifford/tensor/observable executors, native object emission and studio.
- **C11 is not canonical:** stopped prototype not carried into the pinned implementation. No Python required to execute native user programs; Python permitted for deterministic test oracles and transparent bootstrap.
- **No implicit theorem widening:** only Clifford/Pauli circuits enter the exact stabilizer lane. Unknown, T and general non-Clifford inputs are refused by that lane unless a separately validated executor exists.
- **Execution vs evidence:** each milestone remains PENDING until tested on actual source; one native kernel slice does not complete P01, P02, Q02 or Q03 automatically.
- **Original evidence and files:** read-only; no modifications. New outputs stored under this implementation workspace. All P00–P19 and Q00–Q17 requirements remain binding.
- **Priority:** source pin/verification; semantic+ABI subtyping; compiler seam; real wide exact stabilizer engine; then theorem enhancements, self-hosted high-level compiler and languages.

Below are the **FULL original documents verbatim**, including their appendices; conflicts are resolved by the above R3-controlling choices, while R2 requirements are never erased.

---

## PART A — R2 full original

# Quantum AXIOM: expanded language, compiler and product roadmap

Revision 2 • 13 November 2026 • Alexandru Moraru

This plan extends the complete G12 engineering plan from the previous turn. That plan is reproduced verbatim in Appendix A, with its identity recorded in PROVENANCE.json. The expanded milestones below govern sequencing; the appendix preserves every earlier requirement. This is an implementation specification and research agenda. Planned features have not yet been implemented or validated.

## 1. Intended product

Deliver an independent quantum programming language, a native compiler toolchain, interoperable scientific computing interfaces, an inspectable runtime, and a coherent developer application. Preserve the existing ANF64 self-hosting, native machine, full recorded history and separate dense execution path as regression anchors. Develop a richer language above those foundations without silently changing their semantics. No KVM, HX89 source incorporation, BF13 archive incorporation or DEXr implementation copying is part of this work.

The ambition is measurable technical leadership: better compilation throughput, lower circuit cost at equivalent semantics, reliable native language integration, reproducible results and useful development tools. Each improvement needs an experiment against a frozen baseline. A broad feature list does not establish superiority. The research program may introduce new representations or algorithms; it must implement them and establish their behavior independently before adopting claims.

The user's latest correction is controlling: design quantum expressions suited to AXIOM. Do not turn the request into an S-expression language or assume that “S” requests an R compatibility project. Familiar expression composition is useful; a particular surface syntax is not yet selected. Fortran is an early native scientific-language priority. It is not the sole additional language.

## 2. DEXr findings from recovered source

The following actual archives were recovered and inspected: `dexr-1024-floating-git-games-ready(1).zip`, `dexr-1024-surreal-git-games-ready.zip`, and `Dexr_Unified_3.2.0_FINAL_2026-08-26(1).zip`. This was source inspection, not a new execution qualification of DEXr. Archive hashes and selected source hashes are in PROVENANCE.json.

| Source observation | Evidence inside the unified archive | Independent AXIOM application |
|---|---|---|
| Identity is 1024 bits, sixteen uint64 lanes | `include/dexr_match1024.h`, `src/dexr_match1024.c` | Canonical identity for compiler work units; select the key format by semantics and measurements, not bit width prestige |
| Reuse checks all lanes for zero Hamming distance | `src/dexr_dpu.c`, `dpu_submit` | Reuse verified compilation results when all semantic inputs match |
| Workers invoke a typed C function pointer with userdata | `include/dexr_dpu.h`, `src/dexr_dpu.c` | A stable execution ABI lets separately compiled languages participate |
| Numeric lanes retain distinct representations | `docs/UNIFIED_ARCHITECTURE.md`, `include/dexr_vertical.h` | Exact stabilizer, fixed-point dense, approximate and device domains have explicit types and conversion rules |
| Scheduling and visible output have distinct contracts | `docs/FRAMEWORK_ARCHITECTURE.md` | Compilation, execution, observation and evidence are separate verifiable transitions |

The callback ABI explains broad language compatibility: a language that can emit or call a conforming native interface can participate after compilation and adaptation. It does not mean the recovered scheduler contains parsers and semantic analyzers for every language. Likewise, 1024 identity bits are neither 1024 arithmetic precision bits nor 1024 qubits.

A critical adaptation requirement follows from the code: `dpu_submit` decides reuse from caller-supplied signatures, while the kernel and userdata are assigned separately. AXIOM must include kernel semantics, captured inputs, compiler version, numeric mode, target, calibration snapshot, pass configuration and relevant dependencies in cache identity. Changing a callback or hidden input must invalidate reuse. Exact comparison of an incomplete key would still be wrong. No DEXr code is to be copied into AXIOM.

Compilation cache entries may be reused. Quantum measurements, fresh entropy reads, device executions and external side effects may not be skipped because an input circuit matches a cache key. An explicit replay request uses retained observations and is labeled replay.

## 3. Research synthesis

Primary references and links are listed in RESEARCH_REFERENCES.md. These are engineering comparisons, not dependencies automatically selected for AXIOM.

| Research area | Lesson applied to this plan | Work package |
|---|---|---|
| Native and scientific compilers: LLVM, Flang, LFortran | Preserve language semantics before low-level lowering; array shape and descriptors need real handling | P02, P06, P07 |
| Quantum compiler products: IBM Qiskit, Quantinuum TKET/Guppy, NVIDIA CUDA-Q, Xanadu Catalyst | Explicit target legality, effects, hybrid control, resource ownership and real backend contracts | P03, P05, P10, P11 |
| Compiler correctness: CompCert and Alive2 | Define observable behavior; validate transformations; distinguish testing from proof | P04, P15 |
| Quantum language research: Silq and uncomputation studies | Temporary quantum values require ownership and safe cleanup conditions | P03, P12 |
| Fault-tolerant compilation and dynamic circuit research | Logical circuits, physical resources and device timing require different representations | P13, P14 |
| Native language interoperability: Fortran and Ada specifications | Calling convention, layout, descriptors, lifetime and runtime requirements determine compatibility | P06, P07, P08 |

## 4. Language design with real depth

### 4.1 Semantic layers

AXIOM Language is a proposed working designation, not a rename of existing ANF64 syntax. Define a lexical grammar, precedence, binding rules, modules, imports, public interfaces, types, generics over sizes, functions, structured control, errors, memory ownership, compile-time evaluation, separate compilation and an ABI. Preserve ANF64 as an explicit lower-level language. A language specification must distinguish normative rules from examples and implementation limits.

Use four semantic levels: source AST with source spans; typed high-level AXIR with structured expressions and effects; lowered control/dataflow AXIR with concrete resources; target instructions or native objects. A verifier runs at each boundary. Serialized formats are versioned. A valid parser output alone is not a valid typed program.

### 4.2 Quantum expressions

Define expressions for state preparation, applying a unitary, sequential composition, composition on disjoint registers, controlled application, adjoints, basis selection, measurement and classical feedback. Establish their types and evaluation order before choosing punctuation. Quantum registers have unique ownership or checked borrows. Composing operations on overlapping registers must obey dependencies. Passing a register twice to a two-register operation is rejected or checked when static disjointness cannot be established.

A quantum expression returns a register ownership state, operation value or classical measurement result according to its type. It does not expose arbitrary physical amplitudes as ordinary copyable values. Simulator introspection is a separate capability. Controlled quantum operations and classical `if` based on measurement are different operations in the typed IR.

Adjoint generation applies only to suitable reversible expressions. Measurement, reset, entropy acquisition and external I/O cannot receive an automatic unitary inverse. Recorded machine history may restore retained software preimages under its own journal contract; this is not an adjoint of measurement. Distinguish a coherent superposition construction from a probability distribution and from a list of sampled results.

Add an effect system for quantum mutation, measurement, reset, entropy, allocation, I/O, device submission, failure and retained history. It constrains reordering, automatic differentiation, parallel execution, replay and caching. Higher-order quantum functions must preserve their effect signatures; closures capture classical parameters by declared value and quantum resources with checked ownership.

### 4.3 Numerical and classical models

Provide fixed-width checked integers, booleans, bit arrays, explicit fixed-point types, complex pairs, symbolic angles and dimensioned quantities. Rational multiples of pi can remain symbolic until synthesis. General rotations require a declared approximation algorithm and error budget. Keep Q30 compatibility as one named numerical profile. Float support in foreign scientific libraries is explicit at the boundary; do not silently reinterpret their values as fixed-point.

Specify overflow, rounding, saturation, NaN handling where IEEE arithmetic exists, aliasing, array bounds, error propagation and evaluation order. Arrays carry shape, stride and layout. Add records, tagged unions, immutable values, bounded mutable storage and explicit unsafe native interfaces. Add polymorphism only with a defined specialization or runtime representation strategy. Stage metaprogramming with bounded compile-time evaluation and deterministic inputs. Dynamic loading, foreign runtimes and host I/O must be declared rather than hidden inside an apparently pure expression.

### 4.4 Professional language tools

A language release includes a parser, formatter, language server, diagnostics with spans and fixes, module resolver, package lockfile, API documentation generator, debugger source map, executable examples and a conformance suite. A REPL and notebook interface use the same parser and semantic core as AOT compilation. Native executable output must not depend on a hidden interpreter unless that runtime is an explicit part of the target contract.

## 5. Compatibility and native compilation contract

Three capabilities must be tracked independently for each language:

* Native interoperation: real code compiled by that language's compiler calls or is called by AXIOM through a documented ABI.
* Source/IR lowering: a documented language subset is parsed and semantically lowered into AXIR; its native output executes correctly.
* Quantum integration: quantum operations and classical feedback from that language retain AXIOM effects and ownership semantics.

A wrapper proves the first capability only. A successful object-file build is not evidence that the artifact executed. Support tables have separate PARSE, TYPE, LOWER, LINK and RUN states, with actual tests for each supported platform. A common ABI makes new language integration extensible; every runtime still needs its own qualified adapter. Unknown binary files are not presumed recoverable into high-level quantum expressions.

| Language family | Initial concrete delivery | Deeper delivery and decisive test |
|---|---|---|
| AXIOM and ANF64 | Own high-level grammar and existing native compiler path | Compile a multi-module application and later its own compiler components |
| Fortran | `ISO_C_BINDING`, `BIND(C)`, descriptors, array layout and native link integration | Direct subset lowering or a pinned semantic-IR importer; execute arrays, complex arithmetic, loops, procedures, modules and quantum feedback against independent results |
| Ada | Native ABI package with constraints and exception boundary | Ada subset/semantic-IR path with runtime checks preserved; real callbacks and constrained arrays |
| Pascal/Modula family | Native records, arrays, calling convention and string contract | Declared procedural subset lowered to AXIR, tested using a native reference compiler |
| Forth and assembly | Explicit stack/ABI and native instruction interfaces | Stack-effect verification for selected Forth words; target-specific assembly preserves register/clobber contracts |
| C/C++, Rust, Zig, Nim | Native ABI plus real ownership/layout tests | Supported semantic-IR pathways, with each language's effects and undefined behavior policy preserved |
| Julia | Real native library calls and typed kernel capture | Declared specialized numerical subset with explicit runtime dependency and method/world-version policy |
| Python, Ruby, JavaScript | Genuine extension/native module bindings | Compiled typed kernel subsets with explicit rejection of unsupported dynamic behavior; no interpreter fallback masquerading as native compilation |
| Java/.NET and other managed languages | Qualified native interface and lifetime management | Typed kernel lowering where semantic access is available; GC, exceptions and callbacks remain accounted for |
| OpenQASM and QIR | Conformance-tested import/export profiles | Execute the supported semantics through AXIOM; reject unsupported timing, pulse or runtime operations |

This is a growing compatibility program, not a claim that all these frontends already exist. Fortran, Ada and a compact procedural language enter the implementation order early. Language compatibility is open to extension without special-casing only mainstream languages.

## 6. Expanded executable milestones

The P identifiers below add detail and order to the original M0–M7 plan preserved in Appendix A. A failed acceptance gate creates an implementation defect to repair. It cannot be closed by writing a limitation paragraph, removing the failing test or weakening expected behavior. If a research hypothesis is disproved, retain that result and redesign the experiment; do not report the hypothesis as implemented.

### P00. Frozen baseline and recovered source map

Dependencies: none. Maps to original M0.

Copy G11.1 into a separate development tree. Reproduce the signed inventory, existing suites, three native compiler generations and full seed-chain checks. Record exact commands and environment. Inventory DEXr inspiration by source hash without vendoring it. Gate: clean extracted baseline passes and every claimed executable maps to source; failures fixed before new features. Deliver versioned baseline receipt and compatibility contract.

### P01. AXIR and existing engines connected

Dependencies: P00. Maps to M1.

Implement typed serialization, verifier, source spans, effects and adapters for actual G11 source formats. Lower common Clifford programs into both existing profiles, then cover their distinct operations. Gate: compare executed results with direct G11 compilation, exact tableau comparisons, declared dense numerical checks, malformed-input tests and byte-stable serialization. Deliver a native compiler CLI and format specification.

### P02. AXIOM language foundation

Dependencies: P01.

Implement grammar, names, modules, typed expressions, functions, arrays, records, structured control, error values, compile-time constants and deterministic imports. Lower the first multi-module quantum/classical application through AXIR into an actual executable. Gate: parser/formatter round trips, type rejection corpus, shadowing/scoping tests, stable diagnostics, native output and independent result checks. The deliverable is a working language slice, followed by incrementally implemented language constructs.

### P03. Quantum expressions, ownership and effects

Dependencies: P02.

Implement the semantics in section 4.2, including composition, controlled unitary, adjoint, safe borrowing, explicit measurement/reset, dynamic classical feedback and parameterized gates. Gate: entangled and product inputs, alias rejection, return-path ownership, invalid adjoints and read-after-measurement policy; compare dynamic branches using exact replay and independent branch-distribution checks. Do not require optimized and unoptimized sampling to consume identical random draws unless the operation mapping preserves that contract.

### P04. Verified pass engine

Dependencies: P01, P03. Maps to M2.

Implement cancellation, basis translation, local Clifford synthesis, common subexpressions for pure classical values, constant propagation, and dependency-aware scheduling of passes. Add independent semantic validators, transformation minimization for failing cases and named invariants. Gate: exhaustive small cases plus independent differential corpora; verify pre/post conditions and observable outputs. Preserve effects. Proof claims apply only to the formally specified subset actually proved.

### P05. Target legality, placement and schedule

Dependencies: P04. Maps to M3.

Implement explicit gate sets, connectivity, directionality, dynamic capabilities, feedback dependencies and timing constraints from real target metadata. Digital target constraints execute on the real native engine and are labeled digital. Gate: every emitted instruction is legal; routing preserves semantics; schedules satisfy dependencies and timing inputs; deterministic tie breaking. Absent physical timing is not replaced by fictional calibration.

### P06. Native ABI and portable host code generation

Dependencies: P01, P02.

Specify ownership, allocation, lifetimes, errors, calling conventions, array descriptors, threads and callback effects. Produce object files, libraries and executables with explicit relocations and symbols. Qualify Linux x86-64 first, then macOS ARM64 and Windows x86-64 with actual execution receipts. CPU feature dispatch needs checked baseline paths. Gate: cross-language calls in both directions, malformed handles, layout tests, linker tests, clean installation and real execution on each platform. Cross-compilation alone earns build status, not native-run status.

### P07. Fortran native integration and lowering

Dependencies: P02, P06.

Build a genuine Fortran module that calls native AXIOM, and an AXIOM caller of compiled Fortran procedures. Handle noncontiguous arrays, rank, bounds, column-major layout, complex values and descriptor lifetimes. Then implement a direct source subset or pinned semantic-IR lowering route with preserved Fortran semantics. Gate: numerical kernels and feedback execute without a Python launcher; comparison against an independent Fortran compiler; negative alias/lifetime cases; each accepted language feature has a RUN test. Preserve host Fortran I/O/runtime explicitly when used.

### P08. Broader language compatibility

Dependencies: P06, P07.

Implement Ada and Pascal-family native integrations, then compact Forth stack-effect lowering. Extend Rust, C/C++, Zig/Nim and managed/dynamic language bindings according to the matrix. Each adapter must compile and execute actual source examples. Gate: callbacks, exceptions, array layout, lifetimes and quantum-result propagation are tested separately per language. No language counts as source-lowered from an FFI-only demonstration. Deliver an executable compatibility dashboard generated from receipts.

### P09. Deterministic reusable compilation

Dependencies: P04, P06.

Design canonical work identities and an incremental dependency graph inspired by the DEXr contracts. Include all semantic inputs and validate cached outputs. Parallelize only independent compiler work with stable ordering of results. Gate: cold/warm builds agree byte-for-byte; target, input capture, compiler, calibration and pass changes invalidate affected nodes; corrupted cache entries are refused; thread counts do not change outputs. Measure cache cost and hit benefits against full rebuilds. Do not cache fresh measurement outcomes as new execution.

### P10. Native hybrid runtime

Dependencies: P03, P06.

Implement classical feedback loops, batched executions, cancellation, resource accounting, device/CPU job state transitions and deterministic replay. Preserve trace IDs and failure recovery. Quantum job completion is supported by backend evidence, not an optimistic queue status. Gate: real mid-program measurement and feedback, worker interruption, error propagation, bounded allocation and recovery from partial output; recorded replay matches its stated semantics. No KVM or OS guest substitution.

### P11. Interchange and scientific numerical workloads

Dependencies: P04, P07, P10. Maps to M4/M5.

Implement OpenQASM and QIR profiles plus real Rust/Python APIs. Add parameter binding, Hamiltonian/observable representation, expectation estimation and gradient methods with validity conditions. Classical reverse-mode AD and quantum parameter-shift rules remain distinct; fixed-point derivatives need an explicit mathematical policy rather than differentiation through arbitrary rounding. Gate: analytical small problems, independent finite-difference checks where valid, convergence/error studies and actual compiled scientific workloads. Preserve result uncertainty and units.

### P12. Safe uncomputation and resource synthesis

Dependencies: P03, P04.

Implement reversible classical arithmetic/oracle synthesis, ancilla lifetime analysis, cleanup conditions and resource-aware decomposition. Separate safe cleanup from reset and retained-history restoration. Gate: exhaustive truth tables for small arithmetic, full complex-state checks for coherent inputs, ancilla return-state checks, and resource comparisons against unoptimized code. A classical function is not automatically converted to an advantageous quantum algorithm.

### P13. Logical quantum and fault-tolerant compilation

Dependencies: P05, P12.

Add logical operation types, code parameters, syndrome/decoder interfaces, Clifford+T synthesis and resource estimation with declared physical-error assumptions. Begin with an executable small error-correction workflow and independent injected-error oracle. Expand to a logical schedule and resource model. Gate: decoder correctness on the bounded campaign, logical operation semantics, accounting identities and sensitivity analysis. Predicted resources and simulated correction are labeled as such; hardware correction requires hardware evidence.

### P14. Wider executors and heterogeneous targets

Dependencies: P05, P10, P11.

Implement parameterized stabilizer storage beyond the fixed G11 width as a new ABI version. Evaluate and implement a selected exact sparse method or tensor-network executor with explicit precision/truncation policy. Add CPU vectorization and GPU execution only for kernels supported by measured gains. Gate: overlap checks against independent dense/stabilizer oracles; memory-growth curves; numerical error bounds; actual GPU results on available hardware. A larger declared register size alone is not a wider executor.

### P15. Formal semantics and adversarial qualification

Dependencies: P02, P04, P10.

Write executable reference semantics for the core language, formalize a small critical subset and prove selected transformations. Add parser/packet fuzzing, compiler differential testing, sanitizer runs in a compatible host, race checks and crash minimization. Gate: proof artifacts build, fuzz crashes fixed and retained as regressions, independent oracles do not share the tested lowering code, sanitizer blockers are resolved for the supported host. Report exact tested/proved scope.

### P16. Language self-hosting progression

Dependencies: P02, P04, P06, P15.

Preserve the existing ANF64 self-hosting result. Implement the new language's lexer, parser, type checker and selected lowerer in AXIOM, then compile successive native generations. Gate: changed compiler source produces the expected changed behavior, independent unseen programs execute, three complete generations converge where specified, and a bootstrap dependency graph identifies every trusted constructor. A Rust host driver does not establish that the new high-level compiler self-hosts.

### P17. Developer application

Dependencies: P02, P06, P10.

Build formatter, language server, debugger, source-level stepping, IR/pass viewer, circuit/ownership view and native project management. Extend into a native desktop Studio backed by real compiler APIs and trace data. Gate: editing a real multi-module project, diagnosing and fixing an error, compiling, running, inspecting a measurement branch and reopening the project all succeed in recorded interaction. No invented state visualizations or disconnected demo UI. Accessibility, undo, cancellation and crash recovery are product acceptance cases.

### P18. Device execution and physical research

Dependencies: P05, P10, P15. Maps to M6.

Implement a provider or local device transport using actual credentials/capabilities when available, with a real submit/retrieve path. For any new local physical quantum architecture, specify the physical encoding, preparation, gates, readout, coherence protocol and control path before claiming qubit execution. Gate: retrievable job/result evidence or measured local apparatus results with instrument provenance. CPU-native quantum-state code is a legitimate software backend; a physical coherence claim needs measured physical evidence. Work on offline compilation continues independently.

### P19. Performance, publication and release

Dependencies: qualified features from P00–P18. Maps to M7.

Define a release tier and its mandatory feature set before freezing it. The first compiler release requires P00–P07, a qualified P08 subset, P09–P10, and applicable P15/P17 gates. Research features only enter that release after their own gates pass. Publish complete supported/unsupported matrices, hashes, signatures, dependency lockfiles, license notices, SBOM, migration notes, CLI/API manuals and build recipes. Packaging is app-only plus complete source/evidence, with one canonical root and split volumes below 300 MB only when needed.

Gate: fresh extraction builds and executes the advertised matrix; installed documentation commands run; updates and rollback work; actual CI and release assets correspond to the same commit. No remote push is implied by this planning task. A top-grade claim needs both technical quality and independent reproduction.

## 7. Research experiments for advantages

| Proposed contribution | Baseline and experiment | Acceptance evidence |
|---|---|---|
| Semantic reuse of hybrid compilation | Compare full rebuild, source hash cache and complete dependency/effect cache on parameter/target changes | Identical output semantics, invalidation correctness, wall time and peak memory on held-out programs |
| Reversible region and journal optimization | Compare full snapshots with validated checkpoint/delta strategies on the same native histories | Exact restoration, corruption rejection, storage/time tradeoff; entropy preimages retained |
| Expression-driven synthesis | Compare high-level expression preservation with early gate flattening | Independent equivalence, gate/depth/ancilla cost, compilation time and failure corpus |
| Numeric-domain-aware execution | Compare explicit profile choice against qualified automatic choice | Same observable specification with stated error budget, recorded chosen executor, no silent approximation |
| Native scientific-language integration | Compare separate-process orchestration against direct native Fortran/Ada kernels | Correct arrays/results, end-to-end time, allocation/copy count, dependency footprint |
| Deterministic routing and scheduling | Compare fixed baseline passes on identical target constraints | Legal output, circuit cost, compilation effort, repetitions and tail latency |

Define datasets and tolerances before optimization. Include unseen programs, dynamic circuits, adversarial cases, different arithmetic profiles and cases where AXIOM loses. Report cold/warm timings separately, hardware/software versions, repeats and confidence intervals. Avoid comparing a noiseless digital result with a physical result as if they measured the same thing. Publish independent reconstruction instructions and a novelty comparison with cited prior work. Superiority may be established on a stated metric and corpus; it cannot be assumed globally.

## 8. Fast implementation protocol

Execute a small vertical feature to completion: real input → parse/type → lower → native execution → independent semantic check → package replay. Fix defects at the current gate before accumulating dependent features. Never satisfy a gate by removing expected behavior. Use reduced counterexamples, focused tests and the existing full regression gates at milestone boundaries. Reuse valid receipts when inputs and environment contracts are unchanged.

Track each work package as PLANNED, ACTIVE, BLOCKED, FAILED or VERIFIED, with its dependencies, source commit, exact commands, receipts and unresolved defects. An unavailable device blocks a device claim, not the compiler work. Do not claim an existing test result for a modified source tree. Preserve one resumable checkpoint after every verified work package, including the exact next action.

First implementation session: reproduce P00, implement the first complete P01 path, then a P02 program that composes a quantum operation with typed classical control. Add Fortran ABI design during P06 and execute P07 immediately after its prerequisites. The expanded scope must not postpone the initial working compiler behind a large speculative rewrite.

## 9. Completion coverage of the original plan

| Original milestone | Expanded work |
|---|---|
| M0 baseline | P00 |
| M1 typed IR and real lowering | P01–P03 |
| M2 verified transformations | P04, P12, P15 |
| M3 profiles, routing and scheduling | P05 |
| M4 external language/SDK | P06–P08, P11 |
| M5 interchange/wider execution | P11, P14 |
| M6 actual device connection | P18 |
| M7 product/release | P17, P19 |
| Existing self-hosting and journal requirements | P00, P10, P16 and the journal research experiment |

Appendix A follows verbatim. New source language support, deeper quantum expressions, scientific compilation, self-hosting and product features extend it. No original acceptance obligation is removed.

---

## Appendix A. Previous engineering plan, preserved verbatim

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


---

## PART B — R3 full original

# Quantum AXIOM — R3 Master Engineering Roadmap

**13 November 2026 | R3 controlling architecture | Authorial project direction: Alexandru Moraru**

## 0. Directive, scope and completion rules

Build a standalone, self-hosted, native AXIOM quantum programming language/compiler/machine in which the primary execution strategy is **mathematical quantum structure**, not a mandatory C11 host, not a mandatory exponentially sized vector, not a remote execution service and not merely renaming a digital VM. Retain every valid G11.1 source, native machine behavior, journal and independent acceptance test. Design for locally runnable, high-performance quantum circuits and broad scientific-language interoperability without changing observable semantics.

**No implementation is claimed by this document.** R3 authorizes planning only, since the previous user instruction stopped implementation. This roadmap is not a request to run tests or modify source yet. Original P00–P19 and M0–M7 specifications remain preserved verbatim under `preserved/`; this document supplies the *new authoritative sequence* and proof obligations. Failure at an acceptance gate means fix the defect, not downgrade the expected functionality. Fundamental research limits produce an explicit rejected hypothesis and a revised algorithm, never false pass data.

### Hard architecture rules

1. C11 is not the compiler implementation target, qubit type, execution format, bytecode or final bootstrap dependency. Do not propagate the experimental C11 frontend into the native release.
2. G11.1 `compiler.anf` and its genuine native ELF self-hosting are the starting constructor; implement additions in AXIOM/ANF64 and native x86-64 assembly where justified. Any temporary external build tool must have an exact removal/boundary receipt.
3. The **semantics of a qubit** and the **storage representation of a quantum state** are distinct. The compiler chooses a qualified internal representation that minimizes the cost of the requested computation.
4. Theorems are compiler eligibility rules, not marketing shortcuts. No operation silently changes precision, entanglement, measurement probability, feedback, failure or retained history.
5. A real algorithm, rather than a mock, template, fixture-specific dispatch, fixed canned answer or benchmark-only path, must execute every declared feature.
6. CPU-first local operation. Hardware adapters and external standards are optional modules; AXIOM execution must not require cloud credentials or a GPU.
7. Keep separate operator sets for: exact stabilizer, symbolic near-Clifford, low-entanglement tensor, sparse/path, approximate observable, dense reference and external device. The executor/precision contract is always visible.
8. Large register counts are earned by implementing scalable data structures and workloads, not by increasing a header width. Performance claims specify their circuit class, hardware, precision, memory and scope.
9. Compilers may cache *semantically complete compilation artifacts*; never relabel previously sampled outcomes or entropy as fresh execution.
10. Publish an independently reproducible record of success, failure, unsupported input and the last verified checkpoint. Originals are never overwritten silently.

## 1. Source-grounded initial machine

The provided G11.1 ZIP contains native `engine/native/selfhost/compiler.anf` (an ANF64 self-compiling compiler), `engine/native/machine/quantum_machine.anf` plus `quantum_core.anf` (a bounded 32-qubit stabilizer machine), `reverse_history.anf` (canonical-state inverse-history verification), x86-64 native emitters, and `engine/native/dense/source/native_q_execute.S` (assembly-native Q30 dense executor). Current ABI widths/limits belong to **G11**, not the proposed next machine: 32 stabilizer sites, a bounded 16-frame guest stack and 1024 records/fuel; QVU1 dense path up to 20 qubits, its separate fixed-point rules and packet. Preserve them as regression modes rather than treating them as architectural maximums.

R2's proposed typed AXIR, language interoperability, Fortran/Ada, certified passes, developer studio and P00–P19 are retained. R3 changes the *core* from `native C11 front-end + simple executor` to `AXIOM self-hosted compiler + theorem-selected quantum execution fabric`. An older C11 prototype cannot be described as completed R3 work.

## 2. The mathematical accelerators (with precise eligibility)

| Foundation | Eligibility | Intended native AXIOM consequence | Limit/test |
|---|---|---|---|
| **Gottesman–Knill / tableau** | Stabilizer preparation, Clifford gates, Pauli measurements and justified controls | Bit-packed symplectic Pauli tableau; wide, exact, local low-memory execution | Polynomial representation/update cost; ensure controls/measurements remain inside theorem scope |
| **Graph-state / inverse tableau** | Specific stabilizer circuits and repeated measurements | Improve transformations and measurement throughput, profile against basic tableau | Exact comparison for random Clifford circuits and measurement sequences |
| **Clifford+T stabilizer decompositions** | Circuit has a tractable non-Clifford resource count/rank | Symbolically represent a sum of stabilizer states; no whole-vector allocation | Cost grows with non-Clifford complexity; exact/approx are separate modes |
| **Tensor networks / MPS / treewidth** | Limited cut entanglement, bond growth, or contraction width | Store compressed tensors and choose contraction order | Real cost/error monitored; circuit connectivity alone is not a guarantee |
| **Pauli / Heisenberg propagation** | Observables rather than full state, often shallow/local/noisy circuits | Propagate few required operators; avoid computing unused amplitudes | Truncation certified/empirically bounded with explicit conditions |
| **Matchgate/free-fermion recognition** | Proven restricted gate, topology and state/measurement family | Determinant/Pfaffian or covariance-matrix engine | Must not misclassify general circuits as free fermions |
| **ZX/rewrite + phase polynomial** | Formally applicable unitary fragments | Reduce T count, Clifford blocks and depth prior to execution | Independent equivalence checks including non-Clifford phase |
| **Sparse decision diagram / path sum** | Sparsity, repeated substructure or short effective paths | Adaptive compressed evaluation without allocating 2^n amplitude cells | Worst-case exponential; refuse memory exhaustion rather than obscure result |
| **Dense QVU1** | Within existing G11 numeric/width contract | Preserved reference for bounded differential tests and compatibility | Q30 rounding and ≤20 qubit envelope are explicit |

A strong proof already exists for local execution without a supercomputer: Aaronson–Gottesman showed efficient stabilizer simulation; Bravyi et al. reported 40–50-qubit and >60 non-Clifford-gate experiments without high-performance computers, under workload-specific algorithms. This is a research starting point—not a guarantee of a speedup for every arbitrary circuit. Sources and exact wording are in `02_THEOREMS_AND_RESEARCH.md`.

## 3. One machine, several mathematical representations

### 3.1 AXQ type system (logical values)

Types include `qubit`, `qreg<N>`, `borrow<qreg<N>>`, `qop<S,E>`, `measure<bit>`, `cbit`, `bitvec<N>`, symbolic angle, exact rational, fixed-point with scaling mode, classical integer, SIMD lane group, and a versioned `qstate` handle. Source-level `qreg` is *linear*: state is not copied through aliasing. Classical mutable variables, measurement, reset, entropy, allocation, I/O, replay and native foreign calls are explicit effects. Register ownership across guests preserves G11 exclusive-bank semantics.

### 3.2 Semantic IR and machine IR

- **AXAST:** lexical source spans, imports/modules, typed classical/numerical/quantum expressions.
- **AXQIR-S:** canonical quantum semantics: register ownership, effect sequence, unitary/adjoint, control types, measurement branches, reset, observable requests, and history transactions.
- **AXQIR-P:** proven *capabilities* and resource descriptors per region: Clifford certificate, T count/rank estimate, entanglement cut bounds, Pauli support, graphical width estimate, amplitude precision requirement, failure and measurement dependency DAG.
- **AXQIR-R:** explicit representation operations: `TAB_INIT/APPLY/MES`, `STAB_SUM_*`, `TN_CONTRACT`, `PAULI_PROP`, `SPARSE_*`, `DENSE_*`, conversion/repartition with precision and cost annotations, and checked state-handle lineage.
- **AXQ-ISA:** independent, versioned native instruction/packet grammar describing semantics and contracts; separate from x86 host opcodes, separate from G11 guest bytecode, and capable of lowerings to freestanding native machine code.
- **NATIVE:** self-hosted AXIOM assembler/emitter, native ELF/object generation first, then Mach-O/PE under tested platform gates. Exact CPU feature dispatch for baseline, AVX2, AVX-512 and ARM NEON as actually available.

Do not confuse the proposed AXQ-ISA with a physical transistor architecture or use the word 'qubit' as a storage unit promising arbitrary free exponential compression. Its benefit is that it selects mathematical descriptions of the program with low cost *when applicable*.

### 3.3 The theorem-aware representation selector

The compiler computes a static eligibility proof/certificate and a cost record, e.g. `clifford_valid`, `t_count`, `estimated_chi`, `bond_bound`, `contract_width`, `pauli_support`, `operation_count`, `measure_effect_graph`, `precision_budget` and hardware costs. It chooses an executor per *region*, not merely per whole program. Runtime may change regions only at explicitly typed, legal conversion points with verified transfer semantics. Invalid assumptions and underestimated costs produce deterministic rejected plans or alternative qualified plans, not a hidden approximation.

A region transition may be expensive. A valid candidate must account for both execution and **representation-conversion** time/memory/error. Prohibit conversion when state information necessary to preserve requested observables would be lost. For mixed state or dynamic measurement, preserve conditional histories and branch probabilities with the mode-specific exact/approx contract.

**Novel AXIOM hypothesis R3-H1:** representation choices can be composed as a proof-carrying heterogeneous graph rather than one global simulator. Test against best individual representations and naive hybrid switching on held-out circuits, including adversarial conversion overhead. Claim advantage only if measured.

### 3.4 Numeric strategy

Retain G11's known Q30 as a named compatibility executor, *not* as a forced numeric format for the entire language. Exact Clifford uses finite-field/symplectic algebra; Clifford+T symbolic mode uses an appropriate exact algebraic ring and exact measurement rules where supported; tensor modes use declared integer/fixed/rational/complex floating precision options with errors tracked; approximations have user-set budgets. Exact symbolic angles preserve rational multiples of π until a verified synthesis is chosen. No global ban on numerical floating point in external scientific interfaces, but no hidden substitution of approximate for exact.

### 3.5 Source and executable path, no C11 base

Original ANF64 stage-zero provenance → signed/frozen G11 ANF64 native compiler → AXIOM-native extended compiler source → native ELF / AXQ-ISA object → native executor/kernel → verified output. Extend the compiler incrementally in its own accepted language while using freestanding assembly for fast kernels and target-specific primitives. Develop and qualify an independent native linker/assembler subset if normal linking or external dependency elimination requires it; the existing emitted ELF is a proven narrow native baseline, not proof of all-object relocation support.

**Self-host test:** generations G0→G1→G2→G3 from source, changed-source mutation affects emitted behavior, independent unseen programs execute, byte-identical outputs under controlled deterministic inputs, and all runtime dependencies are inventoried. Keep a trust-chain graph. C11 cannot be a mandatory intermediate at release.

## 4. Architecture modules (all must connect vertically)

1. `language/`: own syntax, parser, type/effect/ownership checker, comptime and modules; original ANF64 accepted as explicit low-level language.
2. `ir/`: structured AXQIR-S/P/R, canonical serialization and independent verifier, version upgrades and reversibility metadata.
3. `analysis/`: theorem eligibility, dynamic effects, gate/observable/rank/treewidth estimates, confidence/proof categories and resource budgets.
4. `passes/`: independently checked Clifford simplification, phase polynomial, ZX-region rewrite, uncomputation, safe cancellation, scheduling, cache invalidation, cost comparison.
5. `execution/tableau/`: packed Pauli frames, inverse tableau and optional graph-state mode; fixed G11 tableau remains accepted as ABI-v1.
6. `execution/magic/`: exact bounded stabilizer decomposition and separate bounded-error randomized/approx algorithms.
7. `execution/tensor/`: MPS and contraction scheduling with monitored bond growth; exact/approx knobs and evidence.
8. `execution/observables/`: Heisenberg Pauli propagation and expectation/moment queries; do not materialize unrequested state.
9. `execution/special/`: matchgate/free-fermion, sparse path sums and decision diagrams after proof of eligibility.
10. `execution/reference/`: preserve dense QVU1; add independent bounded tiny-state oracle for compiler checks.
11. `execution/dispatcher/`: typed state transitions, cost model, objective and error budget, executable provenance per region.
12. `native/`: self-hosted compiler, linker/emitter, native CPU kernels, bit-sliced SIMD, target-specific qualified drivers.
13. `journal/`: G11 complete canonical history, upgraded sharded/delta replay with migration and full-state restoration testing.
14. `sdk/`: ABI, Fortran/Ada/Pascal/Forth and broader language interoperability with true native RUN evidence.
15. `studio/`: source/IR/region plans, truth/precision panels, quantum circuit+state structure, debugger, timeline and performance evidence backed by real trace events.
16. `qualification/`: benchmarks, independent oracles, theorem certificates, formal/refinement proof subsets, fault injection, signed release evidence and trustworthy publication.

## 5. Integrated original P00–P19 (none removed)

The original R2 text (including dependencies and gates) is canonical for everything not explicitly strengthened here. R3 additions are **mandatory overlays**; completion of an R2 milestone alone does not mean the corresponding R3 accelerated release gate is met.

| Existing milestone | Kept exactly | R3 mandatory strengthening |
|---|---|---|
| **P00** Baseline | Freeze G11.1, source map, signed evidence, recorded tests and compiler generations | Baseline both tableau and dense paths; inventory C11 experiment as non-canonical; record source path/hash and no silent change |
| **P01** Typed AXIR | Typed IR, verifiers, direct G11 adapters | Define AXQIR-S/P/R plus theorem-certificate and region handoff versions, preserve G11 packet semantics |
| **P02** Language | Grammar, modules, types, native output | Implement in self-hosted AXIOM/ANF64 path, not canonical C11; retain source spans and numeric/quantum types |
| **P03** Quantum expressions | Ownership, effects, measurement, adjoint, classical control | Add representation-independent ownership; explicit error/replay effect and conversion legality |
| **P04** Verified passes | Gate rewriting and independent validators | Theorem eligibility proof checked separately; phase-polynomial/ZX trials accepted only after equivalence |
| **P05** Target profiles | Legality, routing, scheduling, timing | Add CPU theorem-target profiles, not only QPU-like layouts; record bit width, SIMD, cost and memory |
| **P06** Native ABI | Native objects, libraries, relocation, platforms | AXIOM-native authoring/link path; no C11 compulsory; bit-plane and structure alignment independently tested |
| **P07** Fortran | Bidirectional native array/numeric integration + subset lowering | Fortran numerical kernels feed AXQIR/selected executors; no Fortran as core runtime or fake source lowering |
| **P08** Broader languages | Ada, Pascal, Forth, assembly, Rust, Zig/Nim, etc. | Distinguish source lowering, FFI, and quantum effects; prevent foreign ABI from bypassing theorem contracts |
| **P09** Reusable compilation | Canonical cache/parallel deterministic builds | Include representation certificate, numeric policy, calibration, CPU feature, cost version and all hidden inputs |
| **P10** Native hybrid runtime | Mid-circuit feedback, batch/replay, cancellation | Multi-region native dispatcher, exact conditional events, memory budget and conversion receipts |
| **P11** Interchange/science | OpenQASM/QIR, gradients and observables | Observable-only fast paths, Pauli propagation and independent bounded-error accounting |
| **P12** Uncomputation | Ancilla safety, reversible oracles and cleanup | Structural symbolic cleanup before representation selection; quantify ancilla/rank/tensor costs |
| **P13** Error correction | Logical-code types, syndrome/decoder, injected errors | Bitpacked stabilizer+inverse tableau acceleration; distinguish logical syndrome outputs from full histories |
| **P14** Wider executors | Beyond 32 tableau, sparse or tensor plus GPU if measured | Implement and compare at least two theorem-selected scalable families; dense is a bounded oracle |
| **P15** Formal/testing | Reference semantics, proof subset, fuzz and sanitizer | Certify dispatch legality/conversion and selected optimization passes; adversarial theorem misclassification corpus |
| **P16** Self-host | Native new-language generations and bootstrap trust | Remove C11 mandatory stage; AXIOM compiler compiles its own quantum-region analyzer and emitter |
| **P17** Studio | Live native editor, debugger and circuit view | Region eligibility proof, representation timeline, error budget and measured performance shown from actual trace |
| **P18** Hardware research | Actual device integration only on evidence | Entire offline CPU-first system is independent; hardware/ASIC route stays separately scoped and optional |
| **P19** Release | Source + evidence, signatures, fresh extraction | Publish matrix by circuit family, exactness, region switches and achieved no-supercomputer local measurements |

All specific external language, scientific API, safety, device and packaging requirements in R2 remain in force. Nothing in R3 changes a pre-existing PASS into a new test PASS; actual post-change execution is required.

## 6. New R3 quantum-native milestone sequence (Q00–Q17)

**Q00 — Baseline freeze and source/evidence provenance.** Depends on nothing. Read-only extract, inventory release hashes, machine ABI, ANF64 bootstrap, CLI commands, known precision, old tests and source-to-binary linkage. Record old C11 experiment separately. Gate: signed original matching and independently reproducible *baseline* in an authorized implementation session; no existing source modified.

**Q01 — Mathematical semantics and workload taxonomy.** Depends Q00. Write exact operator/measurement semantics, effect ordering, supported numeric rings, low-magic/low-entanglement and observable-only classes. Construct negative gate sets. Gate: each accepted subclass has a stated theorem with explicit preconditions, independently verified small example and reject cases.

**Q02 — Self-hosted AXQIR-S serialization and compiler seam.** Depends Q00/Q01 and P01. Implement in ANF64/AXIOM; add parse/type/effect, canonical IR, ABI-v1 legacy adapters and independent verifier. Gate: actual native compilation and both existing G11 execution modes; corrupt packets refused; byte-stable IR and terminal output receipts; no C11 dependency.

**Q03 — Scalable exact tableau kernel.** Depends Q01/Q02 and P03. Replace fixed-width internal assumptions in a *new* ABI version while leaving G11's ABI-v1 untouched. Bit-packed X/Z planes, symplectic checks, phase rows, H/S/CX/Pauli, Pauli measurement and dynamic feedback where valid. Gate: 32/64/128/512/1024+ qubit **eligible circuits** run locally within declared budgets; exact outcome/tableau matches an independent oracle on bounded widths; scalable timing and memory plots. No hardcoded threshold defines completion if implementation can process arbitrary N.

**Q04 — Inverse-tableau/graph/Pauli-frame paths.** Depends Q03. Assess inverse tableau and graph-state execution, and separate error-correction syndromes; choose by *measured* win. Gate: equivalent results and measurement distributions, bounded memory, no regressions on adversarial graphs; benchmark each against baseline.

**Q05 — Native bit-slicing and CPU ISA kernels.** Depends Q03/Q04 and P06. Implement unrolled word operations, SOA layout, cache-conscious rows, AVX2 and other guarded accelerators when applicable, native assembly for demonstrated hot kernels only. Gate: identical exact output across CPU features and baseline, cold/warm timings, memory-bandwidth profiles and a demonstrable speed gain (or explicit reject of ineffective changes).

**Q06 — Near-Clifford symbolic engine.** Depends Q02/Q03. Implement exact bounded Clifford+T decomposition with controlled stabilizer-rank growth, rank estimator, T/CCZ/diagonal support after proven lowerings, measurement semantics, selected numerical precision. Gate: non-Clifford interference results vs independent dense reference, held-out randomized circuits, exact-vs-approx mode differentiation, growth/timeout budgets and recorded failures.

**Q07 — Contraction and MPS/TTN engine.** Depends Q02 and Q01. Implement state/tensor format, site reorder, adjacency, bond accounting, contraction planner, exact mode where feasible and bounded truncation mode. Gate: GHZ, shallow 1D, random low- and high-bond circuits, measurement with classical feedback; overlap against reference, tracked discarded weight and residual error where guarantees are valid.

**Q08 — Observable-first/Heisenberg propagation.** Depends Q02/Q03. Compile expectation/Pauli query directly, avoid full-state execution when mathematically justified. Exact Pauli terms then declared approximations for eligible noisy/shallow workloads. Gate: operator propagation tests, error/variance estimates, independently measured rejection cases and no false equivalence between an observable estimate and a full sample distribution.

**Q09 — Restricted special engines.** Depends Q02/Q01. Matchgate/free-fermion recognition (only certified gates/topology), sparse amplitude and decision-diagram engines. Gate: bounded exact oracle, negative misclassification tests, measured wins on selected families; modules may remain experimental if evidence is insufficient.

**Q10 — Theorem-and-cost-directed region dispatcher.** Depends Q03/Q06/Q07; Q08/Q09 may be optional candidates. Assign each proven semantic region to one or more eligible backends using predicted work, memory and conversion cost; deterministic policy and fallback only when semantics match. Gate: across mixed circuits, conversion correctness, branch history, precisely logged selected path, no false approximate fallback, benchmark stronger than single-backend/no-switch baselines on a preregistered accepted corpus. Failed hypothesis is recorded, not disguised.

**Q11 — Certified transformations, synthesis and safe cleanup.** Depends Q02/Q06/Q10 and P04/P12. Phase polynomial, Clifford factoring, ZX-region rewriting, exact controlled-adjoint, ancilla cleanup and resource synthesis. Gate: exhaustive tiny cases, independent differential oracle, phase-correct unitary equivalence including global/relative phase policy, no measurement/effect misordering, measured T/width/depth wins.

**Q12 — Complete native self-hosting and native artifact toolchain.** Depends Q02/Q10 and P16/P06. AXIOM source compiler itself parses/types/lowers/links AXQIR-S/P/R; emit actual native executables and foreign-call ABI. Gate: three compiler generations, real changed-source behavior, mixed theorem-selected workloads, fresh machine no C11 requirement, native executable inspection and completed seed chain.

**Q13 — Scientific workloads and languages.** Depends Q10/Q12 and P07/P08/P11. Validate Fortran first, Ada/Pascal/Forth and lowerings, then other language matrices; connect Hamiltonians, QAOA, phase estimation fragments, arithmetic/oracles, error correction and measurements. Gate: compile/link/run each declared degree of support with independent scientific results, array descriptors and lifetime checks.

**Q14 — Journals, entropy and reversible regions.** Depends Q10/Q12 and P10. Upgrade canonical history across heterogeneous state representations with explicit reversible unitary paths, measurement/entropy preimages and compact snapshot/delta schemes. Gate: byte-exact state restoration where promised, fresh-vs-replay distinction, corruption refusal, bounded retained-history overhead and original G11 regressions passing.

**Q15 — Formal verification and adversarial qualification.** Depends Q10–Q14 and P15. Formalize a critical AXQIR subset and prove/piecewise check pass preservation, dispatch eligibility and selected conversion/refinement; fuzz parsers, binary packets, massive qubit widths, guest security, numerical overflow, entropy paths and concurrency. Gate: buildable artifacts, no unfixed release blockers, independent oracles, published proof limits and worst-case cost envelopes.

**Q16 — Professional developer Studio, docs and export.** Depends Q12–Q15 and P17. Native editor/debugger, source maps, region cost plan, real trace timelines, circuit and symbolic-state views, evidence viewer, QASM/QIR optional importer/exporter. Gate: real multi-module application end to end, user-visible inspect/replay, error correction, crash/undo/restart and accessibility tests.

**Q17 — Publication-grade benchmark/release.** Depends all required Q00–Q16 plus P19. Independent fresh-extraction builds and verified test matrices on Linux x86-64; additional architectures only on confirmed execution; reproducible hashes/signatures, releases ≤300 MB split volumes as needed. Gate: signed acceptance manifest linked to commit+environment, held-out comparisons, failures reported, no mandatory supercomputer, GPU, C11 or external QPU. Rank capability by workload/class, not unspecified universal superiority.

### Binding order and first usable accelerated release

- **Stage A / compatible foundation:** P00 → Q00 → Q01 → P01/AXQIR → Q02; produce native AXIOM source → checked IR → original G11 execution as the first vertical release slice.
- **Stage B / major speed theorem:** Q03 → Q04 → Q05; produce native 64–1024+ stabilizer programs on a normal workstation with exact independent verification. This is **the first priority**, ahead of broad feature proliferation.
- **Stage C / real non-Clifford expansion:** Q06 (stabilizer-rank) and Q07 (MPS) in parallel after their shared prerequisites; Q08 observable-only, Q09 restricted special engines as separate proof tracks.
- **Stage D / original architectural hypothesis:** Q10 dispatcher → Q11 verified optimizations → Q12 full native self-hosting, upgraded AXQ-ISA and ABI. Non-Clifford supported quantum programs must be genuinely run, not just accepted by the parser.
- **Stage E / product completeness:** Q13 language/science, Q14 history/entropy, Q15 rigor, Q16 Studio and Q17 release. Original P00–P19 obligations close on their actual dependencies; scope is not weakened.

Q06/Q07 can be prototyped in isolated native kernels while Q03 is being optimized, but a failed lower-layer gate cannot be hidden by a successful high-layer demo. If Q10 cannot outperform simple selection, release the verified individual kernels and report a rejected dynamic-switching hypothesis.

## 7. Four mandatory test corpora and benchmark design

**Corpus A — exact stabilizer scaling:** Bell, GHZ, graph/cluster, random H/S/CX circuits, quantum error correction syndromes, measurements/feedback, mid-circuit reset, guest ownership and journal round trips. Sweep width 1,2,5,20,32,64,128,256,512,1024 and higher where memory/time evidence permits; independently verify all tractable widths and sampled exact invariants for large widths. Report CPU time, peak RSS, gate/measurement throughput and correctness per class.

**Corpus B — non-Clifford quality:** Clifford+T with 0..many T, approximate stabilizer rank, CCZ, phase-kickback, controlled unitaries, Grover small circuits, QAOA local families, and random circuits designed to defeat compression. Report T-count/rank, overhead, exactness, distribution distance and partial results; do not give 'exact' labels to approximate estimates.

**Corpus C — structural and observable:** 1D low-entanglement, increasing bond dimension, 2D contracted circuits, high-treewidth adversarial gates, expectation-only observables, noisy circuits with/without conditions needed for polynomial methods, matchgate positive/negative cases. Include workload where dense wins and workload where each compression method fails.

**Corpus D — language, machine and release:** Multi-module AXIOM program, three compiler generations, ANF64, Fortran arrays/descriptors, Ada/Pascal/Forth subset where qualified, binary packet fuzzing, stale cache, host feature fallback, exact retained history, replay, wrong IR versions and signed fresh-extraction reproduction. Preserve G11 test corpus in addition.

Pre-register workloads, order and budgets before measuring. Compare against G11 tableau, G11 QVU1 where feasible, a separately written bounded reference and suitably pinned established research executors (e.g. Stim for stabilizer and an MPS implementation) without copying their code. Distinguish gate-throughput vs repeated-shot throughput, compilation vs run time, sampling vs exact probability and CPU vs GPU. Report repeated cold/warm median and variation, actual machine model and compiler revision. A mixed portfolio can win on some corpora and lose on others; release the full table.

## 8. AXIOM-specific innovation experiments (not existing achievements)

**H1: Certified cross-representation region switching.** A proof-carrying DAG with quantified conversion cost selects local tableau, stabilizer-rank, tensor and Pauli execution; publish the actual crossover curves, including failure.

**H2: Native symbolic exact phase lane.** Carry discrete phase/cyclotomic symbols through transformations and only lower to numeric values at an explicit semantic boundary; measure exactness and memory vs Q30 and floating references.

**H3: Measurement-first branch DAG.** Compile measurement dependencies into a shared symbolic decision DAG and reuse pure prefix transitions while sampling fresh branch outcomes. Gate: no cached samples masquerade as fresh, and total variation on held-out bounded circuits agrees within stated statistical error.

**H4: Certified observable slicing.** Retain only causal quantum operators needed for a query under the Heisenberg picture, plus exact effect barriers. Gate: full-vs-sliced equality for exact cases and independently bounded approximate error for limited cases.

**H5: SIMD Pauli geometry.** Tune SoA bit-plane layouts, inverse-tableau update, and cache-aware scan strategies on actual host CPUs. Gate: independent exactness, several microarchitectures where available, and improvement beyond compiler/vectorization noise.

**H6: Safe compressed journal.** Store representation lineage and only reversible deltas where mathematically safe, full preimages where not; verify exact restoration against G11 historical seed chains and corrupted snapshots.

**H7: Cost-estimator robustness.** Calibrate cost models using held-out programs and adversarial workloads; if worst-case predictor is unreliable, use observed-budget caps and a safe alternative, never a claimed universal complexity win.

**H8: Research exploratory targets.** Explore path-integral simulation, binary/ternary native arithmetic, specialized ASIC/FPGA control, symbolic quantum automata and alternative non-von-Neumann representation without treating any as pre-proven. Require independently checkable gate algebra, information-preservation semantics, physical/electrical protocol if hardware is involved, and a measurable advantage over the proven lanes.

## 9. Acceptance labels and release layers

- `SOURCE_PRESENT`: observed in a frozen provided archive, not newly executed by R3.
- `HISTORICALLY_REPORTED`: evidence from existing G11 release; has not been re-executed after any R3 change.
- `PLANNED`: contract written, no implementation.
- `IMPLEMENTED_UNVERIFIED`: real source exists, full gates not yet passed.
- `VERIFIED_EXACT`: independent exact equivalence and execution receipts for a stated scope.
- `VERIFIED_APPROX`: execution and independently justified precision/error/coverage receipts for a stated scope.
- `REJECTED_HYPOTHESIS`: tested negative result and retained evidence, not a program defect.
- `BLOCKED_EXTERNAL`: optional device/hardware external dependency, not a blocker for local compiler.
- `RELEASED`: fresh extracted signed release reproduces declared capabilities.

**First public accelerated claim allowed:** 'AXIOM self-hosted native compiler executes [exactly specified stabilizer circuit class and measured widths] locally with documented scaling.' Broader non-Clifford, measured speedups and full product claims require their own gates. No use of vague 'perfect' without a frozen contract and qualification matrix.

## 10. Source preservation, implementation authorization and output

Preserve G11.1 bit-for-bit. Create an additive worktree only after explicit RESUME. Do not rewrite/deprecate G11 tests to make a new design pass. Keep the R2 source-language priorities, native Fortran integration, DEXr-inspired complete semantic cache identity, researcher-grade provenance, all developer tools, release assets and multi-platform gates. Preserve original R2 file contents verbatim under `preserved/` and list each required milestone in the machine-readable matrix.

Deliverables for an authorized future engineering session: original immutable baseline, modified source with exact diffs, native compiled artifacts (no C11 runtime), tests/oracles/logs, independent benchmarks, semantic/proof receipts, resumable checkpoint, signed release manifest, working SDK, and staged ZIP volumes below 300 MB as necessary. **This R3 deliverable is the planner only.**

