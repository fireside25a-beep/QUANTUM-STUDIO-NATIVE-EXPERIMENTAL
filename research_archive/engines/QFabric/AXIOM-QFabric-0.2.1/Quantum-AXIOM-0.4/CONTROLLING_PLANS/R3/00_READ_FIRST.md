# Quantum AXIOM — Quantum-Native Execution & Language Master Plan

**Revision R3 | 13 November 2026 | PLAN ONLY | Original G11.1 source unchanged**

This revision is the controlling plan for the next AXIOM development volume. It supersedes the *design decisions and sequencing* in the R2 expanded plan while preserving **every original P00–P19 requirement** and the full prior engineering plan verbatim under `preserved/`. It is not a new compiler build or a claim that proposed execution engines already work.

## The user's architectural correction

- **Reject C11 as the AXIOM compiler/quantum-native substrate.** Do not develop the proposed C11 `axiomc` frontend as the canonical product. Any experimental C11 frontend from a separate working tree is non-canonical and must not be merged or deleted without a separately verified migration decision.
- **Reuse the native sources actually present:** ANF64 compiler/self-hosting, the G11.1 machine, its x86-64 instruction generation, canonical quantum tableau and journal, and the assembly-native dense branch. Leave the signed G11.1 release untouched.
- **Make compact quantum semantics primary:** a logical qubit need not imply an allocated two-amplitude statevector cell. Select mathematical representations from the circuit's proven properties, and efficiently execute large *eligible* quantum programs on ordinary CPUs.
- **Do not impose an IBM service/QPU/software stack.** No third-party cloud submit dependency, hidden remote execution, mandatory GPU, hypervisor, or supercomputer. Preserve external formats as optional import/export only.
- **Research is open-ended, implementation is evidence-driven.** Discover and test original AXIOM architectures; record novelty relative to known methods and report counterexamples rather than fabricating benefits.
- **Stop directive is respected:** preparation of this planner does not authorize compiler, source, binary, test or release-tree mutations. Work resumes only on an explicit instruction.

## Reading order

1. `01_QUANTUM_NATIVE_MASTER_PLAN.md` — full architecture, integrated P00–P19, new Q00–Q17 experimental accelerators, sequence and release gates.
2. `02_THEOREMS_AND_RESEARCH.md` — scientific basis, precise applicability and source links (including experiments performed without high-performance machines).
3. `03_SEMANTICS_ABI_TEST_CONTRACT.md` — language, machine representation, conversions, deterministic validation and quantitative benchmarks.
4. `04_DEPENDENCY_AND_MILESTONES.json` — machine-readable gates/status/dependencies, all marked PLANNED or baseline source-present.
5. `05_SOURCE_ANCHORS.md` — what was actually observed in the attached G11.1 ZIP, not inferred.
6. `06_WORKFLOW_AND_RECEIPTS.md` — fix-first instructions, checkpoint protocol, honest publication, no fake watchdog claims.
7. `preserved/` — **unmodified** complete R2 planner, references, original P00–P19 JSON, provenance, README and checksum document.

## Expected major technical change

Old default: `source → C11 frontend → AXIR → existing fixed 32-qubit / dense executor`.

**New target:** `AXIOM source → AXIOM-self-hosted parser/type/effect compiler → Quantum Semantic IR → theorem/cost analysis → verified multi-representation execution → native CPU/assembly kernels + independent evidence`, with the G11.1 native chain retained as a compatibility path.

The theorem-directed pipeline **must be executable from a fresh extracted source tree with no C11 compiler necessary for AXIOM compilation or normal run** at the designated native release gate. Research/build tooling for independent tests may use external languages, labeled separately.

## Reference identity

The archived inputs are exactly `QUANTUM_AXIOM_EXPANDED_LANGUAGE_COMPILER_PLAN_20261113(1).zip` and `Quantum-AXIOM-G11.1-FULL-SOURCE-TECHNICAL-DOSSIER-20261113.zip`. The attached previous planner and G11.1 source archive were inspected for this planning revision. No G11.1 executable was run, rebuilt, edited or benchmarked during R3 planning. Previously described test results remain historical only.
