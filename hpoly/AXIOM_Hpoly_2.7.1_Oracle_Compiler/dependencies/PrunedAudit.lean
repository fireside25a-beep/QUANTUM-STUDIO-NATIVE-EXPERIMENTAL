import UnitPruning
namespace AXIOM.Hpoly
namespace RecursiveGenerator

def implyClause (k : Nat) (i : Fin k) : Clause (k+1) :=
  ⟨[⟨0,false⟩,⟨i.succ,true⟩],by simp⟩

/-- A satisfiable family without positive singleton clauses. The paired
constraints force each marked variable independently of the anchor bit. -/
def nonunitFamily (k : Nat) : Formula :=
  ⟨k+1,(List.finRange k).map (pairClause k) ++
    (List.finRange k).map (implyClause k)⟩

theorem nonunit_candidates (k : Nat) :
    candidates (nonunitFamily k) = (List.finRange k).map Fin.succ := by
  simp [candidates,nonunitFamily,positives,pairClause,implyClause,
    List.flatMap_append,List.flatMap_map,Function.comp_def]
  induction List.finRange k with
  | nil => rfl
  | cons i is ih => simp [ih]

theorem nonunit_backdoor (k : Nat) :
    backdoor (nonunitFamily k) = (List.finRange k).map Fin.succ := by
  have h := forced_family_backdoor k
  unfold backdoor at h ⊢
  rw [nonunit_candidates,forced_family_candidates] at *
  exact h

theorem nonunit_no_units (k : Nat) (i : Fin (k+1)) :
    forcedUnit (nonunitFamily k) i=false := by
  apply List.any_eq_false.mpr
  intro c hc
  simp only [nonunitFamily,List.mem_append,List.mem_map] at hc
  rcases hc with ⟨j,_,rfl⟩ | ⟨j,_,rfl⟩ <;>
    simp [pairClause,implyClause]

theorem nonunit_free (k : Nat) :
    freeBackdoor (nonunitFamily k)=backdoor (nonunitFamily k) := by
  apply List.filter_eq_self.mpr
  intro i hi
  simp [nonunit_no_units]

theorem nonunit_sat (k : Nat) : Satisfiable (nonunitFamily k) := by
  refine ⟨fun _ => true,?_⟩
  unfold evalFormula nonunitFamily
  simp [List.all_append,List.all_map,Function.comp_def,evalClause,
    evalLiteral,pairClause,implyClause]

theorem nonunit_forces (k : Nat) : ∀ a, evalFormula (nonunitFamily k) a=true →
    ∀ i∈backdoor (nonunitFamily k), a i=true := by
  intro a ha i hi
  rw [nonunit_backdoor] at hi
  obtain ⟨j,hj,rfl⟩ := List.mem_map.mp hi
  have hc : pairClause k j ∈ (nonunitFamily k).clauses := by
    unfold nonunitFamily
    exact List.mem_append_left _ (List.mem_map.mpr ⟨j,hj,rfl⟩)
  have hd : implyClause k j ∈ (nonunitFamily k).clauses := by
    unfold nonunitFamily
    exact List.mem_append_right _ (List.mem_map.mpr ⟨j,hj,rfl⟩)
  have hp := List.all_eq_true.mp ha (pairClause k j) hc
  have hq := List.all_eq_true.mp ha (implyClause k j) hd
  cases h : a (0 : Fin (k+1))
  · simpa [pairClause,evalClause,evalLiteral,h] using hp
  · simpa [implyClause,evalClause,evalLiteral,h] using hq

theorem nonunit_pruned_exact_leaves (k : Nat) :
    (generatePruned (nonunitFamily k)).leaves=2^k := by
  unfold generatePruned
  rw [nonunit_free]
  rw [forced_true_visits_all _ _ _ (backdoor_nodup _) (fun _ hi => hi) (nonunit_forces k)]
  rw [nonunit_backdoor,List.length_map,List.length_finRange]

theorem nonunit_encoding (k : Nat) :
    (encodeFormula (nonunitFamily k)).length ≤ 32*(k+2)^2 := by
  have h := Tseitin.formula_encoding_length (nonunitFamily k)
  have hm : (nonunitFamily k).clauses.length = 2*k := by simp [nonunitFamily,Nat.two_mul]
  have hn : (nonunitFamily k).width+1=k+2 := rfl
  rw [hm,hn] at h
  have ha : 2*k ≤ 2*(k+2) := by omega
  have hb : 4+3*(k+2) ≤ 7*(k+2) := by omega
  have hp := Nat.mul_le_mul ha hb
  have he : 2*(k+2)*(7*(k+2))=14*(k+2)^2 := by
    rw [Nat.pow_two]; calc
      _ = (2*7)*((k+2)*(k+2)) := by ac_rfl
      _ = _ := rfl
  rw [he] at hp
  have hlin : k+2 ≤ (k+2)^2 := linear_le_L2 (k+1)
  omega

theorem nonunit_outgrows_any_polynomial (d : Nat) :
    ∃ k : Nat, ((encodeFormula (nonunitFamily k)).length+1)^d < 2^k := by
  let r := 4*d+10
  let k := 2^r
  refine ⟨k,?_⟩
  have hk : 2≤k := by
    have h := Nat.pow_le_pow_right (show 0<2 by decide) (show 1≤r by dsimp [r]; omega)
    simpa [k] using h
  have hle := nonunit_encoding k
  have hsize : 32*(k+2)^2+1 ≤ 256*k^2 := by
    have h1 : k+2≤2*k := by omega
    have hp := Nat.pow_le_pow_left h1 2
    have he : (2*k)^2 = 4*k^2 := by rw [Nat.mul_pow]
    rw [he] at hp
    have hz : 0<k^2 := Nat.pow_pos (by omega)
    omega
  have hL : (encodeFormula (nonunitFamily k)).length+1 ≤ 256*k^2 := by omega
  have hpow := Nat.pow_le_pow_left hL d
  have hp : 256*k^2 = 2^(8+2*r) := by
    dsimp [k]
    rw [← Nat.pow_mul, Nat.mul_comm r 2, Nat.pow_add]
  rw [hp,← Nat.pow_mul] at hpow
  have hgap : (8+2*r)*d < k := exponent_gap d
  exact Nat.lt_of_le_of_lt hpow (Nat.pow_lt_pow_of_lt (by decide : 1<2) hgap)

/-- The optimized recursion's leaf count still cannot be bounded by a
single polynomial for every SAT formula. No assertion about other
generators or quantum algorithms follows from this statement. -/
theorem no_pruned_leaf_polynomial :
    ¬ ∃ p : Polynomial, ∀ f : Formula, Satisfiable f →
      (generatePruned f).leaves ≤ p.at (encodeFormula f).length := by
  rintro ⟨p,hp⟩
  let d := p.exponent+p.coefficient
  obtain ⟨k,hk⟩ := nonunit_outgrows_any_polynomial d
  let L := (encodeFormula (nonunitFamily k)).length
  have hL : 1≤L := by
    have h := encoding_width_bound (nonunitFamily k)
    change k+1≤L at h
    omega
  have hcoef : p.coefficient ≤ (L+1)^p.coefficient := by
    have hnat : ∀ a : Nat, a≤2^a := by
      intro a
      induction a with
      | zero => decide
      | succ a ih =>
        rw [Nat.pow_succ]
        have hpos : 0<2^a := Nat.pow_pos (by decide)
        omega
    exact Nat.le_trans (hnat _) (Nat.pow_le_pow_left (by omega : 2≤L+1) _)
  have hmajor := Nat.mul_le_mul_right ((L+1)^p.exponent) hcoef
  rw [← Nat.pow_add,Nat.add_comm p.coefficient p.exponent] at hmajor
  have hbudget := hp (nonunitFamily k) (nonunit_sat k)
  rw [nonunit_pruned_exact_leaves] at hbudget
  change 2^k ≤ p.coefficient*(L+1)^p.exponent at hbudget
  change (L+1)^d < 2^k at hk
  change p.coefficient*(L+1)^p.exponent ≤ (L+1)^d at hmajor
  omega

#print axioms nonunit_pruned_exact_leaves
#print axioms no_pruned_leaf_polynomial
end RecursiveGenerator
end AXIOM.Hpoly
