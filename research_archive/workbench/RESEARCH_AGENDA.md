# Open research workbench

## Objective

Determine whether OQ-2 admits a genuinely uniform polynomial-time addressed clause–mixer schedule generator, or establish a precise obstruction for the entire explicitly defined polynomial-depth family. Neither direction is established.

## Proof obligations

1. Maintain the complete explicit-input model, including normalization costs and verifier soundness.
2. Account for all classical preprocessing and schedule-generation time. No hidden solution oracle or hard-coded witness is allowed.
3. For a positive result, derive a universal inverse-polynomial lower bound on satisfying mass for all satisfiable inputs and an explicit uniform circuit description. For a negative result, quantify over every admissible generator or provide a stronger model-specific theorem with exactly stated assumptions.
4. Extend the depth-one implication argument to higher depth only with a new proof. Disconnected components alone do not show that arbitrary polynomial depth fails.
5. Formalize complex amplitude semantics, the continuous inequality and the sharp discrete optimum, then tensor-product composition and asymptotic estimates. Existing Lean components are checked prerequisites, not a completed end-to-end formal theorem.

## Native and independent engineering obligations

- Extend independent exact arithmetic to the sixteenth-root ideal profile while retaining native source fidelity and explicit arithmetic bounds.
- Establish profile-specific integer overflow and denominator bounds, and reproducible precision criteria for Q30.
- Supply a complete matching export toolchain for an independent proof-kernel audit.
- Run conventional four-state RTL simulation and synthesis in a qualified environment; compare with the exhaustive two-state reference.
- Qualify actual guest boot and hardware/virtual machine interaction separately from the byte-identical image rebuild.

## Acceptance rules

A finite test is evidence, not an asymptotic theorem. A failed tool invocation is not a successful verification. Keep original evidence read-only, record test scope, and retain negative controls. All new claims require a statement, proof or counterexample, reproducible evidence, and a clearly delimited status.
