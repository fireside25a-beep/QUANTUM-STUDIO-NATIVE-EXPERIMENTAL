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
