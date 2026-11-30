# 2026-11-21 actual native test checkpoint

All code originally compiled and executed on x86-64. Previous upstream archives remain byte-exact.

- First-party ANF64 SAT3 executable SHA-256: `cd73335a9078a46518b24be6b031d29bd5a1ec9e6b5306e472c39bdc805cb47a`
- Independent small-n exact DPLL oracle: 350/350 PASS.
- Fresh CPU RDSEED/QSEED-based native SAT tests: 16/16 PASS.
- Independently rerun QVU1 reversible 3SAT two-clause OR predicates: 16/16 PASS.
- Additional 100/100 exact tests PASS with direct QVM forward journal and double-reversal; see `tests/portable_verify.py`.

## Measured final-scale HIL journal SAT decisions

| Family | n | Clauses | Verdict | ms | Native work |
|---|---:|---:|---|---:|---|
| planted | 20 | 85 | SATISFIABLE | 0.790 | 9 flips; 2 uphill |
| planted | 50 | 213 | SATISFIABLE | 0.777 | 177 flips; 32 uphill |
| planted | 100 | 426 | SATISFIABLE | 0.730 | 75 flips; 12 uphill |
| planted | 200 | 852 | SATISFIABLE | 5.381 | 4,867 flips; 1,127 uphill |
| planted | 500 | 2130 | SATISFIABLE | 5.799 | 3,454 flips; 778 uphill |
| planted | 1000 | 4260 | SATISFIABLE | 9.827 | 6,915 flips; 1,478 uphill |
| planted | 2047 | 8720 | SATISFIABLE | 978.123 | 741,613 flips; 158,249 uphill |
| planted | 2048 | 8724 | SATISFIABLE | 398.211 | 286,842 flips; 59,100 uphill |
| critical_random | 20 | 85 | UNSATISFIABLE | 387.631 | 42 sweeps; 12 decisions |
| critical_random | 50 | 213 | UNSATISFIABLE | 1,059.833 | 490 sweeps; 94 decisions |
| critical_random | 100 | 426 | UNSATISFIABLE | 2,375.408 | 4,731 sweeps; 860 decisions |
| critical_random | 200 | 852 | UNKNOWN | 8,332.726 | 250,001 sweeps; 41,864 decisions |
| critical_random | 500 | 2130 | UNKNOWN | 11,195.674 | 100,001 sweeps; 12,545 decisions |

## Negative and scientific boundaries

- 350-case exhaustive oracle is *only for small test instances*. No all-state enumeration is used by the native scale search.
- Uniform critical random n=200 and 500 were UNKNOWN within native budgets; external Z3 previously classified n=200 UNSAT, while n=500 hit a 3-second timeout. Unknown cases are explicitly unresolved.
- 2048-variable result is native SAT with a complete verified Boolean witness on a planted 3-CNF and a real original QVM entropy/history input; it is **not** 2048 physical qubits or a P=NP proof.
- Original dense QVU1 predicate 16/16 validates bounded 7-qubit reversible OR. The 2048-variable solver uses first-party native Boolean clause evaluation and DPLL/SLS, not the 2048-site PolyCell/HyperTP core.
- Original QVM QENTROPY instruction is CPUID-gated RDSEED with flag checking and recorded journal; double-reversal matched byte-for-byte.
- Deliberate bit flips/truncation/trailing data in journal were rejected; legacy QSEED is unkeyed, so one entropy-byte modification is accepted and recorded as a format limitation. The canonical HIL command uses native journal plus reverser.
- No Lean/P-vs-NP claim; DPLL search still has worst-case exponential complexity.
