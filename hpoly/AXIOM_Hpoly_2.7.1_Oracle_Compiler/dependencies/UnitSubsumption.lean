import ResolutionFinal
namespace AXIOM.Hpoly.BinaryProjection
/-- A unit subsumes every clause containing its literal, independently
of the position and the other slot. -/
def unit {n : Nat} (s : Option (Literal n)) : BClause n := (s,none)
theorem unit_left {n : Nat} (a : Assignment n) (s t : Option (Literal n))
    (h : evalB a (unit s)=true) : evalB a (s,t)=true := by
  simp [evalB,unit,evalSlot] at h ⊢
  exact Or.inl h
theorem unit_right {n : Nat} (a : Assignment n) (s t : Option (Literal n))
    (h : evalB a (unit t)=true) : evalB a (s,t)=true := by
  simp [evalB,unit,evalSlot] at h ⊢
  exact Or.inr h
theorem unit_skip {n : Nat} (a : Assignment n) (cs : BinaryCNF n)
    (s t : Option (Literal n)) (h : unit s∈cs ∨ unit t∈cs) :
    models a ((s,t)::cs) ↔ models a cs := by
  constructor
  · intro hm c hc
    exact hm c (List.mem_cons_of_mem _ hc)
  · intro hm c hc
    rcases List.mem_cons.mp hc with he | he
    · subst c
      rcases h with h | h
      · exact unit_left a s t (hm _ h)
      · exact unit_right a s t (hm _ h)
    · exact hm c he
theorem common_remainder_unit {n : Nat} (a : Assignment n) (s : Option (Literal n)) :
    evalB a (s,s)=evalB a (unit s) := by
  simp [evalB,unit,evalSlot]
/-- Resolving the common remainder before all other pairs preserves
the formula and makes subumption sound. No oracle or additional premise. -/
theorem common_remainder_subsumes {n : Nat} (a : Assignment n)
    (s t : Option (Literal n)) :
    (evalB a (s,s)=true ∧ evalB a (s,t)=true) ↔ evalB a (unit s)=true := by
  rw [common_remainder_unit]
  exact ⟨And.left,fun h=>⟨h,unit_left a s t h⟩⟩
#print axioms unit_skip
#print axioms common_remainder_subsumes
end AXIOM.Hpoly.BinaryProjection
