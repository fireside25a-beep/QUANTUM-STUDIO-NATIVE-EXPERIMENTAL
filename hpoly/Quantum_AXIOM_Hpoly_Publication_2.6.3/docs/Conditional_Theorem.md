# Uniform Polynomial Witness-Generator Hypothesis and Conditional BQP Containment

Alexandru Moraru | Quantum AXIOM | Publication edition 2.6.3

## Definition

Let \(F\) be any explicitly encoded 3-CNF of length \(L\), with \(n\) variables. Define \(\mathcal H_{\mathrm{poly}}\) to mean that there exist a classical deterministic polynomial-time uniform generator \(G\) and a positive polynomial \(q\), independent of \(F\), such that:

1. \(G(F)\) produces a polynomial-size ordinary quantum circuit over a fixed efficiently implementable gate set.
2. The circuit returns \(n\) designated measurement bits. For every satisfiable \(F\), the probability that this output is a satisfying assignment is at least \(1/q(L)\).
3. No oracle, postselection or nonuniform advice is part of the computation. All generation and execution costs are counted.

No restriction on separator width or any other structural parameter occurs in this hypothesis.

## Theorem

\[
\boxed{\mathcal H_{\mathrm{poly}}\implies
\mathrm{NP}\cup\mathrm{coNP}\subseteq\mathrm{BQP}.}
\]

Under the uniform definition above, the converse is also true.

### Forward implication

Fix a formula \(F\). Construct \(G(F)\), run \(t=2\lceil q(L)\rceil\) independent copies and accept if one measured output passes the explicit 3-CNF verifier. The generator, circuit size, repetition count, and each verification cost are polynomial in input length.

For an unsatisfiable formula, a verified satisfying assignment cannot exist. Thus the acceptance probability is zero.

For a satisfiable formula, the single-run failure probability is at most \(1-1/q(L)\). Independence therefore gives

\[
P(\text{all failures})\le (1-1/q(L))^t\le e^{-2}<1/3.
\]

In the exact integer-ticket formulation, let \(N\) denote total weight and \(S\) success weight. For integer \(q\ge1\), if \(qS\ge N\), the failure weight \(D=N-S\) satisfies \(qD\le(q-1)N\). The Cartesian product has size \(N^{2q}\) and failure count \(D^{2q}\). Lean proves \(4(q-1)^{2q}\le q^{2q}\), hence \(4D^{2q}\le N^{2q}\) and success probability at least \(3/4\). This proof does not materialize the ticket space; it defines and reasons about its cardinality.

The measured computation and polynomial classical verifier may be composed into a bounded-error uniform quantum circuit using efficient reversible compilation and deferred measurement. Thus 3-SAT is in BQP. By polynomial-time many-one completeness, NP is contained in BQP. Since BQP is closed under complement, coNP is contained in BQP.

### Converse

Assume NP is contained in BQP. Then a uniform bounded-error quantum decision family for 3-SAT exists. For each variable in order, test whether the prefix extended by zero remains satisfiable, using the decision family on the restricted formula. Amplify every query to error at most \(1/(4\max(1,n))\). If the query accepts, retain zero; otherwise retain one. On a satisfiable input, conditional on correct answers to preceding queries, each correct next answer extends a satisfiable prefix.

The union bound gives probability at least \(3/4\) that all \(n\) queries are correct. The resulting candidate is satisfying on that event. Circuit generation constructs the finite decision subcircuits and reversible control without executing a SAT oracle during generation; amplification, adaptive control and deferred measurement remain polynomial. This meets the witness-generator hypothesis.

Thus the equivalence is a conditional complexity theorem. It does not establish either side independently.

## What is formally checked

The exact product-count identities, amplified success and zero false positives are proved in Lean for the concrete typed 3-CNF verifier. The formal model includes explicit uniform transducer and gate semantics, polynomial time/size majorants, the conditioned measured decision protocol and resource bound, and BQP complementation. The standard reduction, general uniform circuit-composition and converse steps above are conventional mathematical arguments; they are not asserted as fresh Lean formalizations.

## Unconditional special-case theorem

Every Horn 3-CNF admits a polynomial-time constructive generator independent of separator width. Deterministic forward closure terminates in at most \(n+1\) sweeps, each checking \(m\) clauses of arity at most three. The resulting model, when it exists, is prepared by at most \(n\) X gates with success probability one. This theorem, including termination, SAT/UNSAT correctness, exact integer-amplitude preparation and witness validation, is formalized in Lean and has a native ANF64 implementation. The complete-graph challenge reaches treewidth 191 without a logarithmic-separator assumption.

The unrestricted \(\mathcal H_{\mathrm{poly}}\) existence problem remains open. Neither a verified structural subclass nor a polynomial-size predicate verifier is a proof of that universal generator existence.
