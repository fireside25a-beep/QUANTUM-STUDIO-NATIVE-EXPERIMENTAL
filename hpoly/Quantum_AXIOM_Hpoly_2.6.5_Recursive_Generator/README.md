# Quantum AXIOM | Recursive witness generation

**Research addendum 2.6.5 · 30 November 2026**

A deterministic, automatically selected Horn-backdoor generator in the original ANF64 execution path. The selected variables are derived from the formula, not supplied as witness information. The Studio controller uses its existing Horn and affine routes first; a native recursive fallback handles remaining explicit 3-CNF inputs. LLVM remains optional only for the original affine route.

## Mathematical results

- Every explicit 3-CNF is handled by the constructive recursive mathematical algorithm: SAT returns a verified assignment and UNSAT returns no assignment, with a kernel-checked completeness proof.
- Every generated circuit is valid, normalized, has at most \(n\) X gates and returns a satisfying witness with probability exactly one on SAT. On UNSAT the exact verifier accepts with probability zero.
- Positive singleton clauses fix certified forced bits before recursion. The optimization preserves completeness and reduces a previously exponential family to one leaf.
- Let \(k\) be the number of remaining marked bits and \(L\) the length of the explicit unary-index formula encoding. The full logical work, including two independent preparations and validation, satisfies

\[
T(F)\le 192\,2^{k}(L+1)^2.
\]

If \(2^k\le(L+1)^d\) for a fixed \(d\), the complete budget is at most \(192(L+1)^{d+2}\). This is an unconditional constructive result on that certified class.

The universal existence assertion \(\mathcal H_{\mathrm{poly}}\) is **not established**. Both the baseline and positive-unit-pruned recursions have explicit satisfiable families on which their actual leaf counts are \(2^k\); Lean proves that no fixed polynomial bounds those leaf counts. This is a result about these specific recursions, not a lower bound for all quantum algorithms. The conditional BQP inclusion and original-model translation obligations from 2.6.4 are preserved.

See [the complete theorem and scope](docs/Recursive_Theorem.md).

## Qualification

| Check | Result |
|---|---:|
| New named Lean theorems | **66** |
| Clean Lean modules rebuilt | **26/26** |
| Lean trust-zero audit | **PASS** |
| Compiled Lean objects byte-identical | **26/26** |
| Small 3-CNF corpus | **170** |
| SAT / UNSAT | **106 / 64** |
| UNSAT certificates checked by CakeLPR | **64** |
| Exhaustive valuations independently checked | **13,934** |
| Native reversible valuations | **13,932** |
| Exact Lean/native evaluations, both modes | **170/170** |
| Optimized cases with fewer leaves | **55/170** |
| Optimized native replay cases incl. scaling | **182** |
| Large optimized test | **2,048 variables, one leaf** |
| Full replay artifacts byte-identical | **3,978/3,990** |
| Remaining replay artifacts | **12, timing only** |
| Native compiler rebuild | **byte-identical** |

Actual packets, assignments, original tableau/QVU traces, DIMACS, LRAT, proof checker logs, reversible forward/inverse outputs and Lean evaluation outputs are included. Wide tests are basis/stabilizer executions, not arbitrary dense state vectors or physical qubits.

## Reproduction

Use the full Lean 4.19.0 distribution:

    LEAN=/path/to/lean ./tests/recheck_lean.sh

Native integration uses the unchanged 2.6.3 base runtime explicitly. This additive release does not duplicate that full runtime.

    BASE=/absolute/path/to/Quantum_AXIOM_Hpoly_Publication_2.6.3
    ./tests/rebuild_native.sh "$BASE" /tmp/recursive-rebuilt
    python3 tests/qualify.py --base "$BASE" --native /tmp/recursive-rebuilt --output /tmp/recursive-baseline
    python3 tests/qualify_pruned.py --base "$BASE" --native /tmp/recursive-rebuilt --baseline /tmp/recursive-baseline --output /tmp/recursive-pruned
    python3 tests/lean_native_crosscheck.py --lean /path/to/lean --baseline /tmp/recursive-baseline --pruned /tmp/recursive-pruned --output /tmp/recursive-lean
    python3 tests/compare_replays.py evidence/native_run /tmp/recursive-baseline /tmp/baseline-replay.json
    python3 tests/compare_replays.py evidence/pruned_run /tmp/recursive-pruned /tmp/pruned-replay.json

Run the integrated Studio:

    python3 source/studio_recursive.py --base "$BASE" --cnf examples/fallback.cnf --output /tmp/recursive-studio

The --direct-recursive flag selects the native recursive fallback for qualification. The default first tries the original routes. Resource exhaustion, arithmetic overflow or I/O errors are failure, never an UNSAT decision.

## Layout

- formal: Lean sources, compiled objects and audit entry points.
- native, bin: ANF64 source and x86-64 executable; no new C/C++/Python solver core.
- source: ABI marshaling and Studio integration.
- tests: recompile, independent qualification and proof replay.
- evidence: actual experimental artifacts and logs.
- docs: mathematical derivations, scope, and native ABI.

Licensing and citation are in LICENSING.md and CITATION.cff.
