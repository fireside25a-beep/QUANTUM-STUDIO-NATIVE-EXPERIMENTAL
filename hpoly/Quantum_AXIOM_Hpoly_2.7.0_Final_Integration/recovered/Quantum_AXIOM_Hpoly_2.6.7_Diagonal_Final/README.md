# Quantum AXIOM 2.6.7 · Terminal diagonal theorem

This additive terminal proof imports the existing Quantum AXIOM 2.6.6 kernel-checked development. No inherited theorem, native solver, or Studio engine is replaced.

## Mathematical result

Let $A$ denote the existing false-first ternary-backdoor generator, $T_A$ its defined complete logical-work charge, and $L(F)=|\operatorname{enc} F|$. For a positive-coefficient polynomial $p(L)=c(L+1)^d$, define

$$
k=2^{4(c+d)+10},
\qquad F_k=\bigwedge_{i=1}^{k}\bigwedge_{s,t\in\{0,1\}}
(x_i\lor a^{(s)}\lor b^{(t)}).
$$

The two anchors are distinct from each other and from every selected variable. All clauses have exactly three distinct variable indices. There are $k+2$ variables, $4k$ clauses, and $L(F_k)\le32(k+3)^2$. The family is satisfiable; every model forces all the $x_i$ to true. The existing recursive algorithm must visit exactly $2^k$ leaves.

The terminal theorem `AXIOM.Hpoly.central_diagonal_final` connects the preceding exact witness circuit contract for every 3-CNF, the unconditional polynomial binary result, and a constructive diagonal:

$$
\forall p\;\exists F\;[\operatorname{SAT}(F)\land
  T_A(F)>p(L(F))\land
  |C_F|_{\rm gates}\le n\land
  \Pr[V(F,Z)=1]=1].
$$

Both the exact count and the strict inequality are proved for arbitrary polynomial coefficient and exponent, not extrapolated from timing samples. Consequently this particular recursive construction cannot furnish a global polynomial certificate under the original `UniformGenerator` definition. The family itself has a separate immediate structural witness (all variables true), represented by the existing basis-circuit constructor; therefore the diagonal is emphatically not a lower bound for every possible generator.

The same terminal theorem applies the already-proved conditional measured-protocol inclusion. With the two original model-translation propositions explicitly supplied:

$$
(\mathrm{UniformCookLevin}\land\mathrm{UniformMeasuredCompilation}\land\mathcal H_{\mathrm{poly}})
\Longrightarrow \mathrm{NP}\cup\mathrm{coNP}\subseteq\mathrm{BQP}.
$$

There is no proof here of universal $\mathcal H_{\mathrm{poly}}$, its negation, $P=NP$, $P\ne NP$, $NP=BQP$, or their negations. The diagonal quantifies over polynomial budgets for the specified recursive algorithm, not over all algorithms. The finite-transducer uniformity obligation cannot be inferred solely from exact circuit preparation.

## Verification

- A single new Lean source file, containing 21 named theorems.
- Lean 4.19.0 clean object recompilation, byte-identical.
- Independent trust-zero kernel recheck. No admitted proofs or nonstandard axioms.
- Six native recursive tests with exact leaf counts 2, 4, 8, 16, 256, 1,024, repeated packets byte-identical.
- Seven CaDiCaL 2.1.2 SAT checks; original native reversible and tableau paths execute the direct structural witness for all seven.
- Four Lean evaluator results match the native leaf counts and exact circuit success.
- The wide 2,048-position case executes only the direct structural witness; its recursive leaf count is a mathematical result, not an executed enumeration.

## Reproduce

Extract alongside the previous release directories. The existing 2.6.6 formal dependencies and original 2.6.3 Studio runtime are required; they are not duplicated in this terminal addendum.

```sh
LEAN=/absolute/path/to/lean ./tests/recheck.sh /absolute/path/to/Quantum_AXIOM_Hpoly_2.6.6_Resolution_Closure
python3 tests/qualify.py --resolution /path/to/Quantum_AXIOM_Hpoly_2.6.6_Resolution_Closure --base /path/to/Quantum_AXIOM_Hpoly_Publication_2.6.3 --output /tmp/diagonal-native
```

The new compiled object, actual packets, circuits, native readouts, forward/inverse traces, independent SAT records, and kernel logs are included.
