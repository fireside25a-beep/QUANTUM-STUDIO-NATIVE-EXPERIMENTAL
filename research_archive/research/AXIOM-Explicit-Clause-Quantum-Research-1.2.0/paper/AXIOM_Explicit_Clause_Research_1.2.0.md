# Explicit-Clause Quantum Decision for 3-CNF
## A finite-angle obstruction and a revised constructive research question
Alexandru Moraru | Quantum AXIOM / QFabric | Research release 1.2.0 | 29 November 2026

**Abstract.** We study uniform quantum decision for explicitly encoded 3-CNF using local reversible clause penalties. We correct a previously proposed finite-angle global cost-and-mixer conjecture by proving an unconditional counterexample to that restricted family. Repetition of every clause sixteen times annihilates every permitted cost phase, leaving the uniform state invariant up to global phase. We then specify a canonical, individually addressed clause-and-variable circuit family, prove polynomial realization and exact witness-checking soundness, and isolate its unresolved uniform satisfying-mass bound. A restricted forced-assignment family admits an exact one-layer construction. Independent finite tests, native recompilation, Lean component proofs, solver certificates, and external certificate checks accompany this work. No general complexity-class inclusion or separation is claimed.

# 1. Model and scope
Let F be an explicit 3-CNF formula of bit length L, n densely relabelled used Boolean variables, and m clauses. Repeated literals/clauses and tautologies are allowed in the original input model. The empty conjunction is handled directly. Define the clause violation bit e_C(x)=(1-a)(1-b)(1-c) for the three literal values, and E_F(x)=Σ_C e_C(x). E_F=0 if and only if F holds. Evaluation on a supplied assignment is not a search algorithm.

The goal is a uniform polynomial-time bounded-error quantum decision algorithm, counting preprocessing, gate synthesis, quantum workspace, repetitions and readout. Ideal finite quantum circuits are the mathematical model. The native x86-64 ANF64/Q30 executor and the separate 2,048-site tableau profile are finite digital computational evidence, not physical qubit hardware or asymptotic proof.

**Theorem 1 (standard implication).** NP ⊆ BQP iff coNP ⊆ BQP; a uniform bounded-error polynomial-time decider for 3-SAT suffices. Proof: complement the measured decision bit, interchanging the two error inequalities; apply polynomial-time many-one completeness of 3-SAT.

# 2. Established local results and boundaries
**Lemma 2.** 0≤E_F(x)≤m and E_F(x)=0 iff every clause holds. Each summand is precisely the violation indicator and is nonnegative.

**Theorem 3.** An exact reversible zero-energy phase predicate uses O(m log²(m+1)) gates and O(log(m+1)) reusable work bits.

**Proof.** Use a k=ceil(log₂(m+1))-bit counter; compute each violation flag, controlled-increment from high to low bits with a conjunction ladder, erase flag; mark counter zero and reverse the computation. No wrap occurs. The primitive is not a complete search.

**Theorem 4 (restricted affine case).** Recognized complete XOR blocks reduce to GF(2) equations, yielding polynomial Gaussian elimination, SAT witnesses and UNSAT row-combination certificates.

The original monograph contains the full construction. A nonzero OR relation is not an existential affine projection: 100, 010 and 110 satisfy OR but their ternary XOR is 000. Affine relations and their projections are ternary-XOR closed. This is not a lower bound on all SAT algorithms.

**Theorem 5 (phase-readout limit).** On N=2ⁿ assignments with s satisfying assignments, a uniform Hadamard preparation, zero-energy phase mark and second Hadamard layer give nonzero-output probability 4s(N−s)/N².

**Proof.** the all-zero amplitude is (N−2s)/N; unitarity gives the complement. For s=1, T repetitions accepting any nonzero outcome succeed with probability at most 4T/N. Opaque-oracle query lower bounds in the archived monograph apply only to the oracle interface.

# 3. Refutation of original OQ-1
Let Θ={jπ/8 : j=0,…,15}, Z_F|x⟩=E_F(x)|x⟩ and B=Σ_i X_i. Version 1.1.0 required a uniform polynomial-time generator selecting layers exp(−iβB) exp(−iγZ_F), γ,β∈Θ, with inverse-polynomial satisfying probability for every explicit SAT formula.

**Theorem 6 (unconditional counterexample to OQ-1).** For every n≥1, construct F_n by repeating each forced-true clause (x_i∨x_i∨x_i) sixteen times. F_n has exactly one satisfying assignment. For any finite schedule of permitted global angles, its satisfying mass is 2⁻ⁿ, regardless of schedule length.

**Proof.** E_Fn(x)=16 Σ_i(1−x_i). For γ=jπ/8, exp(−iγE_Fn(x))=exp(−2πijΣ_i(1−x_i))=1. Every cost layer is identity. The uniform state |+⟩ⁿ is a B-eigenvector with eigenvalue n; every mixer changes only its global phase. The final distribution is exactly uniform. Only the all-ones assignment satisfies the input. Thus W=2⁻ⁿ. L=O(n log(n+1)) under an ordinary explicit binary variable-index encoding, so for every fixed polynomial Q, eventually 2⁻ⁿ<1/Q(L). No schedule generator can satisfy OQ-1 on this family. 

This refutes the stated restricted conjecture, not NP ⊆ BQP. The proof uses neither diagonalization nor a complexity separation. Lean checks the modular phase cancellation and exact flag action; the quantum eigenspace and asymptotic arguments are ordinary mathematics.

# 4. Revised explicit circuit family
Canonicalize F: collapse repeated literals, remove tautological clauses, sort literals and deduplicate identical clauses in polynomial time. Preserve the universe of n used variables for the witness. The resulting list C_1,…,C_k defines diagonal operators Z_C indexed by individual clauses.

A schedule contains p layers, each with g_j∈{0,…,15}^k and b_j∈{0,…,15}^n. Layer j acts as:
$$U_j = [⊗_i exp(−i b_{ji}π X_i/8)] [∏_c exp(−i g_{jc}π Z_{C_c}/8)].$$
Prepare H on all data qubits, apply U_1 through U_p, measure, then check the original F. W(F,σ) is the summed squared amplitude of satisfying assignments.

**Theorem 7 (realization).** For any supplied schedule, the ideal circuit is uniformly realizable with O(n+p(n+k)) gates and n+2 qubits, up to global phase, over a fixed finite universal alphabet.

**Proof.** each clause violation is reversibly computed into f with temporary t (at most three controls). Negative literals need no inversion and positive literals are temporarily negated. Apply P_{−g}=diag(1,exp(−igπ/8)) on f; reverse the flag computation and restore the data wires. Both work bits return to zero. Each clause requires constant gates. Mixer i equals H P_{2b} H up to global phase. H, X, CNOT, Toffoli and P_r for r mod 16 are a universal fixed alphabet. Generating all layers is polynomial in explicit input and schedule length. Exact classical checking rejects UNSAT with certainty and accepts SAT with probability W. 

**Theorem 8 (nontrivial restricted positive construction).** If F consists solely of consistent forced literals, after canonicalization one layer can prepare the unique forced bits exactly. For each constrained variable use cost angle γ=12π/8 and mixer β=2π/8. For an unconstrained bit use β=0.

**Proof.** on a forced-true bit the violation phase gives (i|0⟩+|1⟩)/√2; the mixer (I−iX)/√2 maps it to |1⟩. For a forced-false bit the analogous (|0⟩+i|1⟩)/√2 maps to |0⟩. Tensor factorization prepares all forced bits and leaves free bits uniformly. The exact reference independently tests this family; the scaled denominator arithmetic is not a claim of full quantum formalization. 

# 5. Open question OQ-2
**OPEN CONJECTURE.** Do there exist a deterministic uniform polynomial-time classical generator G and fixed polynomials P,Q, Q(L)≥1, such that for every valid explicit formula F of length L, G(F) emits a schedule of the individually addressed canonical circuit family with p≤P(L), and whenever F is SAT, W(F,G(F))≥1/Q(L)?

The family adds independently addressed local phases and mixers; the previous duplicate-clause counterexample no longer applies after deduplication. This does not establish the conjecture, and the revision may have further obstructions. A generator must be described by an actual algorithm, count its preprocessing and not receive a witness as uncounted advice.

**Theorem 9 (conditional implication).** If OQ-2 holds, NP ⊆ BQP and coNP ⊆ BQP.

**Proof.** Generate the schedule uniformly; prepare, measure, and check each of R=ceil(Q(L) ln 3) independent shots. UNSAT never accepts. For SAT, failure≤(1−W)^R≤exp(−RW)≤1/3. Theorem 7 bounds the per-shot work; R and G cost polynomial. Apply Theorem 1. 

This is a sufficient route, not an equivalence with general BQP. The open problem is the explicit uniform generator and global probability guarantee, not the ability to restate SAT as a quantum predicate. Counterexamples to one candidate generator do not refute the entire family; proofs of individual instances or finite benchmarks do not establish a universal bound.

# 6. Evidence and reproducibility
Fresh native checkpoint reproduction passed four original Lean modules and 26 audited declarations, native compiler byte-identity checks, 12 finite phase circuits, 202 parity/model certificates, and four HIL reruns. CaDiCaL 2.1.2 and 2.1.3 agreed on all 12 finite cases; CakeLPR independently accepted all five UNSAT proofs from each version. Corrupted proof and amplitude controls were rejected. Eleven new Lean component declarations compile, and an exact integer cyclotomic reference establishes 2,048 finite signed-clause/angle comparisons, 32 duplicate-family cases and 24 forced-assignment cases. See actual output receipts and the technical verification report. An independently compiled C11 dense mixer implementation exactly matches all 2,048 probability vectors; GCC ASan/UBSan passes with leak detection disabled after the environment rejected LeakSanitizer. These finite observations are not a substitute for Theorems 6–9 or a universal proof.

Lean 4.36 Compact lacks required compilation artifacts and cannot compile the 4.19 project or produce a compatible fresh export; its independent export kernels are not claimed to have checked these declarations. Pseudo-Boolean and analytic-number libraries are not applicable to the current LRAT and Boolean proof objects. The archived general bounded native solver returns UNKNOWN for the 200-variable critical fixture; this is recorded explicitly.

# 7. Invitation to researchers
We invite unconditional constructions of G, precise analytic bounds on W, formal analyses of other obstructions, and independent critiques. Use the actual circuit model and input quantifiers. Preserve original measurements and mark new experiments separately. The extended research tree includes the original sources and compiled artifacts, the fresh theorem sources and olean file, exact reference source, real native rebuild outputs and proof certificates. No external literature search was made; this paper does not claim originality of standard quantum, affine or circuit methods. A literature/priority and redistribution review is needed before formal submission.

**Conclusion.** OQ-1 is refuted as stated. OQ-2 is open. The gate realization, restricted constructive case and conditional implication have explicit proofs; the global schedule bound does not. No tautological or diagonalization argument is used to declare the general problem solved.
