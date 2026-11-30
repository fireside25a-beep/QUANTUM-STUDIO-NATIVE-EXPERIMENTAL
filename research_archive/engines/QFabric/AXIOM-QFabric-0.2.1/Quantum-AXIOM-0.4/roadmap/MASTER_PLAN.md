# R4 controlling override — user-selected quantum-native execution

**Revision R4.2 engineering continuation, 13 November 2026.** The complete previous R3.1 master appears below unmodified and remains separately frozen under `CONTROLLING_PLANS/LATEST/`. The original R2/R3 files are also preserved. This latest user directive takes precedence over conflicting details in those older plans, without deleting their obligations.

- Quantum AXIOM is a general, higher-qubit, **non-Clifford-primary** design. Exact stabilizer/Clifford tableau is a genuine but **user-opt-in** path. No hidden automatic Clifford selector, no default tableau, and no putting stabilizer scaling ahead of general quantum capabilities by mandate.
- The new core authoring substrate is AXIOM's own ANF64/self-hosting lineage. Do not substitute C, C11, Rust, Python or another external language for the core. R2's foreign-language interoperability requirements remain **separate interfaces**, not a license to choose a new implementation foundation.
- The current native exact non-Clifford PATH compiler and executor are a **verified bounded slice** (one target amplitude) under AXQP03, not a claim of full-state, dynamic measurement or physical qubit hardware at arbitrary width. Source and oracle receipts are in `docs/r4` and `evidence/r4`.
- All original P00–P19, Q00–Q17 and R2 M0–M7 requirements remain open until their complete individual gates pass. A successful experiment is not a completed milestone.
- The source archives, signed G11.1 original engine and original planners remain preserved unmodified. The R4 artifact is an engineering checkpoint, not a complete final compiler/Studio release.

---

# Quantum AXIOM unified master roadmap

Revision R3.1 • 13 November 2026 • Implementation resumed by explicit user instruction

This is the single controlling roadmap. It integrates the user's R3 architecture with every P00–P19 requirement, research idea, language feature and product obligation from R2. The complete original R2 planner is reproduced below and retained byte-for-byte in `preserved/R2/`. R3's architecture takes precedence wherever the older appendix describes a C11 frontend, a fixed execution representation, mandatory external service, or conflicting sequencing. The former plan-only stop is superseded solely by the user's explicit Resume instruction. No old PASS is promoted to a post-change result.

## Architecture and preservation

The canonical path is AXIOM source → self-hosted AXIOM/ANF64 parser and type/effect compiler → quantum semantic IR → theorem and cost analysis → verified representation selection → native CPU/assembly kernels → independently checked evidence. G11's native compiler, tableau, journal and assembly dense executor remain compatibility paths. C11 is not the canonical compiler, qubit representation, intermediate source or required normal build/run dependency. The prior experimental C11 tree is preserved separately as non-canonical; it is neither merged nor deleted.

Logical qubit semantics and storage are separate. Select mathematical representations from proven properties of the actual circuit, with explicit conversions and resource costs. No mandatory IBM service, cloud credentials, GPU, KVM, supercomputer or HX89/BF13 project incorporation. DEXr implementation is not copied. Its complete semantic identity, typed callback boundary and checked reuse ideas remain part of the independent cache/ABI design.

The signed `engine/` remains unchanged. Canonical new work lives in native AXIOM/ANF64 source and assembly. Independent tests may use Python or other languages with a documented boundary. At the designated native release gate, source compilation and normal execution must work without a C11 compiler or Python. All trusted bootstrap inputs, native image identities and constructor stages are recorded.

## Quantum semantics and representations

The source language has modules, functions, generics, classical/numerical/quantum expressions, compile-time evaluation and separate compilation. Quantum expressions have explicit ownership, composition, control, adjoint, measurement, reset and feedback semantics. No S-expression syntax is imposed. Register ownership is linear or explicitly borrowed; copying a classical handle does not clone a quantum resource. Unsupported aliasing and invalid adjoints are rejected. Classical `if` and coherent quantum control are distinct typed operations.

Types include qubit, qreg<N>, borrowed register, effect-qualified quantum operation, measurement result, classical bit/bitvector/integer, symbolic angle, rational, named fixed-point mode, complex pair, SIMD lane group and versioned state handle. Effects include allocation, mutation, observation, entropy, external I/O, failure, replay and foreign calls. Numeric domains stay explicit: exact symplectic algebra, exact algebraic phase rings, Q30 compatibility, and declared approximate tensor/observable modes. No hidden float/fixed conversion, no approximation labeled exact, and no reused sample presented as fresh entropy.

Semantic stages are AXAST (source locations and bindings), AXQIR-S (semantic effects and ownership), AXQIR-P (eligibility and resource certificates), AXQIR-R (explicit representation operations and conversions), AXQ-ISA (versioned machine contract) and native artifacts. G11 packet formats keep their original identifiers. A new format never silently reinterprets an old packet.

Each region carries its accepted theorem conditions, T count/rank estimate where relevant, bond/contraction bounds, observable support, measurement dependencies, precision budget, operation count and cost-model version. Static estimates are checked against runtime resource budgets. Switching includes conversion time, memory, error and conditional-history costs. A failed estimate cannot trigger a hidden semantic or precision change.

| Execution family | Eligibility and contract | Required validation |
|---|---|---|
| Packed tableau | Stabilizer preparation, Clifford transformations, admitted Pauli measurement and controls | Exact bounded-width oracle; scalable memory/time and valid symplectic relations |
| Inverse tableau, graph state, Pauli frames | Certified stabilizer workloads and measurement patterns | Match exact results/distributions, including adversarial graphs |
| Near-Clifford stabilizer sums | Tractable non-Clifford resource count; exact and approximate modes separate | Non-Clifford interference, rank growth, measurement and error validation |
| MPS/tensor/tree contraction | Controlled entanglement/bond or contraction width | Monitor growth and conversion costs; independently justify truncation/error claims |
| Observable/Heisenberg | Required observables with justified causal/Pauli structure | Exact comparison or explicit approximation/variance contract; never claim full distribution from one observable |
| Matchgate/free fermion | Proven restricted gates, topology, preparation and measurement family | Positive and negative recognition tests and bounded oracle |
| Sparse/path/decision diagram | Actual sparsity or repeated structure | Real computation, growth monitoring and adversarial cases |
| Dense reference | G11 QVU1 Q30 semantics, bounded native executor | Preserve original numeric behavior and independent oracle |
| Optional physical device | Real capability metadata and real accessible apparatus | Actual retrievable execution or instrument evidence; independent of the local software release |

## Modules and language compatibility

Language, IR, analysis, passes, tableau, magic, tensor, observables, special executors, dispatcher, native compiler/emitter, journal, SDK, Studio and qualification form connected executable paths. Do not create empty modules to imply progress. The release retains the complete prior command-line, native Studio, language server, formatter, debugger, source maps, trace viewers, package locking, reproducibility, signing, SBOM, API, accessibility and recovery requirements.

Fortran stays the first scientific-language integration: real descriptors, ranks, strides, column-major layout, complex values, lifetimes and bidirectional native calls, followed by independently validated source/semantic-IR lowering. Ada, Pascal/Modula, Forth, assembly, Rust, Zig/Nim, C/C++, Julia, Python/Ruby/JavaScript and managed language paths retain the complete R2 matrix. Native FFI, source lowering and quantum integration are separate support claims. FFI alone is never reported as a general compiler for that source language. Foreign code cannot bypass effect, ownership or representation eligibility contracts. Optional OpenQASM/QIR interoperability does not impose their execution services.

## Unified implementation sequence and gates

Q tasks are the authoritative sequence; the P work is integrated in the same task groups, not a second competing implementation. Joint tasks such as P01/Q02 and P16/Q12 have one gate and no circular dependency.

| Task | Included P requirements | Implementation and completion gate |
|---|---|---|
| Q00 Baseline | P00 | Freeze sources and evidence; verify signed G11, native generations and both executors. Record prior C11 experiment without reuse or deletion. Preserve actual post-change receipts separately. |
| Q01 Semantics and taxonomy | P02/P03 design, P15 reference | Specify operator/measurement rules, effects, exact rings and eligible workload classes. Independent positive and negative examples for each enabled theorem. |
| Q02 Native semantic IR seam | P01, P02 first slice | Implement native AXIOM/ANF64 parser, semantic verifier and canonical serialization plus both G11 lowering paths. Gate: native compilation, packet mutations, deterministic bytes and executed output equivalence; no C11 stage. Partial slices remain partial. |
| Q03 Scalable exact tableau | P03, P14 | New ABI with word-packed X/Z planes and phases; variable N, Clifford/Pauli operations, measurement and feedback. Execute eligible 32/64/128/512/1024+ workloads locally with bounded oracle and measured memory/time. Width field alone is not completion. |
| Q04 Alternate stabilizer paths | P13/P14 | Inverse tableau, graph/Pauli-frame paths and syndrome extraction. Exact results/distributions; compare adversarial graphs and memory. Adopt an alternate path only on evidence. |
| Q05 CPU kernels | P05/P06 | Native layout, bit slicing, cache improvements and guarded SIMD. Compare exact results across baseline and available CPU paths; retain speedups only when measured. |
| Q06 Near-Clifford | P03/P14 | Exact bounded stabilizer decomposition, symbolic phase and controlled rank growth; T/CCZ support through proved lowering. Gate: interference, measurement, held-out random circuits, growth/error budgets. |
| Q07 Tensor execution | P14 | MPS/TTN/contraction format, ordering and bond accounting; exact and truncating modes. Gate: low/high-entanglement, GHZ, 1D/2D and feedback against reference with justified error metrics. |
| Q08 Observable execution | P11 | Native Pauli/Heisenberg queries and eligible causal slicing. Gate: exact propagation and qualified approximate error/variance; do not conflate query estimates and state sampling. |
| Q09 Restricted special engines | P14 | Matchgate recognition plus sparse/path/decision methods. Gate: actual algorithms, negative classification tests, bounded exact oracle and measured wins; insufficient evidence retains experimental status. |
| Q10 Certified dispatcher | P05/P09/P10 | Per-region theorem and cost policy with conversion, memory, precision and branch history. Gate: mixed-circuit equivalence, no hidden approximation, held-out comparisons against single engines and naive switching. |
| Q11 Verified transforms | P04/P12 | Clifford factoring, phase-polynomial and ZX trials, controlled adjoints, safe uncomputation and reversible arithmetic synthesis. Gate: independent equivalence including relevant global/relative phase, effect ordering and ancilla cleanup; measured cost change. |
| Q12 Native self-host and artifacts | P06/P16 | New language compiler compiles parser, type/effect analysis, region analyzer and emitter; native linking/object requirements. Gate: three convergent generations, changed-source behavior, unseen programs, complete bootstrap inventory and build/run without C11. |
| Q13 Science and language integration | P07/P08/P11 | All previously specified language, Hamiltonian, gradient, QAOA, arithmetic and error-correction workloads. Gate: actual compile/link/run matrix, numerical oracle, descriptor/lifetime tests, explicit derivative/error policies. |
| Q14 Journals and entropy | P09/P10 | Complete cross-representation history, native replay, reversible deltas where safe and retained preimages elsewhere. Gate: exact promised restoration, corruption refusal, fresh/replay distinction, G11 regressions and memory/time tradeoffs. |
| Q15 Adversarial/formal qualification | P15 | Formalize a critical subset and check conversions, dispatch and passes. Fuzz parser/packets/widths/ownership/numerics/concurrency; fix blockers. Gate: buildable proof artifacts and independent oracles with exact scope. |
| Q16 Native product | P17, P11 interchange | Native editor, debugger, LSP, formatter, source maps, region/cost/precision timeline, evidence viewer and optional export. Gate: recorded real application edits/build/run/replay, crash/restart/undo and accessibility. |
| Q17 Release/publication | P19; P18 separate optional research | Fresh extracted native builds, signed source/artifacts, dependency/ABI/platform matrix and independent benchmarks. Split archives only if needed, each below 300 MB. Gate: actual executed release subset and same-commit CI/assets; no mandatory remote service, GPU or C11. |

Stages: compatible Q00→Q01→Q02; scalable exact Q03→Q04→Q05 is the first acceleration priority; non-Clifford Q06/Q07 after foundations; optional candidates Q08/Q09; Q10→Q11→Q12 original architecture and self-hosting; Q13→Q14→Q15→Q16→Q17 product completion. Preserve all earlier gates even when task order changes. Formal/refinement and safety testing starts with each component, then Q15 consolidates it. P18 physical research remains optional to the CPU release, with actual physical evidence required for physical claims.

## Research hypotheses, including both planners

H1: certified cross-representation DAG selection beats a suitably chosen individual backend and naive switching on a preregistered held-out corpus, accounting for conversion cost. H2: exact symbolic/cyclotomic phases improve relevant accuracy and cost versus Q30/floating references. H3: measurement dependency DAGs reuse pure prefixes while still sampling fresh outcomes; compare distributions and replay independently. H4: observable slicing preserves exact results where certified and has justified errors otherwise. H5: bit-plane, inverse-tableau and cache layouts improve measured CPU throughput without changing exact outputs. H6: representation-aware journal deltas retain full promised restoration with lower overhead. H7: robust cost models withstand adversarial circuits and resource caps. H8: exploratory path-integral, binary/ternary, symbolic automata and FPGA/ASIC/non-von-Neumann proposals need their own algebra, information-preservation and physical protocols where applicable.

Retain R2's expression-driven synthesis, complete semantic compilation cache, native scientific-language integration and deterministic routing experiments. Compare full rebuild versus source-only and semantic dependency caches. Include kernel, captured inputs, compiler/pass versions, target, numeric policy, representation certificate, CPU features and calibration in identity. Verify cache corruption and stale hidden-input cases. Measure native Fortran/Ada integration against process orchestration, including copies and allocation. Include cases where AXIOM loses. Research failure retains a counterexample and redesign; implementation defects are fixed rather than relabeled research limits.

## Qualification corpora

A: exact stabilizer Bell/GHZ/graph/cluster, random Clifford, syndromes, measurement/reset/feedback, ownership and histories over widths 1,2,5,20,32,64,128,256,512,1024 and larger where measured. Compare bounded exact oracles and scalable invariants; report CPU/RSS, compile/run and shot/gate throughput separately.

B: non-Clifford interference, varying T/rank, CCZ, controlled unitaries, Grover, local QAOA and compression-defeating circuits. Report exactness, precision, distributions, rank growth and actual failure budgets.

C: low-entanglement versus high-bond/high-treewidth circuits, observable-only and noisy regimes with explicit theorem conditions, matchgate positives/negatives, and workloads favoring dense execution.

D: multi-module language, three compiler generations, ANF64, Fortran descriptors, other qualified languages, packet fuzzing, stale cache, feature dispatch, complete history, replay, wrong versions and signed extraction. G11 corpus remains mandatory.

Preregister datasets, budgets, numerical policies and metrics. Pin external reference implementations such as a stabilizer or MPS engine when used for comparison; do not copy them into AXIOM or claim their results as ours. Report hardware, versions, repeats, cold/warm medians and variation. Exact distribution, sampled result and observable estimate are different output contracts. Define the release feature subset before freezing it, and require every advertised optional feature to pass its own gate.

## Progress, authorization and watchdog

Status vocabulary: SOURCE_PRESENT, HISTORICALLY_REPORTED, PLANNED, IMPLEMENTED_UNVERIFIED, VERIFIED_EXACT, VERIFIED_APPROX, REJECTED_HYPOTHESIS, BLOCKED_EXTERNAL, RELEASED. Existing baseline reproduction can be verified for its actual source/environment without implying later work passed. Native development proceeds only from real source and receipts.

The user has explicitly authorized resumption. Use one local 200-second watchdog during the active session. It verifies the plan pin and inspects actual progress, never modifies source or fabricates success. It cannot wake an inactive conversational agent. Stop instructions immediately stop work and the watchdog. The exact last gate, source hashes, outstanding defects and next action go in a resumable checkpoint.

## Prior planner preserved in full

The following complete R2 text retains every original requirement and idea. Its C11 architecture and old plan-only state are superseded above. It remains the detail reference for all unaffected requirements.

---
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
