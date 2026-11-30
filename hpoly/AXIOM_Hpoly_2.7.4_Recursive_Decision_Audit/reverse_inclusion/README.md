# Quantum AXIOM — Exact Recursive Decision Audit (2.7.4)

## Scope and verdict

This additive checkpoint preserves the 2.7.3 release byte for byte
and connects its actual finite-table and quantum circuit definitions
to an exact deterministic recursive amplitude evaluator, using Lean
4.19.0 with trust=0.

- Established in the inherited model: P ⊆ BQP.
- New: every BQP generator admits the exact classical recursive decision
  implemented in this module. It computes signed amplitudes and acceptance
  mass without materializing the duplicated probability tickets.
- New: a literal, unshared amplitude recursion visits exactly 2^h leaves
  for h Hadamard gates. No polynomial in the encoded circuit length bounds
  that recursion on all valid normalized single-readout circuits.
- NOT established: BQP ⊆ P, P = BQP, P ≠ BQP, NP = BQP, or NP ⊆ BQP.

The failed polynomial bound is specific to the explicit evaluator
without compression or memoization. It is not a complexity-class
lower bound and does not exclude a different classical algorithm.
The exact evaluator has not been proved PolyComputed. The outstanding
obligation for the reverse inclusion is a uniform finite-transducer
implementation of a bounded-error decision procedure with an actual
polynomial transition budget for every inherited BQP generator. The
classical decision can exploit the acceptance gap; exact mass is not
necessary in a future polynomial algorithm.

## New formal results

* evalBack_correct — exact signed recursive amplitude.
* leaves_exact — exact logical leaf count of literal recursion.
* acceptedMass_correct — weighted acceptance equals inherited tickets.
* recursiveDecision_correct — correct threshold for the BQP gap.
* BQP_has_exact_recursive_decision — applies to every BQP language.
* marked_recursion_cost — old native oracle circuit and resource link.
* no_polynomial_for_literal_recursion — no formula-input polynomial
  bounds literal recursive evaluation.
* no_polynomial_in_circuit_encoding — same obstruction measured in
  the encoded circuit length, for valid normalized one-readout circuits.

## Reproducibility

47 prerequisite modules were rebuilt byte-identically from source; the
new theorem module and executable audit module were compiled, with
only standard Lean axioms. The audit exhaustively ran all valid 3-wire
gate strings of lengths 0–3 (6,175 circuits, 49,400 signed amplitudes,
12,350 accepted-mass checks); it also evaluated the exact leaf-count
recurrence up to 256 Hadamards, without enumerating those leaves.

Original sources and checksums are unchanged.

```sh
sha256sum -c SHA256SUMS
sha256sum -c SHA256SUMS_RECURSIVE
LEAN=/path/to/lean bash reverse_inclusion/recheck.sh
```

This is a mathematical model and a digital evaluator audit, not physical
quantum hardware or a claim of a quantum advantage.
