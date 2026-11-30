# Quantum AXIOM Hpoly 2.7.3
## Unconditional classical-to-quantum class inclusion

This additive volume answers the P versus BQP direction question in
the original finite-table uniform circuit model. All 46 prior modules
are preserved with their original source and compiled objects.

## Main theorem

```lean
theorem AXIOM.Hpoly.ClassicalInQuantum.P_subset_BQP
    (L : Language) (hp : ClassicalInQuantum.P L) : BQP L
```

Here P is defined by the original `PolyComputed` finite-table
deterministic machine, emitting exactly a single Boolean decision bit
within a polynomial transition budget. BQP is the **unchanged** original
`UniformGenerator` definition with finite transducer computation,
polynomial size, native gate semantics and bounded-error acceptance.

The construction transforms any such deterministic machine by shifting
its states and using an explicitly generated finite rule table. When
the original machine emits its unique decision bit b, the compiler
emits exactly one of two fixed 18-bit native circuit encodings. The
emitter has exactly 18 additional transitions. The two circuits use
two qubits, two reversible gates (X and CNOT), and one readout.
Their exact Born distributions are singleton lists [[b]]. The size is
5 under the inherited definition.

The `compile_run` theorem proves the compiler correct for every
original rule table, every configuration starting with an empty output,
and every bounded run whose output is a single bit. No finite fixture
corpus stands in for the universal proof. The polynomial budget is
bounded by the original polynomial plus the fixed 18-transition cost.
Thus the new inclusion is unconditional and in the inherited uniform
model, not a substitution of a circuit-class definition for P.

This is a formal construction of the standard known inclusion
P subseteq BQP; it is not a scientific proof of strict inclusion.

## Exact relation to the previous result

The module also checks:

- `equality_iff_reverse_inclusion`: P = BQP iff BQP subseteq P.
- `strict_inclusion_iff_witness`: P != BQP iff a language in BQP
  outside P exists.
- `unconditional_inclusion_and_route_gap`: the proved class
  inclusion coexists with the recursive marked-circuit probability
  limitation in 2.7.2.

Failure of the single marked-circuit procedure supplies neither a
language in BQP outside P nor a proof that all BQP languages can be
decided in P. It therefore settles neither equality nor strict
inclusion. The original NP/coNP consequence of Hpoly still has the
explicit generator and model-translation premises. No unconditional
NP subseteq BQP, P = BQP, or P != BQP statement is asserted.

## Verification

- 47 cumulative mathematical modules, clean Lean 4.19.0 trust=0
  recompilation and exact compiled-object comparison.
- New proof chain uses only Lean's standard axioms (no admitted proofs,
  no new axioms).
- Seven finite-machine fixtures; all 255 inputs of length 0 through 7
  per fixture, 1,785 actual compiler/decision-circuit checks.
- The two native decision-circuit gate truth tables independently
  encoded as CNF. CaDiCaL finds a valid model for both; forcing the
  wrong output yields UNSAT, 2/2 LRAT certificates checked by CakeLPR.
  These external checks validate the concrete circuits, not the
  universal class theorem (the latter is kernel checked).
- No physical quantum hardware or missing Studio runtime is claimed.

## Reproduce

```sh
sha256sum -c SHA256SUMS
LEAN=/path/to/lean ./verifiers/recheck.sh
./verifiers/circuit_sat.sh /tmp/axiom-decision-check
```

The separate standalone Linux x86-64 CaDiCaL and CakeLPR binaries are
recovered verification tools. Their redistributable sources are not
duplicated in this volume; set CADICAL and CAKELPR to use an independent
installation instead.
