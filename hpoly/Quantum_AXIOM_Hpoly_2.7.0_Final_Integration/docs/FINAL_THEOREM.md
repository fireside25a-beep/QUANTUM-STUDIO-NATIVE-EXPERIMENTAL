# Final theorem and open proof obligation

Let F be any explicitly encoded formula, L its input bit length, G a
UniformGenerator, and V_F the original verified Boolean predicate.
Let C = G(enc F); S be the circuit size; A be its polynomial generation
time; R be the preprocessing reduction cost.

Let T(C) be the finite exact ticket denotation of the circuit amplitude
semantics. It is a mathematical representation of Born weights.
For normalized C, |T(C)| > 0. Thus

  Pr[V_F(Z)=1] = count(V_F,T(C))/|T(C)|.

The new theorem all_accept_iff proves this fraction equals one exactly if
every outcome with positive multiplicity satisfies V_F. UNSAT inputs have
zero accepting weight by verifier soundness. No sampling or postselection
can establish a universal equality from finite observations.

The exact generator hypothesis ExactHpoly supplies the same uniform
generator on all encodings, and the equality on every SAT instance; it
implies the inherited Hpoly with q(L)=1.

The complete cost of one preparation and one verifier invocation is
bounded by R + A + S + 6(L+1)^2. In the original amplified protocol, it is
R + A + 2q(L)[S + 6(L+1)^2]. The original polynomial majorant arithmetic
and finite transducer model are retained. A logical-work majorant is not
a proof of native instruction-level refinement.

The theorem quantum_axiom_final combines these statements and the
inherited NP/coNP implication. In Lean's original finite-transducer class
definitions the Cook-Levin reduction and measured-to-circuit uniform
translation remain named premises; no new axiom is introduced.

The missing research obligation is to construct a uniform quantum
generator G, provide its single finite machine, polynomial generation
and circuit-size majorants, and prove for every satisfiable F that its
output has inverse-polynomial satisfying weight (or unit weight for the
stronger exact single-round objective).

The recovered Quantum Studio coherent generator has exact polynomial
emission and an exact H-gate Born distribution. Its output probability is
#SAT(F)/2^n, so polynomial emission alone is insufficient. The witness
preparation generator has exact probability one after witness preparation,
but the universal polynomial preparation guarantee has not been proved.

This is the precise boundary of the verified final integration.
