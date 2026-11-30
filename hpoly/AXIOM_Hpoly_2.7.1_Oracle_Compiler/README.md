# Quantum AXIOM Hpoly 2.7.1
## Verified constructive quantum oracle compiler

Additive mathematical volume, 30 November 2026. This volume extends
2.7.0 without changing its definitions, proofs, native engine or archived
outputs. It contains all 40 prerequisite formal modules (source and
compiled objects), five new formal modules, an independent native-gate
audit, and 237 original CNF instances and proof records.

### What is now constructed

For each explicit 3-CNF F with n input variables and m clauses the code
constructs, rather than assumes, a topologically ordered Boolean
network; compiles each gate to the original native X, CNOT, and Toffoli
primitives; and performs compute-copy-uncompute. The supplied compiler
is executable Lean source using the inherited Quantum AXIOM gate
representation. It is **not** a new C/Python SAT engine.

| Module | Constructive result |
|---|---|
| NativeOracle | Compile any existing Tseitin network into native gates, prove gate validity and clean XOR semantics. |
| FormulaNetwork | Compile every 3-CNF (including empty inputs, empty clauses, duplicated literals) to a network, and prove the actual predicate and gate/width bounds. |
| QuantumOracle | Prove equality between the compiled native gates and the original integer-amplitude gate semantics, including arbitrary superpositions. |
| MarkedCircuit | Add H preparation and one-bit readout, prove validity, exact amplitude permutation, normalization and Born acceptance probability. |
| IntegratedFinal | Prove a polynomial encoding-size bound and combine the exact marked circuit with the inherited conditional class result. |

The general reversible verifier uses at most 64m+5 gates and n+16m+3
wires. The full marked circuit has size at most 2n+80m+9. For input
encoding length L its native bit encoding is at most 74529(L+1)^2.
Its accepted Born mass after one preparation is exactly

    #SAT(F) / 2^n.

This is a genuine universal exact *verifier* circuit, not a universal
polynomial-time SAT search generator. There is no enumeration of the
ticket denotation in the circuit itself. The deterministic independent
test does enumerate the small archived fixture supports solely to
validate the emitted gates.

### Verification

- 45 mathematical modules rebuilt from clean sources with Lean 4.19.0,
  trust=0, all corresponding objects byte identical.
- No admitted proofs or nonstandard axioms in the new mathematical chain.
- 237 circuits interpreted gate-by-gate on 18,078 support states.
- 18,078 exact inverse executions; every original input and workspace bit
  recovered. The observed acceptance numerators agree with all 237
  original independent model counts.
- Independent CaDiCaL: 149 SAT, 88 UNSAT; CakeLPR: 88 LRAT certificates
  rechecked. No external solver is called by the compiler.

Reproduce on Linux x86-64 with Lean 4.19.0:

```sh
sha256sum -c SHA256SUMS
LEAN=/path/to/lean ./verifiers/recheck.sh
./verifiers/independent_sat.sh
```

Set CADICAL and CAKELPR to use independently installed binaries; otherwise
the recovered binaries in verifiers/bin are used. The full original
Quantum Studio 2.6.3 runtime is not included or executed here. The new
runs are exact gate-level digital audits using the original gate
representation, not physical quantum hardware measurements.

### Exact remaining obligation

The central theorem in the inherited original-class Lean definitions
remains

    UniformCookLevin -> UniformMeasuredCompilation ->
      Hpoly -> (forall L, NP L or coNP L -> BQP L).

The new modules establish actual predicate synthesis and quantum
amplitude semantics, resolving the missing implementation of the
abstract reversible marker. They do not establish the finite-transducer
uniformity proofs of the two complete model translations, nor the
universal generator required by Hpoly. In particular the accepted
probability of this circuit on a unique-model n-variable instance is
exactly 2^(-n); the new theorem marked_unique_probability proves this
directly. A formula-dependent preparation or interference method that
guarantees inverse-polynomial satisfying mass for every satisfiable
formula is still needed. Probability one on every satisfiable input
is an additional, stronger requirement.

The polynomial encoding-size theorem is not a kernel-checked finite-tape
generation-time bound. Consequently this volume does not claim an
unconditional NP/coNP inclusion, a P versus NP resolution, or physical
quantum speedup from these experiments.
