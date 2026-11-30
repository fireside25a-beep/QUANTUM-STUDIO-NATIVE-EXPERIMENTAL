# Constructive recursive witness generation and certified resource closure

## 1. Problem and inherited results

For an explicit 3-CNF F, the earlier development defines its exact verifier, the uniform generator hypothesis, independent amplification and the conditional class inclusion. The three requested connections are already closed as Lean theorems: failure_product and independent_amplification; verifyBits_sound and amplified_cnf; and the class-level declarations in Complexity.lean and ConditionalClosure.lean.

This addendum constructs a concrete recursive generator rather than assuming a success probability. No axiom asserts the existence of a universal polynomial-time machine.

## 2. Construction

For each clause, keep its first positive literal occurrence and mark every other positive occurrence. Sort and deduplicate the union of all marked variable indices, obtaining \(B(F)\).

For a valuation \(b:B(F)\to\{0,1\}\), append unit clauses fixing those variables. Remove any clause satisfied by a marked true positive literal. Remove all other marked positive occurrences. Negative literals are retained, including marked negatives whose values are enforced by the units. Each remaining clause has at most one positive occurrence. The residual is Horn and its least fixed point is computed by the existing forward-chaining procedure.

The exact equivalence, proved in residual_equivalence, is
\[
\mathrm{HornModel}(a,H(F,b))
\iff a|_{B(F)}=b\ \land\ V(F,a)=1.
\]
The theorem covers repeated literals, tautologies, empty formulas and empty clauses without restrictions on separator width.

False-first recursion visits branch assignments in lexicographic order, returning on the first satisfying leaf. By induction on the remaining branch list, search_sound and search_complete show that no output is spurious and no satisfying formula is lost. generate_iff proves total exact correctness for every explicit input.

## 3. Positive-unit pruning

A marked bit is certified forced precisely when a positive singleton clause occurs. forcedUnit_sound proves it equals one in every model. Remove these bits from the recursion list and set them initially true. The residual still fixes every originally marked bit. No heuristic assignment is made.

The free backdoor is \(B_0(F)=B(F)\setminus\{i:(x_i)\in F\}\). generatePruned is proved sound and complete in pruned_correct. The adverse family \(\bigwedge_{i=1}^{k}(x_0\lor x_i)\land(x_i)\) has k marked variables but no free marked variables. The original algorithm visits exactly \(2^k\) leaves; the optimized algorithm visits one. Both are kernel-checked theorems for arbitrary k.

## 4. Circuit, amplification, and cost

Apply X once to each bit reported as one by the search. basis_single_ticket_any proves that this circuit has one normalized Born ticket on every input, including the zero assignment used for UNSAT. pruned_total_circuit_contract proves

\[
|C_F|_{\rm gates}\le n,\qquad
\Pr[V(F,Z)=1]=
\begin{cases}
1,&F\text{ satisfiable},\\
0,&F\text{ unsatisfiable}.
\end{cases}
\]

The native recursive generator actually computes the witness before emitting the circuit.

Write \(L=|\operatorname{enc}F|\), \(k=|B_0(F)|\), and v for the actual visited leaf count. The recurrence proves \(1\le v\le2^k\). The residual contains at most \(m+|B(F)|\) rules and the instrumented solver visits at most \(n+1\) sweeps. Explicit logical charges include residual construction, clearing arrays, counter advancement and rule visits. The per-leaf charge is bounded by \(128(L+1)^2\). Quadratic setup is charged separately. The packed implementation model uses indexed memory and fixed-length records; the charges are logical resource counts, not CPU cycles or the Lean interpreter's elapsed time.

prunedCompleteWork includes generation, two preparations (q=1), and the exact verifier's established work majorant \(6(L+1)^2\). Lean proves

\[
T(F)\le192\,2^k(L+1)^2.
\]

The central theorem recursive_generator_final combines valid/normalized/readout circuit contract, exact one-shot success, the prior 2q-copy amplification inequality, and zero false positives. For fixed d with \(2^k\le(L+1)^d\), it establishes the full protocol budget \(192(L+1)^{d+2}\). This is constructive on that input class; it is not an inhabitant of the original UniformGenerator finite-machine structure for all inputs. A machine-encoding translation and general polynomial generation bound cannot follow merely from a logical work charge.

## 5. Universal-resource audit

Consider the satisfiable family without positive singleton clauses

\[
F_k=\bigwedge_{i=1}^{k}
 (x_0\lor x_i)\land(\neg x_0\lor x_i).
\]

It has k+1 variables, 2k clauses, and encoded length at most \(32(k+2)^2\). Every marked variable must be true in every model. It remains free under positive-singleton pruning. False-first enumeration therefore visits exactly \(2^k\) leaves including the final SAT leaf. Lean proves nonunit_pruned_exact_leaves, nonunit_outgrows_any_polynomial, and the stronger coefficient-aware no_pruned_leaf_polynomial:

\[
\neg\exists p\text{ polynomial}\ \forall F\text{ SAT},
\quad v_{\rm pruned}(F)\le p(|\operatorname{enc}F|).
\]

This concerns the specified recursive fallback only, not all algorithms, preprocessing, or the original Studio's alternative routes. The baseline is independently refuted by no_uniform_leaf_polynomial. These are exact proofs, not conclusions from benchmark slopes.

A universal witness generator still requires a method with a polynomial generation bound on every explicit input while preserving circuit size and success probability. A small output circuit does not imply a polynomial-time procedure for producing it. The conditional result \(\mathcal H_{\rm poly}\Rightarrow\mathrm{NP}\cup\mathrm{coNP}\subseteq\mathrm{BQP}\) remains as in 2.6.4, including its stated original-model formal translation premises.

## 6. Qualification

The native ABI walks a binary counter over free marked bits, matching false-first branch order. It constructs Horn residuals and runs the original forward-chaining semantics in freestanding ANF64. Independent signed-clause construction, scalar Horn sweeps, original Horn executable checks, exhaustive truth tables and CaDiCaL/CakeLPR qualification agree. The compiled Lean evaluator matched the native cardinalities, witnesses and visited-leaf counts for both modes on all 170 small cases. Wide tests use the original tableau and reversible execution paths; actual Studio fallback also reached the original AXQIR/QVU path.

All 26 compiled Lean artifacts and the native executable reproduce byte-for-byte from clean compilation. The final trust-zero kernel audit checks the central theorem and exact counterexamples. No custom axioms or admitted theorems are used.
