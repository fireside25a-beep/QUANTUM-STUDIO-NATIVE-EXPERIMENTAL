# Quantum AXIOM — Hpoly 2.7.0
## Final mathematical integration and exact one-round contract

**30 November 2026 | additive research volume**

This release preserves the four recovered publications in full (2.6.6,
2.6.7, 2.6.8, 2.6.9), including native ANF64 sources and binaries, Lean
sources and objects, archived proof certificates, original Quantum Studio
evidence and scripts. It adds two Lean modules and an independent evidence
verifier. No original component or theorem is altered. The original
2.6.3 Studio runtime is a dependency referenced by these publications and
was not recovered here; this is not a complete standalone Studio OS image.

### New formal results

* `formal/OneRoundFinal.lean`: exact single-preparation success, equivalence
  with inverse-success budget 1, nonempty normalized Born distribution,
  exact decision for all supported outcomes, complete one-round cost,
  reduction cost, and the original conditional complexity-class consequence.
* `formal/GeneralAudit.lean`: integrated terminal theorem
  `AXIOM.Hpoly.quantum_axiom_final`, coherent Studio probability and
  logical emission bound, exact support characterization, and measured
  protocol inclusion.
* Matching compiled Lean 4.19.0 kernel objects are supplied.

### Mathematical scope

The original `Hpoly` requires a single finite-transducer uniform generator
valid on **every** encoded explicit 3-CNF input and a universal polynomial
inverse-success bound. The new `ExactHpoly` strengthens the success
condition to probability one after exactly one preparation and readout.
The formal result is

```
ExactHpoly -> Hpoly
UniformCookLevin -> UniformMeasuredCompilation ->
  Hpoly -> (forall L, NP L or coNP L -> BQP L)
```

The inherited reduction/measurement model proves the conditional result
without the two translation hypotheses, for its explicitly defined
classes. The two standard model-translation propositions have not been
constructed in the recovered finite-transducer formalization. They remain
explicit hypotheses of the original-class Lean theorem.

The exact Born denominator in the coherent Studio path is 2^n; the
numerator is the number of satisfying assignments. The circuit uses n
Hadamard gates and the native emission has a quadratic logical-work bound.
This denominator represents a probability distribution, **not a requirement
to enumerate 2^n states when executing the circuit on a quantum device**.
However the distribution alone does not guarantee that the numerator equals
the denominator. The existing exact basis-witness path gives success 1 on
SAT and 0 on UNSAT, independent of width; preparing its deterministic
witness is a separate resource obligation.

Neither universal Hpoly nor ExactHpoly has been established. No proof of
P=NP, P≠NP, or an unconditional NP/coNP inclusion in BQP is asserted.

### Reproduce

Use Lean 4.19.0 (the original release version), GNU Bash and Linux x86-64.
The independent evidence verifier uses recovered ANF64 emission and
external CaDiCaL / CakeLPR only as auditors, not as quantum generators.

```sh
sha256sum -c SHA256SUMS
LEAN=/absolute/path/to/lean ./verifiers/recheck_lean.sh /tmp/axiom-clean
./verifiers/verify_studio.sh
```

The supplied standalone CaDiCaL 2.1.3 and CakeLPR Linux binaries were recovered
from a local prior verification toolchain, rather than from the missing
2.6.3 runtime. Set CADICAL and CAKELPR to independently installed versions
if preferred. Their redistributable source is not reproduced here.
The historical 2.6.6–2.6.9 test scripts referencing the 2.6.3 Studio runtime
remain unmodified. The new verification script does not require that runtime.

### Executed independent checks in this release

| Check | Result |
|---|---:|
| Complete recovered release manifests | 4/4 |
| Recovered files (including manifests) | 11,485 |
| Existing formal Lean modules clean rebuild, trust=0 | 38/38 |
| Existing supplied Lean objects byte identical | 36/36 |
| New Lean modules checked and compiled, trust=0 | 2/2 |
| New axiom audit | Lean standard propext, Classical.choice, Quot.sound only |
| Replayed native coherent circuit encodings | 237/237 |
| Independent SAT / UNSAT classification | 149 / 88 |
| Archived UNSAT LRAT independently checked | 88/88 |
| Malformed native packet refusals | 7/7 |

The evidence directory contains the new logs. Historical Studio runs and
original test numbers are preserved under recovered, not claimed as new
physical hardware measurements. 
