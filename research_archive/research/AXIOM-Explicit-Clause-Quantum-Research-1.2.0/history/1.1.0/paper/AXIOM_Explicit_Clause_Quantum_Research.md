# Explicit-Clause Quantum Decision for 3-CNF
## Reversible Predicates, Restricted Results, and an Open Circuit Conjecture
Alexandru Moraru · Quantum AXIOM / QFabric · Open research release 1.1.0 · 29 November 2026

**Status: OPEN.** Neither NP ⊆ BQP nor its negation is established. The inclusion coNP ⊆ BQP is equivalent in the standard bounded-error model. This work proves concrete local constructions and a conditional implication, not the unresolved global claim. No diagonalization is used.

### Abstract
We study explicit classical 3-CNF through a reversible violation count, an exact affine subclass, and ideal quantum interference. A polynomial-size phase predicate by itself is insufficient for polynomial-time decision. We isolate that gap and specify a fixed finite-angle clause–mixer circuit family. We prove uniform polynomial realization and exact one-sided rejection after classical witness checking. A uniform inverse-polynomial satisfying mass would yield a bounded-error polynomial-time decider. That scheduling conjecture is unresolved. Actual native AXIOM/QFabric/CAELUM sources, original component Lean proofs, archived results and negative cases accompany the paper for independent research.

# 1. Model and target
An input F is an explicit 3-CNF of length L, with m clauses and n distinct used variable identifiers. Densely relabel in polynomial time. Repeated literals and tautologies are permitted; shorter clauses can be padded by repetition. Handle the empty conjunction directly. The target is one uniform algorithm that generates ideal quantum circuits with polynomial preprocessing, gate, workspace and readout cost, accepting all SAT inputs with probability ≥ 2/3 and all UNSAT inputs with probability ≤ 1/3. A fixed implementation's width cap is not an asymptotic bound.

**Theorem 1 (one objective).** NP ⊆ BQP if and only if coNP ⊆ BQP. A uniform bounded-error polynomial-time decider for 3-SAT suffices for both.

**Proof.** Flipping the final classical bit changes acceptance p to 1−p, interchanging the bounded-error inequalities. BQP is closed under complement. If NP ⊆ BQP, the complement of each coNP language is in BQP, and so is the language; the converse is symmetric. The last assertion is standard polynomial-time many-one completeness of 3-SAT. The archived Decision.lean checks arithmetic components, not the full class theorem.

# 2. Exact local mathematics
For an assignment x∈{0,1}ⁿ let a,b,c be the evaluated clause literals. Define:
$$e_C(x) = (1−a)(1−b)(1−c),     E_F(x) = Σ_{C∈F} e_C(x).$$

**Lemma 2 (semantics).** 0≤E_F(x)≤m and E_F(x)=0 exactly when x satisfies F.

**Proof.** Each product is 1 precisely for a violated clause and 0 otherwise. The nonnegative sum vanishes exactly when all clauses hold. A supplied assignment can be checked in O(m) literal accesses; this does not discover the assignment.

**Theorem 3 (reversible phase predicate).** For m≥1, a uniformly generated ideal circuit with O(m log²(m+1)) gates and n+O(log(m+1)) qubits maps |x⟩|0…0⟩ to (−1)^[E_F(x)=0] |x⟩|0…0⟩.

**Proof.** Let k=⌈log₂(m+1)⌉, so 2ᵏ>m. Reversibly compute a clause violation flag in constant gates, simplify repeated literals and skip tautologies. Controlled by the flag, increment a k-bit counter from the highest bit downward: bit j flips exactly if the flag and every original lower bit are 1. An O(j+1) conjunction ladder with clean work realizes that control; the complete increment costs O(k²) gates and O(k) reusable work bits. Uncompute the flag. Iterate clauses. The counter cannot wrap by Lemma 2. Apply phase −1 precisely on zero, then reverse all counter computations, leaving work zero. A three-controlled operation costs a constant number of Toffoli gates; a conjunction ladder for zero-phase marking costs O(k). The generation reads the explicit formula. This constructs the predicate, not a complete search.

**Theorem 4 (restricted affine decision).** Recognized complete XOR blocks on distinct triples admit deterministic polynomial-time SAT/UNSAT decision with polynomial-size checkable receipts.

**Proof.** Each block of four clauses over one triple forbids four distinct assignments. Check that these are one parity class, and convert the block to a GF(2) equation. Apply Gaussian elimination with provenance coefficients on original rows. A row 0=1 yields an UNSAT certificate whose selected original rows cancel variables and have RHS XOR 1. Otherwise choose free coordinates, back-substitute, and check every original clause. Recognition, elimination and receipts are polynomial in explicit input length.

**Theorem 5 (no affine OR projection).** No affine system over GF(2), even with auxiliary bits, projects existentially onto exactly the three-bit OR relation.

**Proof.** If Au=Av=Aw=b then A(u⊕v⊕w)=b. Existential projection preserves ternary-XOR closure by adding witnesses. But 100, 010 and 110 satisfy OR and their XOR 000 does not. Contradiction. This excludes direct affine relation preservation only; it is not a lower bound against all nonlinear reductions or general quantum algorithms.

# 3. Why a phase predicate is not a decider
With N=2ⁿ and s satisfying assignments, apply the uniform Hadamard preparation, the zero-energy phase predicate, and another Hadamard layer. The amplitude of output y is:
$$A(y) = N⁻¹ Σ_x (−1)^([E_F(x)=0]+x·y),     A(0)=(N−2s)/N.$$

**Theorem 6 (specific readout).** The nonzero-output probability is p=4s(N−s)/N². For s=1, p≤4/N, so accepting after any nonzero reading in T repetitions succeeds with probability at most 4T/N, requiring T≥N/6 for success 2/3.

**Proof.** The Hadamard entries multiply to the stated amplitude. Unitarity makes nonzero probability one minus |A(0)|². Substitute s=1 and use the union bound. The all-marked and zero-marked cases are indistinguishable by this readout because a global phase is unobservable. A forced guard variable avoids that degeneracy but not the one-witness bound.

A standard opaque unique-mark query hybrid argument gives Ω(√N) queries; the complete argument is preserved in the archived monograph T5. It assumes the marking function is accessible only as an oracle. An explicit 3-CNF solver has more information, so this is not a lower bound on general BQP decision for explicit formulas.

# 4. A concrete explicit-clause circuit family
Define Z_F|x⟩=E_F(x)|x⟩ and B=Σ_i X_i, where X_i is Pauli X on qubit i. Let Θ={jπ/8: j=0,…,15}. For σ=((γ₁,β₁),…,(γₚ,βₚ))∈(Θ²)ᵖ, layer 1 acts first:
$$|ψ_F,σ⟩ = [∏_{j=p}^1 exp(−iβⱼB) exp(−iγⱼZ_F)] H^⊗n |0ⁿ⟩.$$
$$W(F,σ) = Σ_{x:E_F(x)=0} |⟨x|ψ_F,σ⟩|².$$

The data-register measurement produces a classical candidate; an exact clause check accepts only a satisfying assignment. W is satisfying mass, not a nonzero-Walsh-output statistic.

**Theorem 8 (uniform realization and one-sided soundness).** Given F and a length-p schedule, this state is exactly realizable up to global phase by a uniform circuit of O(n+p(n+m)) elementary gates and n+O(1) clean-work qubits, over one fixed finite universal set. Exact witness checking rejects every UNSAT formula with probability one and accepts a SAT formula with probability W(F,σ).

**Proof.** Write Z_F=Σ_C Z_C, each term diagonal with eigenvalue e_C(x). The terms commute, so:
$$exp(−iγZ_F)=∏_{C∈F} exp(−iγZ_C).$$
Compute a clause violation flag, apply diag(1,exp(−iγ)) to the flag, and uncompute it. At most three distinct literals require constant-size reversible logic and a constant number of reusable clean bits. A tautology contributes identity. Every γ is in a finite fixed set. Thus each clause phase layer costs O(m) and returns work to zero.

The Pauli X terms act on distinct qubits, so the mixer factors:
$$exp(−iβB)= ⊗_i exp(−iβX_i).$$
$$exp(−iβX)=exp(−iβ) H diag(1,exp(2iβ)) H.$$
Again the phase gates form a finite fixed alphabet. A gate set containing those phases, H, X, CNOT and Toffoli is input-independent and universal because it includes H, T and CNOT. Each mixer costs O(n). Including state preparation proves the gate bound. All gates are generated from explicit clauses and schedule with polynomial overhead. Measuring and checking gives exactly the summed satisfying mass; there is no accepting assignment on UNSAT.

# 5. Open conjecture and conditional implication
**Open Conjecture OQ-1.** There exist a deterministic uniform classical polynomial-time generator G and fixed polynomials P,Q with Q(L)≥1, such that for every valid nontrivial 3-CNF F of length L, σ_F=G(F) belongs to (Θ²)ᵖ_F with p_F≤P(L), and:
$$F∈SAT ⇒ W(F,σ_F)≥1/Q(L).$$

The generator and bounds must be explicit and proved for all inputs, including adversarial unique-witness cases. G may not receive a satisfying witness as advice or assume a SAT decider. No such generator or global lower bound is supplied here.

**Theorem 9 (conditional implication).** If OQ-1 holds, NP ⊆ BQP and coNP ⊆ BQP.

**Proof.** Generate σ_F uniformly. Independently prepare and measure the circuit R=⌈Q(L) ln 3⌉ times, checking every candidate and accepting if any check passes. For UNSAT the acceptance probability is zero. For SAT,
$$Pr[failure] = (1−W)^R ≤ exp(−RW) ≤ 1/3.$$
By Theorem 8 the per-shot gate cost is polynomial; R and preprocessing are polynomial. 3-SAT is therefore in BQP, and Theorem 1 yields both inclusions.

This is a restricted sufficient research route, not an equivalence theorem or an unconditional solution. It specifies the exact family and missing guarantee, rather than defining an unspecified successful decider and claiming victory. Other explicit-structure quantum circuits are welcome. A failed schedule does not refute the entire conjecture.

# 6. Open obligations and contribution protocol
- Construct a uniform polynomial-time G with finite angle encoding and a polynomial depth bound.
- Prove a satisfying-mass lower bound for every SAT formula, particularly unique-witness, sparse, dense and non-affine cases.
- Report rigorous counterexamples to individual candidate generators. Refuting OQ-1 itself requires ruling out all allowable G, P and Q.
- Account for all preprocessing, gate generation, workspace, output and precision when extending the fixed angle model.
- Supply ordinary mathematical proof and distinguish mechanized verification of components from the full class claim. No new Lean verification is claimed here.

# 7. Archived research evidence and boundaries
The preserved 1.0.0 tree contains actual original sources, native x86-64 binaries, tests, logs, formal Lean sources and compiled artifacts. It includes R3, AXIOM SAT3/HIL, CAELUM–AXIOM XOR and a QFabric 0.2.1 source profile. The archived reports document 4 Lean modules with 26 declarations audited, 12/12 finite phase-circuit checks and 202/202 independent parity certificate/model checks. The HIL and Q30 executors are native digital computational artifacts, not physical quantum hardware. The 2,048-site tableau is a distinct supported profile. The original bounded general SAT3 engine may return UNKNOWN; finite measurements are not asymptotic proofs. The new clause–mixer family is a mathematical specification, not claimed to be implemented or globally qualified in the original executors.

No new experimental execution or mechanized check is asserted for this release. See the preserved RESEARCH_MONOGRAPH.md, OPEN_OBLIGATIONS.md, EVIDENCE_AND_PROVENANCE.md, ORIGINAL_ARCHIVE_IDENTITIES.json and actual proof/evidence folders. No external literature search was performed. Standard Boolean, affine, circuit, closure and query arguments are not claimed as novel. Complete the literature review and redistribution/license review before formal publication.

# Conclusion
We invite constructive proofs, follow-up mathematics, independent formalization and counterexamples. The local theorems are separated from the global conjecture. NP ⊆ BQP, coNP ⊆ BQP, their negations, and P versus NP remain open in this release.
