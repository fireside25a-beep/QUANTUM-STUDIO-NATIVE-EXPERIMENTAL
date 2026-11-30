# Uniform polynomial witness generation: conditional theorem and end-to-end resource proof

## 1. Statement

Let $F$ range over every explicitly represented 3-CNF, including arbitrary nonaffine formulas and unbounded separator width. Let $L=|\operatorname{enc}(F)|$. Define $V(F,z)$ to accept precisely when the bit vector $z$ has the required width and satisfies every clause.

Assume $\mathcal H_{\mathrm{poly}}$: there are a deterministic, polynomial-time uniform generator $G$, positive polynomials $A,S,q$, and a fixed finite quantum gate set, such that, for every explicitly encoded formula, $G$ emits a valid circuit of size at most $S(L)$ in time at most $A(L)$; if $F$ is satisfiable, then the probability that a measured output passes $V$ is at least $1/q(L)$. The model used in Lean represents exact Born probabilities with finite weighted tickets. These tickets are denotational; no algorithm enumerates them.

**Theorem (conditional inclusion).**
$$
\mathcal H_{\mathrm{poly}}\Longrightarrow
\mathrm{NP}\cup\mathrm{coNP}\subseteq\mathrm{BQP}.
$$

**Proof.** Fix a language $K\in\mathrm{NP}$. The polynomial-time Cook–Levin reduction produces an equisatisfiable 3-CNF $F_x$ with encoded length $L\le B(|x|)$, using polynomial time $R(|x|)$. Generate the circuit once. Execute $2q(L)$ fresh independent preparations, validating the measured assignment from each. Accept if and only if at least one candidate passes $V$.

For a yes-instance the failure probability is bounded by
$$
\begin{aligned}
\Pr[\mathrm{all\ fail}]
&\le (1-1/q(L))^{2q(L)} \\
&\le e^{-2}<1/4.
\end{aligned}
$$
The Lean proof uses an exact integer inequality rather than a real-number approximation:
$$
4(q-1)^{2q}\le q^{2q}.
$$
An unsatisfiable formula has no validating assignment, so its acceptance probability is exactly zero. Thus the protocol satisfies the bounded-error threshold (in fact, one-sided error before complementation). Polynomial-time classical control and validation can be compiled into uniform quantum circuits by reversible classical computation and deferred measurement; alternatively one can use the equivalent measured quantum computational model. The work bound below proves polynomial resource closure. Hence $K\in\mathrm{BQP}$. Complementing the final decision preserves two-sided bounded error, so the same argument applies to every $K\in\mathrm{coNP}$. QED.

The proof is conditional on the existence assertion; it neither constructs a universal generator nor proves a collapse involving P, NP, BQP, or QMA without that assertion.

## 2. Three formal links and the full cost

For an outcome multiset $X$, let $g=\#\{z\in X:V(F,z)=1\}$, $b=|X|-g$. A single-preparation hypothesis $qg\ge |X|$ gives $qb\le(q-1)|X|$. Cartesian-product independence yields exactly $b^{2q}$ failure tickets out of $|X|^{2q}$. Thus
$$
4b^{2q}\le |X|^{2q}.
$$
This holds for multiplicities, not just distinct outputs. A strictly positive normalization prevents an empty distribution from giving a vacuous success condition.

Lean locations:

- `Amplification.lean: failure_product` is exported as `AXIOM.Hpoly.failure_product`.
- `independent_amplification`, `amplified_success` prove the exact probability counting bound.
- `verifyBits_sound`, `reject_unsat`, `amplified_cnf` instantiate the predicate with a typed 3-CNF.
- `Complexity.lean` defines the finite-machine uniform generator, circuit semantics, NP, coNP, BQP and Hpoly.
- `full_protocol_resource_bound` includes generation, repeated circuit work and validation.
- `measured_work_bound` additionally includes the reduction time, and composes the polynomials at the original input length.

With $P(L)=6(L+1)^2$ as the explicitly proved verifier majorant, the total logical work is
$$
T(N)\le R(N)+A(L)+2q(L)\,[S(L)+P(L)],\qquad L\le B(N).
$$
A positive-coefficient polynomial majorant is
$$
R(N)+A(B(N))+2q(B(N))\,[S(B(N))+P(B(N))].
$$
The actual Lean definition uses `Polynomial.plus`, `Polynomial.mul`, and `Polynomial.compose`, over the concrete representation $c(N+1)^k$. For $p(t)=c(t+1)^a$, $r(N)=d(N+1)^b$, it proves
$$
p(t)\le c(d+1)^a(N+1)^{ab}\quad\text{when }t\le r(N).
$$
The proof does not count enumeration of an exponential ticket space as polynomial work. The budget is in classical logical operations and circuit resources, not measured CPU cycles.

## 3. Exact Lean public theorem signatures

The following fully proved theorem uses the explicit polynomial-many-one reduction characterization of NP and the measured-program definition of bounded-error quantum computation:

```lean
theorem Hpoly_implies_NPvia3CNF_union_coNPvia3CNF_subset_BQPviaMeasuredProtocol
    (h : Hpoly) :
    ∀ L : Language,
      NPvia3CNF L ∨ coNPvia3CNF L → BQPviaMeasuredProtocol L
```

It constructs a measured program from the reduction and the generator, proves its semantic acceptance thresholds and its global work bound, and derives the coNP case by a proved complement theorem.

The exact statement retaining the original earlier finite machines and single-readout quantum circuits is also compiled:

```lean
theorem Hpoly_implies_NP_union_coNP_subset_BQP
    (cook : UniformCookLevin)
    (compile : UniformMeasuredCompilation) :
    Hpoly → ∀ L : Language, NP L ∨ coNP L → BQP L
```

The two premise types are defined concretely:

```lean
def UniformCookLevin : Prop :=
  ∀ L : Language, NP L → NPvia3CNF L

def UniformMeasuredCompilation : Prop :=
  ∀ L : Language, BQPviaMeasuredProtocol L → BQP L
```

Neither premise is declared as an axiom. The new kernel-checked theorem does not assert inhabitants of these propositions. The standard paper proof uses their mathematical counterparts; the full finite-tape machine-to-circuit and measured-circuit-to-one-output constructions in the original bespoke encodings still need a separate formalization. Therefore the result in the alternative measured-program model is complete, while the transfer to the original Lean definitions is explicitly parameterized. This distinction is essential for an honest proof audit.

## 4. Concrete reduction

A network is a typed topological sequence of Boolean NOT and AND gates. Each new output is a fresh wire, and every operand has an earlier index. A NOT constraint $y=\neg a$ emits
$$
(a\lor y)\land(\neg a\lor\neg y).
$$
An AND constraint $y=a\land b$ emits
$$
(a\lor\neg y)\land(b\lor\neg y)\land
(\neg a\lor\neg b\lor y).
$$
A unit clause requires the network's output to be true. The formal theorem `Tseitin.trace_characterization` proves that satisfying wire valuations are exactly the computed traces. `Tseitin.reduction_correct` establishes both directions of equisatisfiability. Repeated operands are allowed (e.g. $a\land a$); fan-out does not duplicate the network.

With $n$ inputs and $g$ gates, there are $n+g$ wires and at most $3g+1$ clauses. The actual unary-index encoding has length at most $32(n+g+1)^2$, proved in `Tseitin.network_encoding_bound`. This is a formally closed Boolean-network-to-3-CNF reduction, not a claim to have formalized every component of Cook–Levin for the prior Turing-machine model.

## 5. Unconditional class: Horn 3-CNF

The existing constructive Horn solver computes a satisfying assignment by monotone forward chaining or proves contradiction. The number of sweeps is at most $n+1$, proved both by the original termination theorem and now by a cost-instrumented function `Horn.costedSolveFrom`. The instrumented function has exactly the original semantics; its sweep counter is bounded by fuel. With $m$ rules, at most $(n+1)m$ rule visits are charged.

For a satisfiable formula the generator prepares the exact basis state $|a\rangle$ using at most $n$ X gates. Its measured result passes $V$ with probability one. Here $q=1$. Two preparations also accept with probability one, and the UNSAT branch is a sound refusal. The conservative scalar generation charge is
$$
C_G=L+8(n+1)m+4(n+1)+8(m+1).
$$
Lean proves
$$
C_G\le24(L+1)^2,\qquad
C_G+2(|C|+V_{\mathrm{work}}(F))\le48(L+1)^2.
$$
The final theorem is `horn_unconditional_end_to_end`, together with `Horn.directly_counted_generation_bound`. This requires no separator-width bound. It applies to Horn formulas represented as the certified rules; it does not turn Horn completeness into general 3-SAT completeness. The cost is a logical-operation majorant for the algorithm and packed-rule implementation model, not a hardware-instruction or elapsed-time claim.

## 6. Scope of closure

**Closed in Lean:** independent amplification, exact 3-CNF validation, network reduction and encoding bound, polynomial composition, global measured protocol correctness and cost, complement closure, and the unconditional Horn generator with a bounded full protocol. All named proofs have been recompiled from source and rechecked with trust level zero.

**Open:** a universal uniform polynomial-time witness generator for arbitrary satisfiable 3-CNF with inverse-polynomial success, and the two remaining exact original-model formal translation obligations described in Section 3. The first is a major general complexity-theoretic question, not a runtime deficiency or missing finite test.
