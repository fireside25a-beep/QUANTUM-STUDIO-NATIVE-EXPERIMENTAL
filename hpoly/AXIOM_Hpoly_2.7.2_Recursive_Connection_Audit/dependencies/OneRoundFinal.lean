import CoherentUniformity
import Reversible
namespace AXIOM.Hpoly

/-- Exact single-preparation success. No amplification or conditioning. -/
def ExactHpoly : Prop :=
  ∃ g : UniformGenerator,
    (∀ f : Formula, (g.generate (encodeFormula f)).readout.length = f.width) ∧
    ∀ f : Formula, Satisfiable f →
      let xs := (g.generate (encodeFormula f)).tickets
      count (verifyBits f) xs = xs.length

theorem count_le_length {α : Type} (p : α → Bool) (xs : List α) :
    count p xs ≤ xs.length := by
  have h := complementary_counts p xs
  omega

theorem all_accept_iff {α : Type} (p : α → Bool) (xs : List α) :
    count p xs = xs.length ↔ ∀ x ∈ xs, p x = true := by
  induction xs with
  | nil => simp [count]
  | cons x xs ih =>
    have h := count_le_length p xs
    cases hp : p x <;> simp [count,hp,List.mem_cons] at *
    · omega
    · rw [show (1 + count p xs = xs.length + 1) ↔ count p xs = xs.length by omega]
      exact ih

def unitPolynomial : Polynomial := ⟨1,0,by decide⟩
theorem unit_polynomial_at (n : Nat) : unitPolynomial.at n = 1 := by
  simp [unitPolynomial,Polynomial.at]

/-- Exact probability one is precisely Hpoly with inverse-success budget one. -/
theorem exact_iff_unit_success :
    ExactHpoly ↔ ∃ g : UniformGenerator,
      (∀ f : Formula, (g.generate (encodeFormula f)).readout.length = f.width) ∧
      ∀ f : Formula, Satisfiable f →
        let xs := (g.generate (encodeFormula f)).tickets
        unitPolynomial.at (encodeFormula f).length * count (verifyBits f) xs ≥ xs.length := by
  constructor
  · rintro ⟨g,hw,hs⟩
    refine ⟨g,hw,?_⟩
    intro f hf
    simp [unit_polynomial_at,hs f hf]
  · rintro ⟨g,hw,hs⟩
    refine ⟨g,hw,?_⟩
    intro f hf
    dsimp
    have h := hs f hf
    simp [unit_polynomial_at] at h
    exact Nat.le_antisymm (count_le_length _ _) h

theorem exact_implies_Hpoly (h : ExactHpoly) : Hpoly := by
  obtain ⟨g,hw,hs⟩ := exact_iff_unit_success.mp h
  exact ⟨g,unitPolynomial,hw,hs⟩

/-- Complete one-round decision contract, including UNSAT soundness. -/
theorem exact_one_round (g : UniformGenerator)
    (h : ∀ f : Formula, Satisfiable f →
      count (verifyBits f) (g.generate (encodeFormula f)).tickets =
      (g.generate (encodeFormula f)).tickets.length)
    (f : Formula) :
    let xs := (g.generate (encodeFormula f)).tickets
    0 < xs.length ∧
    (Satisfiable f → ∀ z ∈ xs, verifyBits f z = true) ∧
    (¬ Satisfiable f → ∀ z ∈ xs, verifyBits f z = false) := by
  dsimp
  exact ⟨normalized_nonempty _ (g.normalized _),
    fun hs => (all_accept_iff _ _).mp (h f hs),
    fun hu z _ => reject_unsat f hu z⟩

/-- Exactly one circuit and one verifier execution. Generation is included. -/
def oneRoundMajorant (g : UniformGenerator) : Polynomial :=
  g.generationTime.plus (g.circuitSize.plus verifierMajorant)

theorem one_round_cost (g : UniformGenerator) (f : Formula) :
    let L := (encodeFormula f).length
    g.generationTime.at L + (g.generate (encodeFormula f)).size + verifierWork f
      ≤ (oneRoundMajorant g).at L := by
  dsimp
  let L := (encodeFormula f).length
  have h := Nat.le_trans (Nat.add_le_add (g.size_bound (encodeFormula f)) (verifier_total_work f))
    (polynomial_plus_bound g.circuitSize verifierMajorant L)
  rw [Nat.add_assoc]
  exact Nat.le_trans (Nat.add_le_add_left h _)
    (polynomial_plus_bound g.generationTime _ L)

/-- Include R (reduction), A (generation), S (circuit), V (verification). -/
theorem one_round_reduction_cost {L : Language} (r : SATReduction L)
    (g : UniformGenerator) (x : BitString) :
    let f := r.reduce x
    let l := (encodeFormula f).length
    r.time.at x.length + (g.generationTime.at l +
      (g.generate (encodeFormula f)).size + verifierWork f)
      ≤ (r.time.plus ((oneRoundMajorant g).compose r.lengthBound)).at x.length := by
  dsimp
  have h := one_round_cost g (r.reduce x)
  dsimp at h
  have h2 := polynomial_compose_bound (oneRoundMajorant g) r.lengthBound _ _ (r.length_le x)
  exact Nat.le_trans (Nat.add_le_add_left (Nat.le_trans h h2) _)
    (polynomial_plus_bound r.time _ x.length)

/-- Direct exact verdict for every reduced input, with no amplification. -/
theorem exact_reduced_one_round {L : Language} (r : SATReduction L)
    (g : UniformGenerator)
    (h : ∀ f : Formula, Satisfiable f →
      count (verifyBits f) (g.generate (encodeFormula f)).tickets =
      (g.generate (encodeFormula f)).tickets.length) (x : BitString) :
    let f := r.reduce x
    let xs := (g.generate (encodeFormula f)).tickets
    0 < xs.length ∧ ∀ z ∈ xs, (verifyBits f z = true ↔ L x) := by
  dsimp
  have hh := exact_one_round g h (r.reduce x)
  dsimp at hh
  refine ⟨hh.1,?_⟩
  intro z hz
  constructor
  · intro hv
    exact (r.correct x).mpr (verifyBits_sound _ _ hv)
  · intro hl
    exact hh.2.1 ((r.correct x).mp hl) z hz

/-- Existing recursion: EXACT for ALL explicit 3-CNF, independent of width,
    but the inherited work bound retains the number of free marked bits. -/
theorem recursive_one_round_final (f : Formula) :
    let c := BinaryProjection.blockCircuit f
    c.valid = true ∧ c.normalized ∧ c.gates.length ≤ f.width ∧
    c.readout.length = f.width ∧ c.tickets.length = 1 ∧
    (∀ z ∈ c.tickets, verifyBits f z = true ↔ Satisfiable f) ∧
    BinaryProjection.blockCompleteWork f ≤
      640 * 2^(BinaryProjection.freeBlock f).length * ((encodeFormula f).length+1)^3 := by
  dsimp
  have hc := BinaryProjection.block_circuit_contract f
  dsimp at hc
  rcases hc with ⟨hv,hn,hg,hr,ht,hs,hu⟩
  refine ⟨hv,hn,hg,hr,ht,?_,BinaryProjection.block_full_bound f⟩
  intro z hz
  constructor
  · exact verifyBits_sound f z
  · intro hf
    exact (all_accept_iff _ _).mp ((hs hf).trans ht.symm) z hz

theorem exact_verified_inclusion (cook : UniformCookLevin)
    (compile : UniformMeasuredCompilation) (h : ExactHpoly) :
    ∀ L : Language, NP L ∨ coNP L → BQP L :=
  Hpoly_implies_NP_union_coNP_subset_BQP cook compile (exact_implies_Hpoly h)

theorem exact_measured_inclusion (h : ExactHpoly) :
    ∀ L : Language, NPvia3CNF L ∨ coNPvia3CNF L → BQPviaMeasuredProtocol L :=
  Hpoly_implies_NPvia3CNF_union_coNPvia3CNF_subset_BQPviaMeasuredProtocol
    (exact_implies_Hpoly h)

#print axioms all_accept_iff
#print axioms exact_iff_unit_success
#print axioms exact_one_round
#print axioms one_round_cost
#print axioms one_round_reduction_cost
#print axioms exact_reduced_one_round
#print axioms recursive_one_round_final
#print axioms exact_verified_inclusion
#print axioms exact_measured_inclusion
end AXIOM.Hpoly
