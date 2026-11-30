# Quantum AXIOM Studio | Formal Integration 2.6.2

**Research addendum.** Native ANF64, original AXQIR/QVU and tableau integration, certified Horn witness generation beyond bounded separator width, exact independent-run amplification, and explicit uniform quantum complexity semantics.

## Mathematical result

The universal hypothesis is stated without a separator restriction:

\[
\mathcal H_{\mathrm{poly}} \iff \mathrm{NP}\cup\mathrm{coNP}\subseteq\mathrm{BQP}.
\]

The equivalence is a conventional mathematical theorem (forward implication by verified amplification; converse by amplified decision self-reduction). The Lean development now formalizes the previously missing Cartesian product count and 3-CNF predicate, concrete polynomial and uniform machine/circuit definitions, the conditional measured-decision protocol and its polynomial resource majorant, BQP complementation, and the conditioned coNP transfer. The unrestricted existence assertion itself remains open.

A **new unconditional theorem** covers all Horn 3-CNF, with no width restriction: native forward closure decides satisfiability after at most n+1 sweeps; if SAT, a circuit of at most n X gates prepares a verified witness with probability one. This includes families whose primal graph is complete, hence whose treewidth is n-1.

## Measured qualification

| Check | Result |
|---|---:|
| Total Lean theorems in this addendum, including 9 imported prior statements | 461 |
| New theorems | 452 |
| Finite Lean cross-checks | 350 |
| Formula cases | 333 |
| Native Horn cases | 92 |
| SAT / UNSAT independently decided | 271 / 62 |
| Reversible assignment evaluations with exact inverse | 28,663 |
| Compiled reversible gates across test programs | 790,523 |
| Literal evaluation positions across test assignments | 10,894,642 |
| Reproducible canonical files | 6,027 |
| Maximum exercised Horn formula width | 8,192 variables |
| Complete primal graph challenge | 192 variables; treewidth 191 |

All formal proofs use Lean kernel checking; no custom axioms, proof placeholders, or native decision bypass. The real-amplitude formal gate model is explicit; physical quantum hardware is not claimed. See the study for the exact scope of each theorem and benchmark.

## Unified execution

ANF64 is the primary native backend. Horn closure is compiled by the original first-party ANF64 compiler. The preserved affine reducer remains available; LLVM is an explicit optional affine path. Nonaffine frontier fallback is opt-in and exact, not universally polynomial. The original AXQIR compiler and QVU run coherent predicate circuits; the original reversible64 kernel and independent native implementation check compute/copy/uncompute.

The minimal byte-preserved runtime in this volume allows standalone execution. The preceding 2.6.1 volume is not duplicated wholesale. You can also provide its root with `--base`.

```sh
python3 -B source/studio_integration.py --cnf evidence/qualification/cases/chain_2047/formula.cnf --output run_horn
python3 -B source/studio_integration.py --cnf evidence/qualification/cases/truth_128/formula.cnf --frontier-fallback --output run_general
python3 -B tests/qualify.py --output qualification_replay
python3 -B tests/compare_replays.py evidence/qualification qualification_replay --receipt replay_receipt.json
bash tests/rebuild_native.sh
LEAN=/path/to/lean-4.19.0-linux/bin/lean bash tests/recheck_lean.sh
```

Linux x86-64 runtime. Lean 4.19.0 is the matching formal toolchain. The runtime does not require LLVM to execute native ANF64 Horn closure; the optional affine LLVM binary is retained from 2.6.1. No network is required for the included qualified execution.

## Study and evidence

- `formal/`: mathematical definitions, full proofs, compiled objects and audit.
- `native/`, `bin/`: new original ANF64 program and the native ELF.
- `source/`: Studio integration, audit generation and document generation.
- `runtime/`: minimal recovered native dependencies and licensing notices.
- `tests/`: native rebuild, independent tests, replay and benchmark reproducibility.
- `evidence/`: actual formulas, native ABI packets, reversible programs and readouts, SAT assignments, LRAT proofs, Lean logs and exact replay manifests.
- `docs/`: publication-style mathematical treatment, evidence interpretation and figures.

Copyright and license: new software Apache-2.0; new documentation, figures and experimental data CC BY 4.0. Existing runtime and third-party assets retain their original licenses and attributions.

The 13 compiled formal objects were reproduced byte for byte in a clean directory. The full 461-theorem audit passed both ordinary Lean checking and a separate `--trust=0` import recheck. The standard trusted axioms reported by the kernel are preserved verbatim in the audit.
