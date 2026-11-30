# Quantum AXIOM | Resolution closure

**Research addendum 2.6.6 • 30 November 2026**

An exact Boolean projection module for the native witness generator. It replaces the former exponential Horn-recursion family with a polynomial binary resolver, and handles mixed 3-CNF through automatic ternary substitution. The qualified unit-subsumed path is the default ANF64 implementation. LLVM remains optional in the inherited affine route.

## Principal mathematical results

For every binary CNF, projection and deterministic reverse reconstruction preserve satisfiability. The previous paired-clause adverse family requires **one leaf**, independent of its width. For all explicit 3-CNF inputs the constructive search is sound and complete, and the generated basis circuit has at most n X gates. For a formula with k free marked ternary variables and explicit encoding length L:

$$T(F)\le512\,2^k(L+1)^3.$$

If k is logarithmically bounded in L, the complete protocol obeys a polynomial logical-work majorant. The general universal generator hypothesis is open; no claim of an unconditional NP/BQP inclusion is made. See [Mathematical closure](docs/Mathematical_Closure.md) for proof, exact definitions, resource model and scope.

## Qualification

| Verification | Result |
|:--|--:|
| New named Lean theorems, including private lemmas | **73** |
| Clean Lean kernel rebuild | **33/33 modules** |
| Compiled objects byte-identical | **33/33** |
| Trust-zero audit | **PASS** |
| Deterministic small-CNF corpus | **202** |
| SAT / UNSAT | **115 / 87** |
| Independent CaDiCaL 2.1.2 / CakeLPR checks | **202 / 87 UNSAT certificates** |
| Exhaustive valuation checks | **17,802** |
| Native reversible valuations | **17,800** |
| Lean vs. baseline native, exact status, branch count and witness | **202/202** |
| Subsumed native vs. baseline, exact status, branch count and witness | **202/202** |
| Cases with fewer materialization attempts | **46** |
| Malformed packets rejected, both executables | **7/7 each** |
| Native ANF64 rebuild | **2/2 byte-identical** |
| Wide Studio qualification | **2,047 and 2,048 logical positions** |

### Paired-clause scaling

The 2,048-variable case contains 4,094 clauses and is solved in one leaf. The baseline generates 4,190,209 resolution pairs; subsumption reduces this to 2,047 materialization attempts, a factor of 2,047. On this host, the baseline five-run median is 14.294 s; the optimized nine-run median is 182.029 ms. Sampling series were taken during qualification, not a controlled isolated hardware comparison. Exact timings, individual samples and independent solver outputs appear in the evidence.

| Width | Baseline attempts | Optimized attempts | Baseline median | Optimized median |
|---:|---:|---:|---:|---:|
| 129 | 16,384 | 128 | 3.754 ms | 1.590 ms |
| 1,025 | 1,048,576 | 1,024 | 1,814.972 ms | 47.537 ms |
| 2,047 | 4,186,116 | 2,046 | 16,069.314 ms | 301.167 ms |
| 2,048 | 4,190,209 | 2,047 | 14,293.580 ms | 182.029 ms |

![Measured projection scaling](docs/projection_scaling.png)

The 2,048-position original Studio tableau reports 2,048 deterministic readouts, with 4,095 tableau operations and exact reversible uncomputation. The original dense AXQIR/QVU execution is also exercised on small inputs. These are measurements of native digital computation, not physical quantum hardware.

## Reproduction and integration

This additive volume uses the unchanged original publication 2.6.3 runtime for ANF64 compilation, CaDiCaL, CakeLPR, and Studio execution. The original runtime is not duplicated. All formal source dependencies and compiled objects required by this addendum are supplied. Use Lean 4.19.0.

```sh
BASE=/absolute/path/to/Quantum_AXIOM_Hpoly_Publication_2.6.3
LEAN=/absolute/path/to/lean ./tests/recheck_lean.sh /tmp/axiom-lean
./tests/rebuild_native.sh "$BASE" /tmp/axiom-native
python3 tests/qualify_resolution.py --base "$BASE" --output /tmp/axiom-baseline
python3 tests/qualify_subsumption.py --base "$BASE" --reference /tmp/axiom-baseline --output /tmp/axiom-optimized
python3 tests/lean_native_crosscheck.py --lean /absolute/path/to/lean --qualification /tmp/axiom-baseline --output /tmp/axiom-lean-eval
python3 source/studio_resolution.py --base "$BASE" --cnf examples/paired.cnf --output /tmp/axiom-studio
```

Source and compiled outputs, proofs, authentic certificates and raw execution traces are supplied. [Native ABI](docs/Native_ABI.md) specifies the interface and refusal semantics. The original backend can be selected explicitly with `--backend llvm` for the inherited affine path only.
