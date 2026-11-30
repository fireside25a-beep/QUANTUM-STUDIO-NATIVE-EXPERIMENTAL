# Quantum AXIOM Studio | Uniform Polynomial Witness Generation
### Consolidated publication edition 2.6.3

**Conditional complexity theorem. Certified special-case generators. Reproducible native execution.**

## Central theorem

Let $\mathcal H_{\mathrm{poly}}$ be the **Uniform Polynomial Witness-Generator Hypothesis**: there exist a deterministic polynomial-time uniform circuit generator $G$ and a positive polynomial $q$ such that, for every satisfiable explicitly encoded 3-CNF formula $F$ of length $L$, $G(F)$ emits a polynomial-size quantum circuit returning a satisfying assignment with probability at least $1/q(L)$. There is no separator-width restriction, oracle, postselection or nonuniform advice in this hypothesis.

$$
\boxed{\mathcal H_{\mathrm{poly}}\implies\mathrm{NP}\cup\mathrm{coNP}\subseteq\mathrm{BQP}}
$$

This conditional implication is established by exact independent-run amplification, polynomial-time verification and 3-SAT completeness. The converse follows by bounded-error decision self-reduction, so under the stated uniform definition the conventional complexity-theoretic equivalence also holds.

The implication is closed. **The universal existence hypothesis itself remains open.** No unconditional containment of NP or coNP in BQP is claimed.

The Lean development proves the exact independent-run product counts, the verified 3-CNF decision protocol conditional on Hpoly, its polynomial resource bound, explicit uniform machine and quantum circuit definitions, BQP complement closure, and the NP-to-coNP conditional transfer. The standard Cook-Levin reduction and general uniform circuit compilation/converse arguments are supplied as mathematical proofs rather than represented as newly formalized Lean theorems.

## Unconditional constructive results

- Affine GF(2) systems: exact ranks, kernel bases, consistency, counts and coherent preparation.
- Certified scope-affine nonaffine formulas: polynomial generation when a supplied selector certificate has logarithmic size.
- Horn 3-CNF: polynomial closure and exact witness preparation without a separator-width restriction. The generator prepares a valid witness with probability one and at most n X gates, or proves UNSAT.
- General explicit instances: exact frontier counting when enabled, and a reversible formula-verification oracle. No unrestricted polynomial guarantee is inferred from their finite execution.

## Reproducibility matrix

| Verification | Consolidated result |
|---|---:|
| Lean theorem declarations (unique names) | **1,611** |
| Formal modules | **18** |
| Local Boolean relation cases | **278** |
| GF(2) matrix cases | **84** |
| Formula cases in selector/frontier suites | **44** |
| Formula cases in extended suite | **333** |
| Extended-suite native Horn decisions | **92** |
| Reversible assignment/lanes, selector suite | **3,968** |
| Reversible assignments, extended suite | **28,663** |
| Extended-suite compiled reversible gates | **790,523** |
| Canonical files independently reproduced | **7,702** |
| Native ANF64 components recompiled byte-identically | **6** |
| Rebuilt QVU trace comparisons | **50** |
| Largest exercised Horn formula | **8,192 variables** |
| Largest coherent tableau width in selector suite | **2,048 logical positions** |

Counts for different suites are execution counts, not claims about the number of globally unique inputs. SAT and UNSAT decisions have independent CaDiCaL checks; generated UNSAT LRAT proofs are checked with CakeLPR. All evidence includes actual packets, native readouts, witness and proof records, and measured timings.

![Measured native Horn sweep counts](docs/sweep_bounds.png)

![Measured runtime distributions](docs/native_horn_benchmarks.png)

## Unified runtime

The single Studio entry point is `source/studio_integration.py`. It selects native Horn closure, the original native ANF64 scope-affine reducer, or an explicitly enabled recovered frontier route. The original AXQIR compiler, QVU, tableau and reversible64 components are retained. LLVM is an optional affine backend; it is not the main machine. ARM64 and RISC-V optional kernels are compiled; no physical target qualification or physical quantum device execution is asserted.

```text
Quantum AXIOM
├── source/                   Integrated controller and build sources
├── native/                   ANF64 programs; optional LLVM IR
├── bin/                      Native executable and optional ISA objects
├── studio_dependencies/      One recovered original runtime
├── formal/                   Lean source, compiled objects and audits
├── inputs/                   Preserved original affine inputs
├── tests/                    Independent qualification and rebuild tools
├── evidence/
│   ├── affine_and_frontier/  Original selector/frontier evidence
│   ├── formal_integration/   Original Horn/verification evidence
│   └── publication/          Fresh unified rechecks and build evidence
├── docs/                     Mathematical studies, figures and proof index
└── provenance/               Input manifests and consolidation history
```

## Mathematical manuscript and companion study

- [Uniform witness generation and a certified scope-affine construction](docs/Mathematical_Study.pdf)
- [Exact amplification, uniform witness generation, and the Horn closure theorem](docs/Formal_Integration_Study.pdf)
- [Central publication theorem and proof](docs/Conditional_Theorem.md)
- [Formal proof index](docs/Proof_Index.md)

## Reproduce from this release

Linux x86-64, Python 3 and the included original binaries. The formal toolchain is Lean 4.19.0. LLVM 19 and LLD are needed only for optional kernel rebuilds.

```sh
python3 -B source/studio_integration.py --cnf evidence/affine_and_frontier/qualification/cases/nonaffine_selector/formula.cnf --selectors 0 --output run_studio
python3 -B source/studio_integration.py --cnf evidence/formal_integration/qualification/cases/chain_2047/formula.cnf --output run_horn
python3 -B tests/qualify_affine.py --root studio_dependencies --output run_affine
python3 -B tests/qualify_frontier.py --root studio_dependencies --output run_frontier
python3 -B tests/qualify_horn.py --output run_extended
LEAN=/path/to/lean-4.19.0-linux/bin/lean bash tests/recheck_lean.sh
LLD=/path/to/ld.lld bash tests/rebuild_release.sh
```

Supply any explicit DIMACS 3-CNF as the input. The included evidence can be used as test inputs. To choose the optional LLVM affine reducer, pass `--backend llvm`. To enable exact frontier fallback, pass `--frontier-fallback`. The runtime reports structural refusal instead of relabeling an unrecognized formula as solved.

## Provenance and licensing

This is a consolidation of the verified 2.6.1 reconstruction and 2.6.2 formal integration supplements. The 2.6.1 original archive was not recoverable; the original separator-specific 2.6 implementation was not recovered, and the exact nonaffine fallback comes from the preserved 2.5 frontier code. The source manifests and original experiment evidence are retained. Duplicate runtime copies were removed, while fresh compilation and measurement evidence are kept independently. The canonical runtime retains the original binaries; differing fresh linked builds are preserved as build evidence.

New software and formal source: Apache License 2.0. New manuscripts, figures and measured data: CC BY 4.0. Original third-party notices and licenses remain applicable. Cite using CITATION.cff.
