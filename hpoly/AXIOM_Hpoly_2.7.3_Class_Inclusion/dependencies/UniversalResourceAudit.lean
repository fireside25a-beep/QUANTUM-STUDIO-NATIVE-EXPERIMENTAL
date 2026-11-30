import ForcedFamily
namespace AXIOM.Hpoly
namespace RecursiveGenerator

theorem exponent_gap (d : Nat) : (8+2*(4*d+10))*d < 2^(4*d+10) := by
  induction d with
  | zero => decide
  | succ d ih =>
    by_cases h : d=0
    · subst d; decide
    · have hf : 8+2*(4*(d+1)+10) ≤ 2*(8+2*(4*d+10)) := by omega
      have hd : d+1 ≤ 2*d := by omega
      have hp := Nat.mul_le_mul hf hd
      have he : 2*(8+2*(4*d+10))*(2*d)=4*((8+2*(4*d+10))*d) := by
        calc
          _ = (2*2)*((8+2*(4*d+10))*d) := by ac_rfl
          _ = _ := rfl
      rw [he] at hp
      have hi := Nat.mul_lt_mul_of_pos_left ih (show 0<4 by decide)
      have heq : 4*(d+1)+10 = (4*d+10)+4 := by omega
      rw [heq,Nat.pow_add]
      change (8+2*(4*(d+1)+10))*(d+1) < 2^(4*d+10)*16
      omega

theorem family_outgrows_any_polynomial (d : Nat) :
    ∃ k : Nat, ((encodeFormula (forcedFamily k)).length+1)^d < 2^k := by
  let r := 4*d+10
  let k := 2^r
  refine ⟨k,?_⟩
  have hk : 2≤k := by
    have h := Nat.pow_le_pow_right (show 0<2 by decide) (show 1≤r by dsimp [r]; omega)
    simpa [k] using h
  have hle := forced_family_encoding k
  have hsize : 32*(k+2)^2+1 ≤ 256*k^2 := by
    have h1 : k+2≤2*k := by omega
    have hp := Nat.pow_le_pow_left h1 2
    have he : (2*k)^2 = 4*k^2 := by rw [Nat.mul_pow]
    rw [he] at hp
    have hz : 0<k^2 := Nat.pow_pos (by omega)
    omega
  have hL : (encodeFormula (forcedFamily k)).length+1 ≤ 256*k^2 := by omega
  have hpow := Nat.pow_le_pow_left hL d
  have hp : 256*k^2 = 2^(8+2*r) := by
    dsimp [k]
    rw [← Nat.pow_mul, Nat.mul_comm r 2, Nat.pow_add]
  rw [hp,← Nat.pow_mul] at hpow
  have hgap : (8+2*r)*d < k := exponent_gap d
  have hlt := Nat.pow_lt_pow_of_lt (by decide : 1<2) hgap
  exact Nat.lt_of_le_of_lt hpow hlt

/-- The literal universal claim about this concrete recursion's backdoor
bound is false. This is not a statement about all quantum generators. -/
theorem universal_backdoor_bound_refuted : ¬ UniversalBackdoorBound := by
  rintro ⟨d,hd⟩
  obtain ⟨k,hk⟩ := family_outgrows_any_polynomial d
  have h := hd (forcedFamily k)
  rw [forced_family_backdoor,List.length_map,List.length_finRange] at h
  omega

/-- A stronger negative result: an arbitrary fixed positive-coefficient
polynomial cannot dominate the *actual* visited leaf count of this
specific native-compatible search (even on SAT formulas). -/
theorem no_uniform_leaf_polynomial :
    ¬ ∃ p : Polynomial, ∀ f : Formula, Satisfiable f → (generate f).leaves ≤ p.at (encodeFormula f).length := by
  rintro ⟨p,hp⟩
  let d := p.exponent+p.coefficient
  obtain ⟨k,hk⟩ := family_outgrows_any_polynomial d
  let L := (encodeFormula (forcedFamily k)).length
  have hL : 1≤L := by
    have h := encoding_width_bound (forcedFamily k)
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
  have hbudget := hp (forcedFamily k) (forced_family_sat k)
  rw [forced_family_exact_leaves] at hbudget
  change 2^k ≤ p.coefficient*(L+1)^p.exponent at hbudget
  change (L+1)^d < 2^k at hk
  change p.coefficient*(L+1)^p.exponent ≤ (L+1)^d at hmajor
  omega

#print axioms exponent_gap
#print axioms family_outgrows_any_polynomial
#print axioms universal_backdoor_bound_refuted
#print axioms no_uniform_leaf_polynomial
end RecursiveGenerator
end AXIOM.Hpoly
