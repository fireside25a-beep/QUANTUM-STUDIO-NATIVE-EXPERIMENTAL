# Quantum AXIOM R4.3 — vertical connectivity, scope and test audit

**2026-11-13 | Scope anchored in R2, R3, R3.1, R4.2 and the latest opt-in-only Clifford correction.** This is a source-grounded native engineering audit, **not** a claim of a completed compiler product, a complete high-level language or physical qubit execution. All source and compiler changes belong to the isolated R4.3 development copy; the original supplied archives and the signed G11 source stay immutable.

## Executive result

- **Passed:** the complete bounded R4.3 qualification command (`scripts/r4_3/VERIFY_R4_3.sh`), including the frozen G11 Ed25519+SHA-256 inventory, R3 compatibility regression tests, R4 source→native compiler, exact non-Clifford path, opt-in stabilizer measurements, and native four-stage self-hosting image identity.
- **Added in this revision:** genuine AXIOM ANF64-native `CCZ` and `CCX` with exact real quantum-state transformations. 1787 source→packet→executor outputs checked against a separately implemented exact full-state oracle, 8 invalid sources and 23 deliberately invalid but checksum-correct packets refused. Tests include interference and a maximum tested register width of 2048, still subject to H/work budgets.
- **Fixed:** one R4.2 test executed stale `build/r4/axqp03.x86_64`; it now executes the canonical, freshly rebuilt `build/r4/exact_paths.x86_64`. The historical binary remains in the volume for provenance but **must not** be mistaken for the current R4.3 kernel.
- **Protected:** G11.1 signed engine restored byte-for-byte after an extended historical rebuild modified evidence; the canonical verification now verifies its original signature both before and after qualification.
- **Incomplete:** the separate, historically broad `engine/scripts/RUN_VERIFICATION.sh` was attempted but timed out during randomized independent Clifford checking. No complete-pass assertion is made for that script in this R4.3 turn.
- **Progress:** 12/38 milestones carry at least one verified partial slice; **0/38 milestones have their full acceptance gates closed**. Full branch/function coverage is not yet demonstrated.

## Source-to-execution connection matrix

| Actual lane | Source / builder | Result | End-to-end tests | Boundary |
|---|---|---|---|---|
| G11 ANF64 compiler | `engine/native/selfhost/compiler.anf` and staged ELF | Native compiler generations | Original G11 receipts, R3 native IR test 3, fresh R4.3 stage-identity | Existing ANF64 not the proposed full high-level quantum language |
| G11 VM / history | `engine/native/machine/*.anf` | 32-qubit stabilizer guest and journal | R3 compatibility tests; original release corpus | G11 source preserved, not integrated into general PATH measurement/journal |
| G11 dense QVU1 | `engine/native/dense/source/*.S` | Bounded Q30 native dense execution, non-Clifford/measure/reset/feedback | R3 native IR and earlier G11 receipts | Fixed Q30/width profile; not a scalable general PATH fallback |
| R3 native compatibility compiler | `native/axqir/*.anf`, `scripts/r3/build_native.sh` | G11-compatible native packet compiler | 7 native IR tests | Not a fully typed common AXQIR-S/P/R implementation |
| Primary AXQIR2 PATH | `native/path_compiler/*.anf` + `native/axqir/support.anf` | Text→checked AXQP03 packet | 173 R4 plus 1787 new R4.3 source-to-packet-to-executor cases | Only PATH syntax, single-target amplitude, explicit opt-in path |
| Primary exact executor | `native/nonclifford_paths/core.anf` + `storage.anf`, built as `build/r4/exact_paths.x86_64` | Exact H/S/SDG/X/Y/Z/T/TDG/CX/CZ/SWAP/CCZ/CCX amplitude | R4 483 cases plus new full-state oracle; malformed packet checks | One basis amplitude; n≤2048, H≤20, op≤4096, work≤35m; no general measure |
| Optional tableau | `native/optin_tableau_v2/*.anf`, `scripts/r4/build_optin_tableau.sh` | Replayed stabilizer measurement states/events | 441 cases/2217 events incl wide GHZ | Only explicit user-selected Clifford lane; no automatic dispatch |
| Historical R4 alternate frontend | `native/nonclifford_paths/source/assemble.anf` | Source present | No R4.3 acceptance claim | Not part of canonical compiler build |
| Future product | R2 P02–P19 and R3 Q01–Q17 | Many planned layers | No full release acceptance | See milestone-by-milestone gates below |

## Static ANF64 symbol linkage (not runtime coverage)

| Source unit | Defined labels | Missing symbol targets | Source-only unreferenced names |
|---|---:|---:|---|
| compatibility_AXQIR_R3 | 70 | 0 | None |
| opt_in_TABLEAU | 94 | 0 | rowloop |
| primary_PATH_compiler | 61 | 0 | aux, seedtag, signed_number |
| primary_PATH_executor | 65 | 0 | None |

These are static symbol-reference checks, not a measurement of branch coverage. For example, PATH inherits `signed_number` from a shared numeric parser used by R3, and its `aux`/`seedtag` storage fields are currently unused. An unreferenced label need not be a crash; a referenced label need not have been executed by tests. No source was declared complete merely because its labels resolve.

## Missing vertical connections — order of attack

1. **Common semantic compiler and ownership gate:** create a real AXIOM high-level grammar, typed AXAST/AXQIR-S with effects, provenance and independent validator. Current PATH source is a restricted packet assembler, not the final language. Preserve all R2 controls and multi-module requirements.
2. **General measurement and feedback:** extend exact non-Clifford execution with mathematically correct state/measurement probabilities, conditional state, replay and effect ordering. The existing QVU1/tableau measurements cannot be relabeled as PATH support. Differentially test entangled branches and norm conservation.
3. **Scalable non-Clifford representations:** add a second genuinely implemented executor family (e.g. contracted MPS or exact stabilizer decomposition) with explicit resource/error budgets, then prove a legal conversion boundary; not just raising allowed qubit width.
4. **Representation selection obeying user intent:** backend selection must be explicit, with Clifford/tableau only when the user chooses it. Add a representation/effect certificate and deterministic refusal rather than hidden substitution.
5. **Unified history and entropy semantics:** migrate only after preserving G11 original journals; attach state-handle ownership, replay proof, reversible region constraints and fresh entropy semantics to the new PATH execution family.
6. **Native object ABI and language interoperability:** complete P06 before qualifying R2 Fortran, Ada, Pascal, Forth or broader interoperability. No foreign language becomes the new canonical core.
7. **Device and Studio:** target profiles, legitimate hardware adapters, an actually connected native Studio, debugger/source maps and packet trace; not a disconnected UI.
8. **Qualification/release:** independent test of full G11 extended pipeline in an isolated unsigned rebuild, formal subsets, sanitizer/corruption/negative corpora, clean extraction on supported OS/CPU, signed full release only after a declared subset passes.

## Complete milestone enumeration, R2 P00–P19

| ID | Requirement | Current assessment | Next complete gate |
|---|---|---|---|
| P00 | Frozen baseline and recovered source map | Verified partial slice | clean extracted baseline passes and every claimed executable maps to source; failures fixed before new features. |
| P01 | AXIR and existing engines connected | Verified partial slice | compare executed results with direct G11 compilation, exact tableau comparisons, declared dense numerical checks, malformed-input tests and byte-stable serializ |
| P02 | AXIOM language foundation | Not yet implemented | parser/formatter round trips, type rejection corpus, shadowing/scoping tests, stable diagnostics, native output and independent result checks. The deliverable i |
| P03 | Quantum expressions, ownership and effects | Not yet implemented | entangled and product inputs, alias rejection, return-path ownership, invalid adjoints and read-after-measurement policy; compare dynamic branches using exact r |
| P04 | Verified pass engine | Not yet implemented | exhaustive small cases plus independent differential corpora; verify pre/post conditions and observable outputs. Preserve effects. Proof claims apply only to th |
| P05 | Target legality, placement and schedule | Not yet implemented | every emitted instruction is legal; routing preserves semantics; schedules satisfy dependencies and timing inputs; deterministic tie breaking. Absent physical t |
| P06 | Native ABI and portable host code generation | Not yet implemented | cross-language calls in both directions, malformed handles, layout tests, linker tests, clean installation and real execution on each platform. Cross-compilatio |
| P07 | Fortran native integration and lowering | Not yet implemented | numerical kernels and feedback execute without a Python launcher; comparison against an independent Fortran compiler; negative alias/lifetime cases; each accept |
| P08 | Broader language compatibility | Not yet implemented | callbacks, exceptions, array layout, lifetimes and quantum-result propagation are tested separately per language. No language counts as source-lowered from an F |
| P09 | Deterministic reusable compilation | Not yet implemented | cold/warm builds agree byte-for-byte; target, input capture, compiler, calibration and pass changes invalidate affected nodes; corrupted cache entries are refus |
| P10 | Native hybrid runtime | Not yet implemented | real mid-program measurement and feedback, worker interruption, error propagation, bounded allocation and recovery from partial output; recorded replay matches  |
| P11 | Interchange and scientific numerical workloads | Not yet implemented | analytical small problems, independent finite-difference checks where valid, convergence/error studies and actual compiled scientific workloads. Preserve result |
| P12 | Safe uncomputation and resource synthesis | Not yet implemented | exhaustive truth tables for small arithmetic, full complex-state checks for coherent inputs, ancilla return-state checks, and resource comparisons against unopt |
| P13 | Logical quantum and fault-tolerant compilation | Not yet implemented | decoder correctness on the bounded campaign, logical operation semantics, accounting identities and sensitivity analysis. Predicted resources and simulated corr |
| P14 | Wider executors and heterogeneous targets | Verified partial slice | Independent small-width oracle, measurement/reset/feedback, wide symplectic checks, packet fuzzing and measured scaling |
| P15 | Formal semantics and adversarial qualification | Verified partial slice | proof artifacts build, fuzz crashes fixed and retained as regressions, independent oracles do not share the tested lowering code, sanitizer blockers are resolve |
| P16 | Language self-hosting progression | Verified partial slice | changed compiler source produces the expected changed behavior, independent unseen programs execute, three complete generations converge where specified, and a  |
| P17 | Developer application | Not yet implemented | editing a real multi-module project, diagnosing and fixing an error, compiling, running, inspecting a measurement branch and reopening the project all succeed i |
| P18 | Device execution and physical research | Not yet implemented | retrievable job/result evidence or measured local apparatus results with instrument provenance. CPU-native quantum-state code is a legitimate software backend;  |
| P19 | Performance, publication and release | Not yet implemented | fresh extraction builds and executes the advertised matrix; installed documentation commands run; updates and rollback work; actual CI and release assets corres |

## Complete milestone enumeration, R3 Q00–Q17

| ID | Requirement | Current assessment |
|---|---|---|
| Q00 | Baseline | Verified partial slice |
| Q01 | Semantics and taxonomy | Not yet implemented |
| Q02 | Native semantic IR seam | Verified partial slice |
| Q03 | Scalable exact tableau | Verified partial slice |
| Q04 | Alternate stabilizer paths | Not yet implemented |
| Q05 | CPU kernels | Not yet implemented |
| Q06 | Near-Clifford | Verified partial slice |
| Q07 | Tensor execution | Not yet implemented |
| Q08 | Observable execution | Not yet implemented |
| Q09 | Restricted special engines | Verified partial slice |
| Q10 | Certified dispatcher | Not yet implemented |
| Q11 | Verified transforms | Not yet implemented |
| Q12 | Native self-host and artifacts | Verified partial slice |
| Q13 | Science and language integration | Not yet implemented |
| Q14 | Journals and entropy | Not yet implemented |
| Q15 | Adversarial/formal qualification | Verified partial slice |
| Q16 | Native product | Not yet implemented |
| Q17 | Release and publication | Not yet implemented |

## Historical scope to preserve

R2 M0–M7 and the full expanded R2 obligations remain: source-level quantum expressions, ownership and adjoints, compile-time operations and modules, array/complex/fixed/rational numeric semantics, typed AXIR, lossless import/export, verified pass engine, deterministic cache, native ABI, original Fortran priority and broader language interoperability, error correction, full deterministic journals and recovery, optional hardware execution, scientific workloads/AD/gradient/observable contracts, and a native Developer Studio. R3 adds proof-carrying theorem eligibility, bitpacked stabilizer (opt-in), symbolic non-Clifford, tensor/MPS, observable-only modes, special structures, an ABI for legal representation migrations and full independent qualification. The newer user instruction makes **general-purpose non-Clifford and higher-register execution the leading direction, never default Clifford dispatch**. Neither planner authorizes marking planned features tested by the current R4.3 slice.

## Exact qualification and build receipt

```sh
cd Quantum-AXIOM
sh scripts/r4_3/VERIFY_R4_3.sh
```

Inputs and receipts: `CONTROLLING_PLANS/` + `INPUT_ARCHIVES/`, `docs/r4_3/NATIVE_THREE_QUBIT_CONTRACT.md`, `evidence/r4_3/THREE_QUBIT_NATIVE_ORACLE.json`, `NATIVE_SOURCE_LINK_AUDIT.json`, `FINAL_QUALIFICATION_RUN.log`, `roadmap/MILESTONES.json`, and unchanged G11 source manifest. The old R4.2 archive is retained independently. Historic G11 full-rebuild log stops in the randomized Clifford oracle and is retained for reproducibility, not represented as success.
