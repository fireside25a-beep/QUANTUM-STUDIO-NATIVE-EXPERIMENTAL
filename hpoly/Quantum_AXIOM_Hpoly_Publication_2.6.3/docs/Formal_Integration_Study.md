# Exact amplification, uniform witness generation, and the Horn closure theorem

## Abstract

The Quantum AXIOM research program investigates whether a uniformly polynomial quantum witness generator exists for every explicit 3-CNF formula. This supplement connects the previous arithmetic amplification inequality to exact independent-run probability, gives a typed 3-CNF verifier, and defines the computational hypothesis using a deterministic finite transition-table transducer and concrete quantum gates. It adds an unconditional generator construction for all Horn 3-CNF, including complete-primal-graph families without a logarithmic separator bound. The generator is implemented and executed through the original ANF64 workflow, with independent native, logical, formal, SAT and proof-certificate checks.

## 1. Input model and central hypothesis

Let F be a conjunction of clauses, each containing at most three signed literals on n Boolean variables. Let enc(F) be an explicit self-delimiting encoding and L its length. In the formal development the width, the clause count, and each bit index use unary delimiters. This length is polynomially related to an ordinary explicit encoding after eliminating unused variables. Each literal carries a typed index Fin(n) and sign. Empty clauses and empty conjunctions have their usual meanings. A candidate bit string of incorrect length is rejected.

A polynomial majorant is c(L+1)^k for positive integer c and fixed nonnegative integer k. A uniform generator is represented by a finite transition table for an ordinary deterministic one-tape transducer, with one transition per step, explicit halting, and an append-only output. Its output must equal the encoding of the actual circuit assigned to the input within its stated polynomial time majorant. Circuit width, number of gates and readout length are separately bounded. This is stronger than simply annotating an arbitrary function with the word polynomial.

The formal gate set is H, X, controlled X and Toffoli (CCX), with explicit distinct controls and targets. This real quantum model can express standard bounded-error quantum computation by using the standard realification construction and efficient gate approximation. Circuit amplitudes are represented exactly by integer numerators; every H contributes one common factor of 1/sqrt(2). The squared numerator is the outcome weight. Readout is the designated bit string. The formal semantic normalization condition is the equality between the sum of weights and 2^h for h Hadamard gates. It is a concrete predicate checked by each admitted generator; it is not an independently asserted axiom.

**Definition (Hpoly).** There exist a deterministic polynomial-time uniform generator G, a polynomial gate/width bound, and a positive polynomial q such that, for every satisfiable explicitly encoded 3-CNF F, the circuit G(enc(F)) has n designated output bits and returns an assignment satisfying F with probability at least 1/q(L). Circuits must be valid and normalized on every input. Neither postselection nor uncharged SAT queries or nonuniform advice are admitted.

This definition places no restriction on the primal treewidth, separator width or frontier width.

## 2. Exact independent-run amplification

For a finite nonempty outcome space X represented by tickets with multiplicities, write N = |X| and let S be the number of tickets passing a Boolean predicate p. Let D be the number failing it. Then S + D = N. Multiplicities encode exact rational probabilities. For the gate set of Section 1, N is the squared-amplitude denominator 2^h. This ticket collection is only a denotation; it need never be materialized during execution.

Define T_t = X^t by T_0 = {()} and T_(t+1) = X times T_t. The predicate A accepts a tuple if some component passes p; E rejects the tuple exactly if all components fail p.

**Lemma 1 (product count).** |T_t| = N^t, and count(E,T_t) = D^t.

Proof. The empty product contains one tuple and the empty conjunction is true. At the induction step, each ticket of X has exactly N^t tails. Precisely D tickets can be the first coordinate of an entirely failing tuple; each has D^t failing tails by the induction hypothesis. The counts are N multiplied by N^t and D multiplied by D^t. The Lean proof implements the product using flatMap, proves the concatenation and map count identities, and establishes the result by induction rather than assuming probabilistic independence as a numerical equality.

**Lemma 2 (scaled complement).** If q is a positive integer and qS >= N, then qD <= (q-1)N.

Proof. Multiply S+D=N by q and substitute the assumed qS>=N into qD=qN-qS. Natural number subtraction is avoided in the formal proof by using additive equalities.

**Theorem 3 (exact amplification).** Under Lemma 2, count(E,T_(2q)) / |T_(2q)| <= 1/4, and count(A,T_(2q)) / |T_(2q)| >= 3/4.

Proof. Raise qD <= (q-1)N to the power 2q; multiplication and exponentiation preserve the ordering of nonnegative integers. Previous arithmetic lemma quarter_failure states 4(q-1)^(2q) <= q^(2q). Therefore 4 q^(2q) D^(2q) <= q^(2q) N^(2q). Cancel the strictly positive q^(2q). Lemma 1 yields the first assertion; partitioning T_(2q) into success and failure yields the second.

The formal declarations failure_product, independent_amplification and amplified_success close the entire chain. There is no appeal to a numerical approximation or finite testing of q. The theorem applies to all positive natural q and all finite outcome spaces. When the predicate is false for every ticket, the acceptance count is exactly zero at every repetition length.

## 3. Instantiating the predicate with 3-CNF

For a candidate assignment a, literal evaluation is true precisely when a[i] agrees with its sign. A clause uses existential disjunction over its literal list and a formula uses universal conjunction over its clause list. The formal verifier verifyBits additionally requires a candidate length equal to n.

Theorems literal_semantics, clause_semantics and formula_semantics prove this exact interpretation. Theorem satisfiable_iff_verified goes in both directions: a passing candidate constructs an actual model, and a satisfying assignment can be encoded into a passing list. Consequently an unsatisfiable formula rejects every possible output bit string, including malformed readouts.

**Corollary 4.** For every satisfiable F satisfying the per-run lower bound in Hpoly, 2q independent executions followed by verifyBits accept with probability at least 3/4. For every unsatisfiable F, the same protocol has zero false positives. This is formalized in amplified_cnf, cnf_unsat_amplification, Hpoly_implies_verified_decision and verified_protocol_two_thirds.

The verifier examines at most 3m literal positions for m clauses. A naïve list lookup needs at most n+1 elementary traversal steps. Since n and m are bounded by L, verifierWork has an explicit quadratic majorant 6(L+1)^2. The formal resource theorem adds the generator majorant to the product of the repetition count and the circuit-size-plus-verifier majorant. No evaluation of the Cartesian ticket list is needed at runtime.

## 4. Complexity-class equivalence and scope of formalization

NP is defined by polynomial-length classical witnesses and a deterministic finite transducer that evaluates the verifier within a polynomial time majorant. coNP is the complement class. The formal BQP model uses uniform real-gate circuits with one designated acceptance bit and the standard 2/3 versus 1/3 probability inequalities. BQP_complement formally proves closure under complement by complementing the interpretation of the measured bit.

Theorem (conventional mathematical statement). Hpoly holds if and only if NP union coNP is contained in BQP.

Forward direction. Compose the generator, 2q independent runs and the verified polynomial-time predicate as in Corollary 4. Standard measured-circuit composition and efficient reversible compilation of the classical predicate give a uniform bounded-error quantum decision procedure for 3-SAT. Compiling the finite gates and reversible Boolean work into the chosen fixed gate set preserves polynomial resources; the strict 3/4 versus zero margin permits bounded approximation error. The polynomial-time many-one completeness of 3-SAT then transfers the decision procedure to every language in NP. BQP complement closure transfers NP containment to coNP containment.

Reverse direction. If NP is contained in BQP, consider its uniform bounded-error 3-SAT decision procedure. On a satisfiable F, successively fix variables using satisfiability queries to the prefix-restricted formula with the next variable set to false. Amplify each decision to failure probability at most 1/(4 max(1,n)); O(log(n+1)) independent decisions suffice. A correct decision at every step preserves extendability of the prefix, and a union bound makes the probability of any error at most 1/4. The final bit string satisfies F with probability at least 3/4. This yields a uniformly generated witness-producing quantum circuit by standard deferred measurement and reversible control; the generator constructs the decision circuitry and control schedule rather than solving SAT during generation. On unsatisfiable input the witness success condition is vacuous.

The formal Lean result proves the measured decision and resource lemmas from the explicit Hpoly definition, plus BQP complementation and NP-to-coNP containment. The Cook-Levin reduction theorem, general uniform circuit compiler theorem and adaptive converse are the standard mathematical steps in the conventional proof here, not claimed to have been re-formalized from scratch in Lean. In particular neither the existence assertion Hpoly nor the unconditional class inclusion is inferred from these statements.

## 5. New unconditional theorem: width-independent Horn generation

A Horn clause contains at most one positive literal. Normalize by deleting duplicate literals, duplicate clauses and tautological clauses. The corresponding operations are semantically justified by the formal same_literal_set, tautological_clause, same_clause_set and delete_tautologies lemmas.

Write a Horn clause as an implication (conjunction of the negative-literal variables) implies h, where h is its unique positive variable. A clause without a positive variable is an implication to false. The empty clause is therefore an immediate contradiction.

Start with every variable false. Sweep the rules in a deterministic order. If a body's variables are all true, set its head to true; if it has no head, report UNSAT. If a full sweep causes no change, return the current assignment.

**Lemma 5 (least-model invariant).** At every point in the computation, the set of true variables is contained in every satisfying assignment.

Proof. Initially the set is empty. If a body's variables are contained in the current set, the same body holds in every satisfying assignment by the invariant. Its head must therefore be true in each such assignment. Adding that head preserves the invariant. Encountering a headless rule with true antecedents contradicts the existence of any model. The Lean development proves monotonicity of fires, apply_preserves_model and sweep_preserves_model, including refusal soundness.

**Lemma 6 (termination and completeness).** Every successful sweep either preserves the assignment or increases its number of true bits. At most n strict increases are possible. A stable sweep satisfies all rules; otherwise some fired rule would have changed a false head or detected contradiction. Thus n+1 sweeps suffice for SAT/UNSAT, and exhaustion is impossible.

The formal measure is count over the finite range of n coordinates. The explicit recurrence solveFrom has fuel n+1. The theorem solver_correct proves sound SAT, sound UNSAT and impossible exhaustion for any state whose remaining budget exceeds n minus the number of currently true variables. The theorem horn_3cnf_closed connects this operational result to the literal and formula evaluator of Section 3.

**Theorem 7 (unconditional Horn witness generator).** For every Horn 3-CNF with n variables and m clauses, the explicit forward-closure procedure decides SAT in O((n+1)m+n) elementary clause and initialization work, with at most three antecedent checks per clause. If SAT, construct a circuit on n qubits by applying X at precisely the true indices of the returned assignment. The circuit uses at most n gates, is valid and normalized, and returns a satisfying assignment with probability one.

Proof. Apply Lemma 6. The bit indices chosen by the model are distinct and bounded. X gates toggle only the selected basis bits. The formal proof uses exact signed integer amplitudes: x_delta proves the action on a delta state, x_program_delta proves the action on the gate sequence, and foldX_bits establishes each selected bit. The resulting amplitude is concentrated at one valid index. delta_circuit_tickets identifies the exact singleton outcome; basis_prepare_witness verifies the candidate and unit success probability. horn_generator_closure combines the algorithm correctness, valid circuit, exact normalization, gate bound and accepting ticket count in a single theorem.

There is no separator hypothesis. For the complete-primal-graph family with variables 1,...,n and clauses (-a,-b,n) for all distinct 1<=a<b<n, every pair among the first n-1 variables appears jointly and each of those variables is adjacent to n. The primal graph is K_n and has treewidth n-1. Adding the unit clauses (1),(2) gives a satisfiable instance requiring n to be true; adding (-n) creates an unsatisfiable companion. The native experiments include n=192, treewidth 191. This is a concrete structural extension beyond the earlier logarithmic separator criterion, not a claim about arbitrary 3-CNF.

## 6. Native integrated execution

The primary native implementation compiles the QAHORN1 packet consumer using the original ANF64 compiler. A packet is a header with magic, width and rule count, followed by four 64-bit words per rule: optional head and up to three antecedents. The width value is the sentinel. The native process admits only correctly sized, in-range packets and valid rule arity. Assignment storage is zero-initialized; the sentinel denotes true for missing antecedents. The native executable performs the sweeps itself and returns the verdict, sweep count and complete assignment. Binary recompilation is compared byte for byte.

A separate event-driven worklist implementation checks the least model without reproducing the sweep algorithm. CaDiCaL independently validates SAT or UNSAT; each SAT model is checked against the original clauses, each UNSAT LRAT trace is verified with CakeLPR. Only timing files are excluded from exact replay comparison.

The same Studio controller retains the original scope-affine route with native ANF64 default and optional LLVM, and the recovered frontier route where explicitly enabled. Horn recognition is a restricted admissibility check; a non-Horn case is passed to the other supported routes rather than relabeled as Horn.

For every tested formula, the recovered reversible predicate compiler produces X/CX/CCX operations, computing each violation flag, marking the target, and uncomputing the workspace. Independent native and reference implementations compare full 64-bit words, including unused lanes, and reverse the entire gate program exactly. The formal Reversible module proves controlled-flip involution, sequence inverse and the clean formula-XOR oracle contract. This proof is not a claim that the native binary has been verified instruction by instruction in Lean.

For four small formula families, the original native AXQIR compiler lowers the coherent verifier to QVU's H, T, inverse-T, X and CX gate set, using the standard Toffoli decomposition. Actual QVU amplitudes are compared with the exact expected support and amplitude magnitudes and the original gate sequence is reversed. Fixed-point Q30 approximation errors are preserved separately from exact ANF64 word reversibility. The formal finite audits verify exactly normalized integer-amplitude circuits, marked mass and readout predicate agreement.

## 7. Independent numerical results and negative control

The qualification executes 333 formulas: all 256 ternary truth relations, 64 deterministic random Horn cases, width and complexity challenges, and malformed/normalization edge cases. It admits 92 Horn cases, with independent SAT/UNSAT decisions on the full corpus (271 SAT, 62 UNSAT). It verifies 28,663 reversible assignment evaluations and 790,523 compiled gates across the programs, with 10,894,642 literal positions across the assignments. A second complete run reproduces 6,027 canonical files byte for byte.

Large chain instances are tested in the adverse ordering, including 8,192 variables and 8,193 maximum sweeps. Complete primal graphs at 64 and 192 variables exercise the alternatives to bounded-separator methods. The original tableau handles the 2,047-coordinate witness in the same controller, and the original QVU verifies small coherent circuits. These are distinct mathematical representations of computation; neither implies the availability of a 2^8192-amplitude vector or physical quantum hardware.

A general coherent predicate alone does not solve the unrestricted witness-generation problem. If a uniform candidate space has N tickets and exactly S pass, after t independent proposals the probability of any success is at most tS/N (the union bound; see independent_union_bound). In particular, a uniformly generated n-bit assignment with one satisfying model has success 2^-n per run. For polynomially many independent proposals that probability cannot be amplified to a uniform constant for all n. This is a rigorous limitation of that particular approach, not a universal lower bound for quantum algorithms. The exact verifier is still useful as part of any candidate generator.

## 8. Research conclusion

The three missing formal integration obligations are now addressed: independent-run amplification is connected to the actual success count; the predicate is instantiated by a sound and complete typed 3-CNF verifier; and the complexity hypotheses use explicit uniform machines and gate semantics. The new Horn theorem is an unconditional, executable polynomial generator result on a broad nonaffine structural class without bounded separator width.

The remaining universal statement is not declared solved: a deterministic polynomial-time uniform generator for every arbitrary 3-CNF, with the required success probability, has not been derived. The included artifacts enable independent examination of the proven theorem, the measured implementation and the exact distinction between a general verifier and a witness generator.
