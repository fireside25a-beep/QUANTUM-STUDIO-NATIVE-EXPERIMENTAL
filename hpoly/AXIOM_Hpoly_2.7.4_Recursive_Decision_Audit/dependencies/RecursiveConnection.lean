import IntegratedFinal
namespace AXIOM.Hpoly
open NativeOracle

/-- The two original coherent routes have exactly the same acceptance
    mass, including after the compiled native reversible marker. -/
theorem marked_matches_original (f : Formula) :
    count (acceptBit true) (markedCircuit f).tickets =
      count (verifyBits f) (uniformCircuit f.width).tickets ∧
    (markedCircuit f).tickets.length=(uniformCircuit f.width).tickets.length := by
  have h := marked_probability f
  have h' := exact_uniform_probability f
  exact ⟨h.2.trans h'.2.symm,h.1.trans h'.1.symm⟩

/-- Exact union bound at an arbitrary run count, including zero.
    The ticket product is the denotation, not a materialized register. -/
theorem any_run_count_bound {α : Type} (p : α → Bool) (xs : List α) (k : Nat)
    (_hn : 0<xs.length) :
    count (acceptAny p) (trials xs k) * xs.length ≤
      k * count p xs * (trials xs k).length := by
  cases k with
  | zero => simp [trials,acceptAny,count]
  | succ t =>
    have h := independent_union_bound p xs t
    have hm := Nat.mul_le_mul_right xs.length h
    rw [trials_length,Nat.pow_succ]
    simpa [Nat.mul_assoc] using hm

/-- The central test for recursive connection of the actual Studio
    preparation/marker: for every polynomial run budget and requested
    polynomial inverse-success bound, a SAT formula defeats that route.
    This does not cover other formula-dependent quantum algorithms. -/
theorem recursive_marked_gap (runs q : Polynomial) :
    ∃ f : Formula, Satisfiable f ∧
      ∀ k ≤ runs.at (encodeFormula f).length,
        q.at (encodeFormula f).length *
          count (acceptAny (acceptBit true)) (trials (markedCircuit f).tickets k) <
          (trials (markedCircuit f).tickets k).length := by
  obtain ⟨f,hs,hgap⟩ := coherent_uniform_success_gap (q.mul runs)
  refine ⟨f,hs,?_⟩
  intro k hk
  let l := (encodeFormula f).length
  let xs := (markedCircuit f).tickets
  let good := count (acceptBit true) xs
  let total := xs.length
  let den := (trials xs k).length
  let num := count (acceptAny (acceptBit true)) (trials xs k)
  have he := marked_matches_original f
  rw [polynomial_mul,← he.1,← he.2] at hgap
  change q.at l * runs.at l * good < total at hgap
  have ht : 0<total := normalized_nonempty _ (marked_normalized f)
  have hd : 0<den := by
    dsimp [den]
    rw [trials_length]
    exact Nat.pow_pos ht
  have hg : q.at l*k*good<total := by
    have hm := Nat.mul_le_mul_right good (Nat.mul_le_mul_left (q.at l) hk)
    exact Nat.lt_of_le_of_lt hm hgap
  have hu : num*total ≤ k*good*den := any_run_count_bound _ _ _ ht
  have hmul := Nat.mul_le_mul_left (q.at l) hu
  have hstrict := Nat.mul_lt_mul_of_pos_right hg hd
  have hc : (q.at l*num)*total < den*total := by
    calc
      _ = q.at l*(num*total) := by ac_rfl
      _ ≤ q.at l*(k*good*den) := hmul
      _ = (q.at l*k*good)*den := by ac_rfl
      _ < total*den := hstrict
      _ = den*total := Nat.mul_comm _ _
  exact Nat.lt_of_mul_lt_mul_right hc

/-- Even allowing a formula-dependent number of independent repetitions
    under one polynomial budget cannot furnish a universal inverse-
    polynomial success guarantee for the inherited marked circuit. -/
theorem no_recursive_marked_Hpoly :
    ¬ ∃ (runs q : Polynomial) (schedule : Formula → Nat),
      (∀ f, schedule f≤runs.at (encodeFormula f).length) ∧
      ∀ f : Formula, Satisfiable f →
        q.at (encodeFormula f).length *
          count (acceptAny (acceptBit true))
            (trials (markedCircuit f).tickets (schedule f)) ≥
          (trials (markedCircuit f).tickets (schedule f)).length := by
  rintro ⟨r,q,s,hbudget,hgood⟩
  obtain ⟨f,hs,hgap⟩ := recursive_marked_gap r q
  exact Nat.not_lt_of_ge (hgood f hs) (hgap (s f) (hbudget f))

/-- Accepting after an adaptive early stop or any other validated
    postprocessing cannot exceed the event that a marked readout exists. -/
theorem count_mono_pred {α : Type} (p r : α → Bool) (xs : List α)
    (h : ∀ x, p x=true → r x=true) : count p xs ≤ count r xs := by
  induction xs with
  | nil => simp [count]
  | cons x xs ih =>
    cases hp : p x
    · cases hr : r x <;> simp [count,hp,hr] <;> omega
    · have hr := h x hp
      simpa [count,hp,hr] using ih

theorem recursive_validated_postprocess_gap (runs q : Polynomial) :
    ∃ f : Formula, Satisfiable f ∧ ∀ k ≤ runs.at (encodeFormula f).length,
      ∀ p : List BitString → Bool,
        (∀ ys, p ys=true → acceptAny (acceptBit true) ys=true) →
        q.at (encodeFormula f).length * count p (trials (markedCircuit f).tickets k) <
          (trials (markedCircuit f).tickets k).length := by
  obtain ⟨f,hs,hgap⟩ := recursive_marked_gap runs q
  refine ⟨f,hs,?_⟩
  intro k hk p hp
  apply Nat.lt_of_le_of_lt _ (hgap k hk)
  exact Nat.mul_le_mul_left _ (count_mono_pred p _ _ hp)

/-- For a sparse satisfiable formula (one model, width n>0), finite
    independent repetition never makes the probability exactly one. -/
theorem exact_unit_probability_failure (n k : Nat) (hn : 0<n) :
    count (acceptAny (acceptBit true)) (trials (markedCircuit (zeroFormula n)).tickets k) <
      (trials (markedCircuit (zeroFormula n)).tickets k).length := by
  let xs := (markedCircuit (zeroFormula n)).tickets
  have h := marked_unique_probability n
  have ht : 1<xs.length := by
    change 1 < (markedCircuit (zeroFormula n)).tickets.length
    rw [h.1]
    exact Nat.pow_lt_pow_of_lt (by decide : 1<2) hn
  have hc : count (acceptBit true) xs=1 := h.2
  have hbad := complementary_counts (acceptBit true) xs
  rw [hc] at hbad
  have hp : 0 < count (fun x => !(acceptBit true x)) xs := by omega
  have hf := failure_product (acceptBit true) xs k
  have hfp : 0 < count (failAll (acceptBit true)) (trials xs k) := by
    rw [hf]
    exact Nat.pow_pos hp
  have hpart := acceptance_partition (acceptBit true) xs k
  rw [← trials_length] at hpart
  change count (acceptAny (acceptBit true)) (trials xs k) < (trials xs k).length
  omega

/-- Complete logical protocol cost for the polynomial-budget route under
    the original explicit cost expression. This is not a replacement
    for finite-transducer uniformity. -/
theorem recursive_marked_circuit_work (runs : Polynomial) (f : Formula) (k : Nat)
    (hk : k≤runs.at (encodeFormula f).length) :
    k*((markedCircuit f).size+verifierWork f) ≤
      (runs.mul ⟨97,2,by decide⟩).at (encodeFormula f).length := by
  let L := (encodeFormula f).length
  have hn := encoding_width_bound f
  have hm := encoding_clause_bound f
  have hs := markedCircuit_size f
  have hv := verifier_total_work f
  change verifierWork f≤6*(L+1)^2 at hv
  have hl := RecursiveGenerator.linear_le_L2 L
  have hj : (markedCircuit f).size+verifierWork f≤97*(L+1)^2 := by omega
  rw [polynomial_mul]
  change k*((markedCircuit f).size+verifierWork f)≤runs.at L * (97*(L+1)^2)
  exact Nat.mul_le_mul hk hj

/-- The central original-class implication is connected, with no
    change to its required premise. The current recursive route is
    separately shown insufficient; it does not decide Hpoly itself. -/
theorem final_recursive_connection (cook : UniformCookLevin)
    (compile : UniformMeasuredCompilation) :
    (Hpoly → ∀ L : Language, NP L ∨ coNP L → BQP L) ∧
    (∀ runs q : Polynomial, ∃ f : Formula, Satisfiable f ∧
      ∀ k ≤ runs.at (encodeFormula f).length,
        q.at (encodeFormula f).length *
          count (acceptAny (acceptBit true)) (trials (markedCircuit f).tickets k) <
          (trials (markedCircuit f).tickets k).length) :=
  ⟨Hpoly_implies_NP_union_coNP_subset_BQP cook compile,recursive_marked_gap⟩

#print axioms marked_matches_original
#print axioms recursive_marked_gap
#print axioms no_recursive_marked_Hpoly
#print axioms recursive_validated_postprocess_gap
#print axioms exact_unit_probability_failure
#print axioms recursive_marked_circuit_work
#print axioms final_recursive_connection
end AXIOM.Hpoly
