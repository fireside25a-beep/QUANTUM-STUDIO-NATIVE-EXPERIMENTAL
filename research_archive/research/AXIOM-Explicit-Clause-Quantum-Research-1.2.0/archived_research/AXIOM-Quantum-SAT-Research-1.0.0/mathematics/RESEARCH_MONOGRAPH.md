# Quantum AXIOM: reversible 3-CNF, affine certificates and the bounded-error decision gap
**Open research checkpoint · 1.0.0 · 2026-11-28**  
**Prepared for Alexandru Moraru**

## Abstract

We investigate whether the available native AXIOM/QFabric mechanisms suggest a uniform quantum polynomial-time decision algorithm for classical 3-SAT. We give a reversible violation-counter oracle with polynomial circuit size, isolate an exact polynomial-time affine subclass with independently checkable SAT and UNSAT certificates, and derive the exact interference probability of a specific global-phase readout. We give a black-box query lower bound for that oracle interface and prove an obstruction to representing arbitrary OR constraints by existential projection of affine equations. Native x86-64 Q30 execution, Lean kernel checks, independent numerical implementations, SAT-model validation, and LRAT/RUP proof checking qualify these results at their respective scopes. **Neither NP ⊆ BQP nor its negation is established.** This checkpoint deliberately remains open for mathematical research.

## 1. Model and quantifiers

A valid input is a finite explicit 3-CNF formula F with n Boolean variables and m clauses. Repeated literals and tautological clauses are permitted. L denotes the length of the explicit input encoding, including variable indices. A decision algorithm must be uniform: one effective procedure, polynomial in L, generates the circuits or executes the computation. Every valid input must satisfy the resource bound. The two-sided bounded-error convention is acceptance probability at least 2/3 on YES and at most 1/3 on NO. All input preparation, circuit generation, gates, workspace and readout costs must be accounted for. A fixed maximum width or work budget is not an asymptotic bound for arbitrary inputs.

The quantum statements use ideal finite quantum circuits over a fixed universal gate set, not an assumption that the archived native x86-64 digital executors implement a physical QPU. The archived Q30 executor is a finite-precision dense state-vector execution path. QFabric's separate 2,048-site tableau test has a different supported instruction profile; it cannot be substituted for the full arbitrary non-Clifford search. CPU entropy and reversible journals do not establish a quantum complexity-class inclusion.

## 2. Exact clause semantics (L1)

Let x_i ∈ {0,1}. A positive literal evaluates to x_i, a negative literal to 1-x_i. For an evaluated clause C with bits a,b,c, define

    e_C(x) = (1-a)(1-b)(1-c),
    E_F(x) = Σ_C e_C(x).

**Lemma 1.** E_F(x) is an integer in [0,m], and E_F(x)=0 if and only if all clauses hold.

**Proof.** Each factor is 0 or 1. A triple product is 1 precisely when all its literals are false, and 0 otherwise. The sum is nonnegative and equals zero exactly when every summand equals zero. This remains valid for duplicate literals and tautologies. ∎

**Corollary.** F is SAT iff there exists x with E_F(x)=0. The numerical evaluation of E_F at one *supplied* assignment costs O(m) literal accesses; the existential quantifier is a separate computational task.

Lean: BooleanCNF.lean, clauseEnergy_zero, energy_zero_iff, energy_le_length, exactSatEquivalence. This is an actual semantic correspondence, not a global minimization theorem.

## 3. Reversible counter oracle (T1)

**Theorem 1.** For m≥1 there is a uniform reversible circuit implementing

    |x⟩|0...0⟩  ↦  (-1)^[E_F(x)=0] |x⟩|0...0⟩

with O(m log²(m+1)) gates and O(n+log(m+1)) qubits, over a fixed universal gate set containing H, T, T†, X and CNOT (or Toffoli as a constant-size derived gate).

**Proof.** Choose k=ceil(log₂(m+1)), so 2^k>m. Allocate k zero counter bits, a violation flag and O(k) clean temporary bits. For each clause, compute its violation bit reversibly in the flag. Negate positive literal wires for the duration of the computation; use a controlled X for one distinct literal, a Toffoli for two, and a three-controlled X with a clean intermediate for three. Eliminate repeated literals and skip tautological clauses by inspection. Undo temporary literal negations. The 3-controlled gate uses a constant number of Toffolis.

Conditioned on the flag, increment the k-bit counter modulo 2^k, from most significant bit to least significant bit: target bit j is flipped exactly when the flag and every lower bit of the original counter are 1. A multi-controlled X on j+1 controls uses O(j+1) Toffolis and O(k) reusable clean bits by computing and uncomputing a conjunction ladder. Total O(k²) gates per increment. Undo the flag computation. By Lemma 1 no overflow occurs: the counter stores E_F(x). Apply a phase of -1 precisely to the all-zero counter (invert all counter bits, apply a multi-controlled Z, invert again). Reverse the full preceding computation, leaving all counter and work bits zero. Linearity extends the map from basis assignments to arbitrary superpositions. All steps are generated from the explicit clause list in polynomial time. ∎

For m=0, a known all-true formula is trivial; the constant phase is a global sign. The new generator emits AXQIR source and the preserved native compiler emits QVB packets. It uses a proved tighter counter bound on paired examples only: the first seven/eight clauses forbid distinct 3-bit rows, so at most one of those clauses is violated; the remaining n-3 repeated-literal clauses contribute at most n-3, giving n-2. Other new examples use the conservative bound m.

The mathematical construction is not a proof that R3 has unbounded width or gate count: R3's actual compiler caps circuit resources. The physical circuit model used in this theorem allows arbitrary polynomial input lengths.

Lean: noCounterWrap, countUncompute, bitvectorComputeUncompute, correctedViolationOR check semantic/arithmetic components. The entire gate compiler, arbitrary-size unitaries and complexity accounting are proved here in ordinary mathematics, NOT fully formalized in Lean. Measured native gates and actual Q30 amplitudes are qualified separately.

## 4. Affine certificates: complete restricted algorithm (T2)

For distinct variables a,b,c, the equation a⊕b⊕c=t forbids exactly four rows of the 3-bit truth table. Each forbidden row corresponds to exactly one 3-CNF clause false there. Encoding all four rows yields a 3-CNF block equivalent to the XOR equation. Both parities are checked in Lean.

**Theorem 2.** A formula consisting exclusively of recognizable complete XOR blocks has a polynomial-time complete SAT/UNSAT decision algorithm with polynomial-size proof receipts.

**Proof.** Check that every block consists of four clauses over the same three distinct variable identifiers, with distinct forbidden assignments exactly one parity class. Convert to a system A x=b over GF(2) with q=m/4 equations. Gaussian elimination uses invertible row additions, maintaining the combination of original rows that yields each current row. If inconsistent, elimination produces row 0=1. The provenance vector selects original rows whose XOR cancels every variable and whose RHS XOR is one. A claimed model would imply 0=1, impossible. Conversely, a consistent row-echelon system has a solution, e.g. choose free coordinates zero, back-substitute, and verify all original clauses. Elimination needs at most n pivot eliminations per input row. Word-packed rows and provenance give an upper bound O(q n (ceil(n/w)+ceil(q/w))+n²+m), with word width w and polynomial memory. If using bit complexity, count each word operation by its bit work. This is polynomial in explicit input size with n understood as the number of represented variable indices (relabel used variables densely if necessary). The checker uses the original variables/clauses, not the solver's claimed result. ∎

The included original hybrid flow uses a deterministic C11 GF(2) adapter around the actual CAELUM library, plus the original AXIOM ANF64 QVM journal and general fallback. It is not a new all-ANF64 parity solver or a physical-qubit computation. The original general AXIOM SAT3 code uses bounded WalkSAT and DPLL; it can return UNKNOWN. A bounded runtime with a third outcome is not a complete decider.

Lean: Parity.lean, evenEncoding, oddEncoding, certificateEquality, parityCertificateUnsat. These verify the local encoding and inference rule, not the full C implementation. The fresh independent historical reruns verify 100 SAT and 100 UNSAT receipts and both 2,046-variable cases.

## 5. No affine projection of ordinary OR (T3)

**Theorem 3.** There is no affine linear system over GF(2), even with arbitrary auxiliary bits, whose existential projection onto three designated bits is exactly the satisfying relation of (a∨b∨c).

**Proof.** Every solution set to linear equations over GF(2) is closed under ternary addition: if Au=Av=Aw=b then A(u⊕v⊕w)=b⊕b⊕b=b. Projection preserves this closure because witnesses for u,v,w can be added. But 100,010,110 all satisfy OR, while their XOR is 000, which does not. Contradiction. ∎

The result rules out exact direct affine *relation preservation*, not arbitrary satisfiability-preserving nonlinear reductions, non-Clifford quantum circuits, or all efficient SAT algorithms. In particular it is not a proof of P≠NP nor NP⊄BQP. Lean formalizes the abstract projection lemma and the OR counterexample (projectedClosed, orNotAffine, noAffineProjection).

## 6. Exact phase readout (T4)

Put N=2^n and s=#{x:F(x)=1}. Let D_F multiply a satisfying basis assignment by -1 and any other by +1. From |0^n⟩, apply H^⊗n, D_F, H^⊗n. The amplitude of y is

    A(y) = (1/N) Σ_x (-1)^[F(x)=1] (-1)^(x·y).

This follows by multiplying the two Hadamard matrix entries; dot product is mod 2. At y=0, A(0)=(N-2s)/N. As all maps are unitary, probability sums to one.

**Theorem 4.** The probability of any nonzero readout is exactly

    p = 1 - (N-2s)²/N² = 4s(N-s)/N².

In the unique-solution case s=1, p=4(N-1)/N²≤4/N. For s=0 or s=N the output is zero with probability one, because a global phase cannot be observed. A guard variable forced true, F'(x,z)=F(x)∧z, preserves SAT, doubles N and keeps s unchanged, ensuring the density s/N≤1/2. A 3-CNF unit clause can be represented with repeated literals (z∨z∨z); in an exactly-distinct-variable convention use a constant-size equivalent gadget.

If we repeat the unique-solution circuit T times and accept when any shot is nonzero, the union bound gives success ≤4T/N. Thus reaching success ≥2/3 requires T≥N/6. This is a lower bound for this specific readout/repetition procedure, not all algorithms. A nonzero outcome is not necessarily a satisfying assignment; the experiment measures a decision signal only. Q30 residual leakage on an UNSAT circuit is numeric noise, not evidence of a solution.

Lean: phaseGapIdentity, uniqueSignalNumerator, necessaryRepetitionBound. The algebraic identities and integer consequence are kernel-checked. The Hilbert-space argument and union bound are ordinary mathematical proofs here.

## 7. Black-box access obstruction (T5)

**Theorem 5.** In the oracle-only query model, distinguishing an all-zero marking function from an unknown unique marked element of an N-element domain with bounded error requires Ω(√N) phase-oracle calls.

**Proof.** Model any algorithm making T queries as unitary inter-query operations with an arbitrary work register and a final measurement, purifying any intermediate measurements and randomness. The null oracle is I; the one-mark oracle for x is O_x=I-2P_x, where P_x projects onto the query address x (and is identity on work). Let |ψ_j^0⟩ be the normalized state before the jth null-oracle call. A telescoping hybrid replaces the T queries one at a time, with each difference evaluated on the null prefix and with the rest unitary. Thus

    ‖ψ_T^x-ψ_T^0‖ ≤ 2 Σ_{j=1}^T ‖P_x ψ_j^0‖.

By Cauchy-Schwarz and the orthogonal decomposition Σ_x P_x=I,

    Σ_x ‖ψ_T^x-ψ_T^0‖²
        ≤ 4T Σ_j Σ_x ‖P_x ψ_j^0‖²
        = 4T².

A bounded-error decision must differ in acceptance probability by at least 1/3 between each one-mark oracle and the null oracle. For normalized pure states and any binary measurement, the probability difference is at most their trace distance, which is at most their Hilbert-space norm distance (alternatively bound directly by expanding the two quadratic forms with operator norm at most one, giving an extra factor two and the same asymptotic order). Hence for each x, norm distance ≥1/3. Summing gives N/9≤4T², or T≥√N/6. Even the elementary factor-two estimate proves T≥√N/12. ∎

This proof is **only** for a hidden oracle with no access to the structure of its marking function. In 3-SAT the formula is explicitly given; the algorithm may use its structure, so this theorem does NOT prove an unconditional lower bound for BQP on 3-SAT. It identifies precisely why an oracle-only replacement cannot settle the research question. This is a standard hybrid argument, not a new general lower-bound discovery.

## 8. One objective, not two (T6)

**Theorem 6.** NP⊆BQP iff coNP⊆BQP, under the standard bounded-error quantum decision model.

**Proof.** If L is decided with error at most 1/3, invert only the classical output bit. On inputs in its complement, acceptance becomes 1-p≥2/3; outside, it is ≤1/3. The overhead is constant and uniform. Hence BQP is closed under complement. For any A∈coNP, the complement of A belongs to NP; if all NP languages belong to BQP then both A and its complement belong to BQP. The converse swaps NP and coNP. ∎

It suffices to decide 3-SAT uniformly with bounded error in polynomial time: every NP language reduces to 3-SAT by a uniform polynomial-time many-one reduction, and closure under complement gives the coNP inclusion. The complement acceptance arithmetic is Lean-checked; the class definition, uniform circuit interpretation and standard NP-completeness theorem are not a new mechanized complexity library.

## 9. A precise avenue still open (O1)

The proven restricted route removes an affine rank r from n variables. If consistent, the affine system admits a parameterization by d=n-r free bits. Substitute this parameterization into the remaining OR constraints, evaluate them reversibly and search the 2^d residual assignments. With standard amplitude amplification/search, gate cost scales as poly(L)·O(2^(d/2)) for the decision problem, including handling an unknown number of marked states with bounded-error search. This is conditional on actual efficient conversion and correct residual evaluation.

If one could **uniformly** bound d≤C log₂ L for all F while preserving existence, classical enumeration would already be polynomial, implying P=NP. The archived critical instance, n=200 and m=852, carries no complete XOR block under the tested complete-block extraction, so this technique leaves d=200. The stronger universal claim is not supplied by these results.

A specifically quantum avenue is to exploit explicit formula structure beyond the phase black box, enabling a bounded-error decision without requiring logarithmic classical residual dimension. The desired result is not assumed as a lemma. The following independent obligations remain:
1. Define a uniform algorithm on every valid 3-CNF, with explicit gate generation.
2. Prove completeness: SAT implies acceptance ≥2/3, including adversarial one-witness cases.
3. Prove soundness: UNSAT implies acceptance ≤1/3, including hard contradictions without local certificates.
4. Prove a single polynomial gate/input/readout/workspace bound for every input, including the non-Clifford path, precision, ancilla cleanup and repeated measurements.
5. Provide independent verification of the candidate construction (not only empirical finite samples).

No tautological assumption that a polynomial SAT decider already exists is used as evidence. The conditional residual lemma and the research target are clearly labeled; no conclusion is inferred from them unless the missing construction and bounds are proved.

## 10. Conclusion and release status

The independent native observations support the implemented finite circuits; the exact lemmas explain their success and their limits. The project supplies reproducible source, checked statements, formal audit receipts and counterexamples for further investigation. The central inclusion remains **OPEN**. None of the results claim NP⊆BQP, NP⊄BQP, coNP⊆BQP, coNP⊄BQP, P=NP or P≠NP.
