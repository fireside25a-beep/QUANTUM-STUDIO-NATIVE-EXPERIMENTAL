# OQ-1 — Explicit-clause finite-angle schedule conjecture
**OPEN · research target, not theorem.**

Let F be a valid explicit 3-CNF formula of encoding length L, with m clauses and n distinct used variables. Densely relabel variables in polynomial time. Repetitions and tautologies are allowed. Let E_F(x) count false clauses, Z_F|x⟩=E_F(x)|x⟩, B=Σ_i X_i, and Θ={jπ/8 : j=0,...,15}.

For a finite schedule σ=((γ_1,β_1),...,(γ_p,β_p)) in (Θ²)^p define, with layer 1 applied first,

    |ψ_F,σ⟩ = (∏_{j=p}^1 exp(-i β_j B) exp(-i γ_j Z_F)) H^⊗n |0^n⟩.

Let W(F,σ)=Σ_{x:E_F(x)=0}|⟨x|ψ_F,σ⟩|².

## Exact statement

Do there exist a deterministic uniform polynomial-time classical generator G and fixed polynomials P,Q (with Q(L)≥1), such that, for every nontrivial valid F of length L,

- σ_F=G(F) belongs to (Θ²)^p_F with p_F≤P(L);
- if F is satisfiable, W(F,σ_F)≥1/Q(L)?

G must not receive a SAT witness as advice or assume a SAT decider. The schedule is generated from the explicit formula, and all preprocessing and output costs are counted.

## Mathematical consequences (not assumptions)

Each clause phase is constant size: compute the violated-clause flag, apply a fixed single-qubit phase, uncompute. The diagonal clause phases commute. The mixer factors across qubits and is exactly realizable up to global phase using H and the fixed phase alphabet. Thus the full circuit uses O(n+p(n+m)) gates and n+O(1) qubits in one fixed finite universal gate set. The separate exact clause check has zero false-positive probability on UNSAT.

If the conjecture holds, repeating R=ceil(Q(L) ln 3) independent preparations and checking each measured assignment gives failure at most (1-W)^R≤exp(-RW)≤1/3 on SAT. The entire bounded-error procedure has uniform polynomial cost. Consequently 3-SAT ∈ BQP, NP ⊆ BQP and, by closure under complement, coNP ⊆ BQP.

## What would count as a contribution?

Provide G (actual algorithm), its uniform resource bound, and a rigorous universal lower bound on W — including adversarial unique-witness formulas. A counterexample disproves the proposed generator, not automatically the entire conjecture; refuting the conjecture requires ruling out every allowed generator and polynomial pair.

This is a restricted sufficient circuit family, not an assertion of equivalence with NP ⊆ BQP. A distinct explicit-structure quantum construction is also welcome. No global success theorem, diagonalization, or physical hardware claim is supplied.
