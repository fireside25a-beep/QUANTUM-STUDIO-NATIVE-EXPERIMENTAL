# Supplement: Unconditional classical-to-quantum class inclusion
**Quantum AXIOM 2.7.3 | Alexandru Moraru | 30 November 2026**

## Abstract

The additive terminal module establishes the standard inclusion
$\mathrm{P}\subseteq\mathrm{BQP}$ in the inherited Quantum AXIOM uniform
finite-transducer model. For every deterministic polynomial-time decision
machine, an explicit rule-table compiler produces a uniform generator for a
two-qubit native circuit. A single readout of the circuit returns its correct
decision bit with probability one. Generation time is bounded by the original
polynomial decision budget plus 18 transitions; the circuit has size five
under the inherited size definition. The proof is independent of
$\mathcal H_{\mathrm{poly}}$ and is not an unconditional SAT witness-generator
theorem.

## 1. Definitions and theorem

The original `Complexity.lean` defines `PolyComputed`, `UniformGenerator`,
and `BQP` on Boolean strings. The new `ClassicalInQuantum.P` holds for a
language L when some deterministic finite-table machine, under a polynomial
transition bound, halts with exactly one Boolean output b(x), with
$L(x)\leftrightarrow b(x)=\mathrm{true}$.

The unchanged BQP definition requires an explicitly computed uniform generator,
a polynomial generation-time and circuit-size bound, validity, normalization,
and bounded-error acceptance (at least 2/3 on members and at most 1/3 on
nonmembers).

```lean
theorem AXIOM.Hpoly.ClassicalInQuantum.P_subset_BQP
    (L : Language) (hp : ClassicalInQuantum.P L) : BQP L
```

The only theorem premise is that L belongs to P. There is no Hpoly premise,
SAT oracle, nonuniform advice, postselection, or assumed witness generator.

## 2. Constructive proof

For a machine m witnessing polynomial decision, shift its source states by 36
and reserve states 0–35 for the fixed packet emitter. The compiler simulates
the original machine until its first output bit b. The single-output premise
ensures that this is its final decision. It then emits the exact 18-bit native
encoding for the circuit C_b and halts. The universal `compile_run` lemma
proves this for every finite rule table and applicable bounded execution
starting with empty output.

Both circuits start from |00⟩. Apply X to wire 0, then CNOT from wire 0 to
wire 1 for b = 1, or CNOT from wire 1 to wire 0 for b = 0. Read wire 1.

| Decision b | Gate sequence | Readout distribution |
|---|---|---|
| 0 | X(0), CX(1,0) | [[false]] |
| 1 | X(0), CX(0,1) | [[true]] |

The exact normalized Born distribution has one outcome, b. The
`decision_valid`, `decision_normalized`, `decision_size`,
`decision_encoding_length` and `decision_tickets` lemmas establish the
circuit contract. The compiled transducer finishes within
$p(|x|)+18$ transitions; constant circuit size is 5 and encoding length is 18.
Construct the inherited `UniformGenerator` using these bounds and choose
the accepting bit true. A member has acceptance probability 1; a nonmember has
acceptance probability 0. Equivalently, the decision is correct with
probability 1 for every input in the model.

The classical polynomial decision computation remains included in the
generation cost. Constant circuit size does not imply constant total runtime
or quantum advantage.

## 3. Formal and independent qualification

- Lean 4.19.0: all 47 cumulative mathematical modules, rebuilt with
  `--trust=0`, compared byte-for-byte with archived compiled objects.
- The final theorem has only standard Lean axioms `propext` and `Quot.sound`.
  The proof contains no admitted premise beyond P membership; the final
  theorem is not an axiom or a numerical test.
- Seven finite-machine fixtures, each with all 255 Boolean strings of length
  zero through seven: 1,785 compiler/decision-circuit checks.
- Two independently encoded native decision circuits: their actual constraints
  are satisfiable, and both incorrect-output claims are UNSAT. The two LRAT
  certificates are checked by CakeLPR following CaDiCaL generation.
- The finite checks validate implementations and concrete circuits; the
  universally quantified class theorem is established by Lean.

The probability statement is exact in the mathematical native gate model,
not an estimate from noisy physical hardware.

## 4. Relation to the prior research

The conventional implication
$\mathcal H_{\mathrm{poly}}\Rightarrow
\mathrm{NP}\cup\mathrm{coNP}\subseteq\mathrm{BQP}$
remains valid under the stated uniform witness hypothesis. In the formal
development, the ordinary-class transfer also explicitly uses
`UniformCookLevin` and `UniformMeasuredCompilation`; they are not silently
discharged by the new theorem. The `ExactHpoly` single-preparation contract
is likewise conditional on a uniform generator attaining the exact success
property. Restricted and formula-dependent successful witness-generation
procedures do not supply unrestricted polynomial generation.

The 2.7.2 result limits independent repetitions of the specific marked-uniform
preparation; a unique satisfying assignment gives mass $2^{-n}$ in one
preparation and $1-(1-2^{-n})^k$ after k independent repetitions. It neither
rules out general BQP algorithms nor gives a separation between P and BQP.

The final module proves that equality is equivalent to the reverse inclusion,
and that strict inclusion is equivalent to the existence of a BQP language
outside P. Neither is established here. This supplement does not claim
unconditional NP or coNP containment, P = NP, P = BQP, or P ≠ BQP.

## 5. Artifact references

- `hpoly/AXIOM_Hpoly_2.7.3_Class_Inclusion/formal/ClassInclusion.lean`
- `hpoly/AXIOM_Hpoly_2.7.3_Class_Inclusion/dependencies/Complexity.lean`
- `hpoly/AXIOM_Hpoly_2.7.3_Class_Inclusion/dependencies/RecursiveConnection.lean`
- `hpoly/AXIOM_Hpoly_2.7.3_Class_Inclusion/verifiers/recheck.sh`
- `hpoly/AXIOM_Hpoly_2.7.3_Class_Inclusion/verifiers/circuit_sat.sh`
- `hpoly/AXIOM_Hpoly_2.7.3_Class_Inclusion/evidence/`

The complete original proof volume is retained. The new release-level
qualification log and source inventory are in `provenance/`.
