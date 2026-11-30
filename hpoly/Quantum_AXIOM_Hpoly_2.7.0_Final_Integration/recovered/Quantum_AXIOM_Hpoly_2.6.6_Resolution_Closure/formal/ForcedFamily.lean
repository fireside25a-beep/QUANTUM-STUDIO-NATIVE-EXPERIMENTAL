import ForcedBranch
namespace AXIOM.Hpoly
namespace RecursiveGenerator

def pairClause (k : Nat) (i : Fin k) : Clause (k+1) :=
  ⟨[⟨0,true⟩,⟨i.succ,true⟩],by simp⟩
def forceClause (k : Nat) (i : Fin k) : Clause (k+1) :=
  ⟨[⟨i.succ,true⟩],by simp⟩

/-- SAT family with an automatically detected backdoor of cardinality k.
All marked bits must be one, so the first satisfying leaf is last. -/
def forcedFamily (k : Nat) : Formula :=
  ⟨k+1,(List.finRange k).map (pairClause k) ++
    (List.finRange k).map (forceClause k)⟩

theorem forced_family_candidates (k : Nat) :
    candidates (forcedFamily k) = (List.finRange k).map Fin.succ := by
  simp [candidates,forcedFamily,positives,pairClause,forceClause,
    List.flatMap_append,List.flatMap_map,Function.comp_def]
  induction List.finRange k with
  | nil => rfl
  | cons i is ih => simp [ih]

theorem forced_family_backdoor (k : Nat) :
    backdoor (forcedFamily k) = (List.finRange k).map Fin.succ := by
  unfold backdoor
  rw [forced_family_candidates]
  change (List.finRange (k+1)).filter (fun i => ((List.finRange k).map Fin.succ).contains i) = _
  rw [List.finRange_succ]
  have hz : (0 : Fin (k+1)) ∉ (List.finRange k).map Fin.succ := by
    intro h
    obtain ⟨i,_,hi⟩ := List.mem_map.mp h
    have he := congrArg Fin.val hi
    simp at he
  have hf : ((List.finRange k).map Fin.succ).filter (fun i => ((List.finRange k).map Fin.succ).contains i) =
      (List.finRange k).map Fin.succ := by
    apply List.filter_eq_self.mpr
    intro i hi
    simpa using hi
  rw [List.filter_cons]
  have hzero : ((List.finRange k).map Fin.succ).contains 0=false := by simpa using hz
  rw [hzero]
  exact hf

theorem forced_family_sat (k : Nat) : Satisfiable (forcedFamily k) := by
  refine ⟨fun _ => true,?_⟩
  unfold evalFormula forcedFamily
  simp [List.all_append,List.all_map,Function.comp_def,evalClause,evalLiteral,pairClause,forceClause]

theorem forced_family_forces (k : Nat) :
    ∀ a, evalFormula (forcedFamily k) a=true →
      ∀ i∈backdoor (forcedFamily k), a i=true := by
  intro a ha i hi
  rw [forced_family_backdoor] at hi
  obtain ⟨j,hj,rfl⟩ := List.mem_map.mp hi
  have hc : forceClause k j ∈ (forcedFamily k).clauses := by
    unfold forcedFamily
    exact List.mem_append_right _ (List.mem_map.mpr ⟨j,hj,rfl⟩)
  have hp := List.all_eq_true.mp ha (forceClause k j) hc
  simpa [forceClause,evalClause,evalLiteral] using hp

theorem forced_family_exact_leaves (k : Nat) :
    (generate (forcedFamily k)).leaves = 2^k := by
  rw [forced_backdoor_visits_all (forcedFamily k) (forced_family_forces k),
    forced_family_backdoor,List.length_map,List.length_finRange]

theorem forced_family_encoding (k : Nat) :
    (encodeFormula (forcedFamily k)).length ≤ 32*(k+2)^2 := by
  have h := Tseitin.formula_encoding_length (forcedFamily k)
  have hm : (forcedFamily k).clauses.length = 2*k := by
    simp [forcedFamily,Nat.two_mul]
  have hn : (forcedFamily k).width+1=k+2 := rfl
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

#print axioms forced_family_backdoor
#print axioms forced_family_sat
#print axioms forced_family_exact_leaves
#print axioms forced_family_encoding
end RecursiveGenerator
end AXIOM.Hpoly
