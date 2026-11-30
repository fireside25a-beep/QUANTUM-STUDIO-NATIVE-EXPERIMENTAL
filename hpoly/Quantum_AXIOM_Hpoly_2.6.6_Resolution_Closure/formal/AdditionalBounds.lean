import Reversible
namespace AXIOM.Hpoly

theorem encoding_clause_bound (f : Formula) :
    f.clauses.length ≤ (encodeFormula f).length := by
  simp [encodeFormula,unary_length]
  omega

theorem verifier_work_bound (f : Formula) :
    literalCount f.clauses * (f.width+1) ≤ 3*((encodeFormula f).length+1)^2 := by
  have hn := encoding_width_bound f
  have hm := encoding_clause_bound f
  have h1 := list_lookup_work_bound f
  have h2 : 3*f.clauses.length ≤ 3*((encodeFormula f).length+1) :=
    Nat.mul_le_mul_left _ (by omega)
  have h3 : f.width+1 ≤ (encodeFormula f).length+1 := by omega
  calc
    _ ≤ _ := h1
    _ ≤ (3*((encodeFormula f).length+1))*((encodeFormula f).length+1) :=
      Nat.mul_le_mul h2 h3
    _ = _ := by simp [Nat.pow_succ,Nat.mul_assoc]

theorem valid_assignment_encoded (f : Formula) (a : Assignment f.width)
    (ha : evalFormula f a = true) :
    ∃ bs : BitString, verifyBits f bs = true := by
  let bs := (List.finRange f.width).map a
  have hl : bs.length = f.width := by simp [bs]
  have he : bitsAssignment f.width bs = a := by
    funext i
    have h : i.val < bs.length := by simpa [hl] using i.isLt
    unfold bitsAssignment
    rw [List.getElem?_eq_getElem h]
    simp [bs]
  refine ⟨bs,?_⟩
  simp [verifyBits,hl,he,ha]
theorem satisfiable_iff_verified (f : Formula) :
    Satisfiable f ↔ ∃ bs : BitString, verifyBits f bs=true := by
  constructor
  · intro ⟨a,ha⟩
    exact valid_assignment_encoded f a ha
  · intro ⟨bs,hb⟩
    exact verifyBits_sound f bs hb

theorem power_difference_bound (good bad total : Nat) (h : good+bad=total)
    (t : Nat) : total^(t+1) ≤ bad^(t+1)+(t+1)*good*total^t := by
  have hb : bad ≤ total := by omega
  induction t with
  | zero => simp; omega
  | succ t ih =>
    have hm := Nat.mul_le_mul_right total ih
    have hp := Nat.pow_le_pow_left hb (t+1)
    have hpg := Nat.mul_le_mul_right good hp
    calc
      total^(t+1+1) = total^(t+1)*total := by rw [Nat.pow_succ]
      _ ≤ (bad^(t+1)+(t+1)*good*total^t)*total := hm
      _ = bad^(t+1+1)+bad^(t+1)*good+(t+1)*good*total^(t+1) := by
        have he : bad^(t+1)*total = bad^(t+1+1)+bad^(t+1)*good := by
          have heq : total = bad+good := by omega
          calc
            _ = bad^(t+1)*(bad+good) := by rw [heq]
            _ = _ := by rw [Nat.mul_add,Nat.pow_succ bad (t+1)]
        rw [Nat.add_mul,he]
        simp only [Nat.mul_assoc, Nat.pow_succ]
      _ ≤ bad^(t+1+1)+total^(t+1)*good+(t+1)*good*total^(t+1) := by omega
      _ = bad^(t+1+1)+(t+1+1)*good*total^(t+1) := by
        have he : (t+1+1)*good*total^(t+1) =
            (t+1)*good*total^(t+1)+good*total^(t+1) := by
          rw [Nat.add_mul,Nat.add_mul,Nat.one_mul]
        rw [he]
        rw [Nat.mul_comm (total^(t+1)) good]
        omega

theorem independent_union_bound {α : Type} (p : α → Bool) (xs : List α) (t : Nat) :
    count (acceptAny p) (trials xs (t+1)) ≤
      (t+1)*count p xs*xs.length^t := by
  have h := power_difference_bound _ _ _ (complementary_counts p xs) t
  have hp := acceptance_partition p xs (t+1)
  rw [failure_product] at hp
  omega

/-- Uniform proposal over an exactly one-model space. This is a limitation of
    uniform proposals, not a lower bound on general quantum algorithms. -/
theorem unique_model_uniform_bound {α : Type} (p : α → Bool) (xs : List α)
    (t : Nat) (h : count p xs = 1) :
    count (acceptAny p) (trials xs (t+1)) ≤ (t+1)*xs.length^t := by
  simpa [h] using independent_union_bound p xs t

theorem horn_sweep_budget (n m : Nat) : (n+1)*m ≤ (n+m+1)^2 := by
  have h1 : n+1 ≤ n+m+1 := by omega
  have h2 : m ≤ n+m+1 := by omega
  simpa [Nat.pow_succ] using Nat.mul_le_mul h1 h2

#print axioms satisfiable_iff_verified
#print axioms verifier_work_bound
#print axioms independent_union_bound
#print axioms unique_model_uniform_bound
#print axioms horn_sweep_budget
end AXIOM.Hpoly
