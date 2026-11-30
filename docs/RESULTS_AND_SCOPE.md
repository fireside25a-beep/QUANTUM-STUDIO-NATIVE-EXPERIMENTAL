# The Hpoly Research Framework — Results and scientific scope

This page governs the interpretation of the consolidated documentation. Older
papers, executable experiments and formal modules are preserved byte-for-byte.

| Item | Status | Evidence / boundary |
|---|---|---|
| Hpoly ⇒ NP ∪ coNP ⊆ BQP | Conditional theorem | 2.6.4/2.7.0; named uniform model translation assumptions remain in the ordinary-class Lean theorem |
| P ⊆ BQP | Proved unconditionally in the inherited formal model | 2.7.3 `ClassicalInQuantum.P_subset_BQP` |
| Exact one-readout decision for every P machine in the model | Proved | `compile_run`, `decision_tickets`, polynomial resource construction |
| ExactHpoly ⇒ one-round SAT witness success | Conditional contract | `OneRoundFinal.lean` |
| Affine, Horn and other qualified restricted generators | Established within the stated family/model | 2.4–2.6 versions |
| General reversible formula predicate oracle | Constructive, with stated resource bounds | 2.7.1; uniform marked state readout mass is #SAT / 2^n |
| Independent repetition of the marked circuit | Explicit limitation with polynomial-run counterfamily | 2.7.2; not a general BQP lower bound |
| Quantum amplitude amplification | Qualified oracle/reflection results under stated assumptions | 2.6.10; not universal polynomial success or an unrestricted complexity result |
| Exact recursive classical decision | Correct exact evaluator; literal unshared recursion has 2^h leaves | 2.7.4; no polynomial finite-transducer implementation or general BQP lower bound |
| Unrestricted Hpoly, NP ⊆ BQP, coNP ⊆ BQP | Not established unconditionally | No universal success/generation proof in this release |
| BQP ⊆ P, P = BQP, P ≠ BQP, P = NP | Not established | No class separation or reverse inclusion is inferred |

The meaning of the supplementary one-readout probability is precise: for the **constructed
P-decider circuit** its one readout is correct with probability 1, including
the preceding polynomial cost of the classical generator. It is not a claim
of probability-one unrestricted SAT solving or laboratory fidelity.

The native-engine, Studio, HIL, and experiment records have their original
version-specific scopes and resource models. Exact simulations, formal Born
distributions, solver certificates, and hardware measurements are different
kinds of evidence. The consolidation rechecks the final Lean theorem and its
independent circuit verifiers; it does not freshly rerun every historical
experiment or claim physical quantum hardware execution.
