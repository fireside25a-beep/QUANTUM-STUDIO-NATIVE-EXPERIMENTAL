# Quantum AXIOM Studio · Hpoly research supplement 2.6.1 (reconstructed)

**Status:** conditioned complexity-theoretic equivalence proved; universal witness-generator hypothesis open. One Studio execution controller, native ANF64 as the primary elimination backend, optional LLVM IR, recovered frontier counting, original QVU/AXQIR and stabilizer tableau paths, independent SAT and mathematical checks.

## Research statement

Let `Hpoly` assert the existence of a deterministic polynomial-time uniform generator that, given any explicitly encoded 3-CNF formula F, emits a polynomial-size circuit over a fixed efficiently implementable quantum gate set. On satisfiable input, computational-basis readout returns a satisfying assignment with probability at least 1/q(L), for a fixed polynomial q in input length L. No oracle, postselection or nonuniform advice is admitted.

$$
\mathcal H_{\mathrm{poly}}\iff \mathrm{NP}\cup\mathrm{coNP}\subseteq\mathrm{BQP}.
$$

See [the mathematical study](docs/Mathematical_Study.md) for the two proofs and the restricted, constructive generator. This equivalence does not establish its antecedent.

## Execution and verification

| Qualification | Fresh execution |
|---|---:|
| Local Boolean relations, arity 0–3 | 278 |
| GF(2) systems | 84 |
| CNF cases, including refusal | 44 |
| Independent reversible lane executions | 3,968 |
| Maximum coherent tableau width | 2,048 logical positions |
| Lean 4.19.0 declarations compiled and audited in supplement | 357 |

The original affine and nonaffine dependency sources and proof objects are included. Native machine instructions are executed by recovered executables; Python orchestrates certified transitions and independent checks. The dense simulator and tableau are different execution representations selected by the same controller, not separate research releases. ARM64 and RISC-V optional ELF kernels were compiled, not physically qualified. No physical quantum execution is claimed.

## Reproduce

Linux x86-64, Python 3, standard C runtime required. No network is required for the native demonstration and qualification. The formal replay requires Lean 4.19.0 installed.

```sh
python3 -B source/studio_hpoly.py --cnf evidence/qualification/cases/nonaffine_selector/formula.cnf --selectors 0 --dual --output run_affine
python3 -B source/studio_hpoly.py --cnf evidence/frontier/or3/formula.cnf --frontier-fallback --dual --output run_frontier
python3 -B tests/qualify.py --root studio_dependencies --output run_qualification
python3 -B tests/qualify_frontier.py --output run_frontier_qualification
bash tests/recheck_lean.sh
```

Selector indices are zero-based. Use `--backend llvm` only when explicitly choosing the optional elimination path. `--dual` compares the two reducers byte for byte. The frontier fallback is opt-in, exact and not a polynomial-time solver for unrestricted 3-SAT.

## Contents

- `source/`, `native/`, `bin/`: controller, ANF64 program and executable, optional LLVM IR and compiled machine kernels.
- `studio_dependencies/`: recovered runtime assets, native sources, original formal developments, third-party notices.
- `formal/`: new Lean statements, complete proofs, compiled proof objects, audit.
- `tests/`: reproducible test drivers and proof recheck.
- `evidence/`: actual packets, certificates, proof traces, decision outputs, native readouts and measured timing.
- `docs/`: formal research argument, performance semantics and provenance.

The old 2.6.1 archive could not be materialized. This reconstruction is a new checked artifact; the recovered/rebuilt ANF64 reducer source and executable match the historical hashes. The original 2.6 separator extension was not recovered; the general finite-instance fallback is the recovered 2.5 frontier algorithm with independent factor elimination. Historical timing values are not presented as new measurements. See the provenance note for specifics. Recovered third-party and original project license notices apply; no third-party work is relicensed by this supplement.
