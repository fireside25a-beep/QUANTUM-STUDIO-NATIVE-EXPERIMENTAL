import HornTotalBudget
namespace AXIOM.Hpoly
namespace Tseitin

theorem literal_encoding_length {w : Nat} (l : Literal w) :
    (encodeLiteral l).length ≤ w+1 := by
  have h := l.idx.isLt
  simp [encodeLiteral,unary_length]
  omega

theorem encoding_flatmap_bound {α β : Type} (xs : List α) (f : α → List β) (k : Nat)
    (h : ∀ x ∈ xs, (f x).length ≤ k) : (xs.flatMap f).length ≤ xs.length*k := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    simp only [List.flatMap_cons,List.length_append,List.length_cons,Nat.add_mul,Nat.one_mul]
    have h1 := h x (by simp)
    have h2 := ih (fun y hy => h y (by simp [hy]))
    omega

theorem clause_encoding_length {w : Nat} (c : Clause w) :
    (encodeClause c).length ≤ 4+3*(w+1) := by
  have h := encoding_flatmap_bound c.val encodeLiteral (w+1)
    (fun l _ => literal_encoding_length l)
  have hc := c.property
  have hm := Nat.mul_le_mul_right (w+1) hc
  unfold encodeClause
  rw [List.length_append,unary_length]
  omega

theorem formula_encoding_length (f : Formula) :
    (encodeFormula f).length ≤ f.width+1 + (f.clauses.length+1) +
      f.clauses.length*(4+3*(f.width+1)) := by
  have h := encoding_flatmap_bound f.clauses encodeClause (4+3*(f.width+1))
    (fun c _ => clause_encoding_length c)
  simp only [encodeFormula,List.length_append,unary_length]
  omega

/-- The actual unary-index encoding remains polynomial, even without
assuming compact binary wire identifiers. -/
theorem network_encoding_bound {n w : Nat} (c : Network n w) (out : Fin w) :
    (encodeFormula (reduce c out)).length ≤ 32*(n+gateCount c+1)^2 := by
  have hw := wire_count c
  have hc := reduction_size c out
  let W := n+gateCount c+1
  have hpos : 0<W := by dsimp [W]; omega
  have hn : (reduce c out).width+1 = W := by change w+1=W; omega
  have hm : (reduce c out).clauses.length ≤ 3*W := by dsimp [W]; omega
  have hk : 4+3*((reduce c out).width+1) ≤ 7*W := by omega
  have hp := Nat.mul_le_mul hm hk
  have he : (3*W)*(7*W) = 21*W^2 := by
    rw [Nat.pow_two]; calc
      (3*W)*(7*W) = (3*7)*(W*W) := by ac_rfl
      _ = 21*(W*W) := rfl
  rw [he] at hp
  have h := formula_encoding_length (reduce c out)
  have hs : W ≤ W^2 := by
    rw [Nat.pow_two]
    simpa using Nat.mul_le_mul_right W (show 1≤W by omega)
  change (encodeFormula (reduce c out)).length ≤ 32*W^2
  omega

#print axioms network_encoding_bound
end Tseitin
end AXIOM.Hpoly
