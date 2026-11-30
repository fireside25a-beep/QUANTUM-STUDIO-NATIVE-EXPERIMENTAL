# OQ-2: individually addressed canonical clause-mixer schedules
Status: OPEN. See current manuscript sections 3–5. OQ-1 is refuted and is preserved only as historical material.

Input explicit F, length L, densely indexed n given used variables. Canonicalize clause list by eliminating repetitions and tautologies, then deduplicate. For each layer emit k clause indices g and n variable indices b in {0,…,15}; g,b encode angles π/8. Apply per-clause diagonal violation phases exp(-i gπ Z_C/8), then per-variable exp(-i bπ X/8). Measure after all layers, verify original formula.

Question: Does a deterministic polynomial-time G on the explicit input output at most P(L) layers with satisfying assignment probability at least 1/Q(L) for EVERY satisfiable F, where P,Q are fixed polynomials, Q≥1?

The explicit gate realization is polynomial and exact in the fixed alphabet. Uniform inverse-polynomial mass is the missing obligation. Neither finite runs nor Lean modular lemmas establish it. A refutation must rule out every admissible generator and polynomial bound, not merely one schedule; a proof must exhibit an actual generator and prove its universal mass bound.

The restricted forced-literal construction in Theorem 8 is an exact positive case. The original OQ-1 duplicate-clause obstruction in Theorem 6 is unconditional. OQ-2 is a sufficient route to 3-SAT in BQP, not shown equivalent.
