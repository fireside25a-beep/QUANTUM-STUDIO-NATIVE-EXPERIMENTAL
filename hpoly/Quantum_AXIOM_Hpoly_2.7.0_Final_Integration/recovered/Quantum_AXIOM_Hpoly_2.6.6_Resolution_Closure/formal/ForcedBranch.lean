import RecursiveBudget
namespace AXIOM.Hpoly
namespace RecursiveGenerator

theorem search_agrees_outside (f : Formula) (xs : List (Fin f.width))
    (b a : Assignment f.width) (h : (search f xs b).witness=some a) :
    compatible f a b xs := by
  induction xs generalizing b with
  | nil =>
    have hs : solveLeaf f b=some a := h
    have hl := solveLeaf_correct f b
    rw [hs] at hl
    exact fun i hi _ => hl.1 i hi
  | cons j xs ih =>
    intro i hi hn
    have hne : i≠j := by
      intro he
      subst i
      exact hn (by simp)
    have hnot : i∉xs := fun hm => hn (by simp [hm])
    cases hl : (search f xs (writeBit b j false)).witness
    · have hr : (search f xs (writeBit b j true)).witness=some a := by simpa [search,hl] using h
      have hh := ih (writeBit b j true) hr i hi hnot
      simpa [writeBit,hne] using hh
    · have hr : (search f xs (writeBit b j false)).witness=some a := by simpa [search,hl] using h
      have hh := ih (writeBit b j false) hr i hi hnot
      simpa [writeBit,hne] using hh

theorem rejected_subtree_visits_all (f : Formula) (xs : List (Fin f.width))
    (b : Assignment f.width) (h : (search f xs b).witness=none) :
    (search f xs b).leaves=2^xs.length := by
  induction xs generalizing b with
  | nil => rfl
  | cons i xs ih =>
    have hl : (search f xs (writeBit b i false)).witness=none := by
      cases he : (search f xs (writeBit b i false)).witness
      · rfl
      · simp [search,he] at h
    have hr : (search f xs (writeBit b i true)).witness=none := by
      simpa [search,hl] using h
    simp [search,hl,ih _ hl,ih _ hr,Nat.pow_succ,Nat.mul_two]

/-- If the remaining marked variables are forced true in every solution,
false-first enumeration visits every leaf. This includes satisfiable
families, not just an UNSAT failure path. -/
theorem forced_true_visits_all (f : Formula) (xs : List (Fin f.width))
    (b : Assignment f.width) (hn : xs.Nodup)
    (hm : ∀ i∈xs,i∈backdoor f)
    (hf : ∀ a, evalFormula f a=true → ∀ i∈xs,a i=true) :
    (search f xs b).leaves=2^xs.length := by
  induction xs generalizing b with
  | nil => rfl
  | cons i xs ih =>
    have hnd := List.nodup_cons.mp hn
    have hmark : i∈backdoor f := hm i (by simp)
    have hl : (search f xs (writeBit b i false)).witness=none := by
      cases he : (search f xs (writeBit b i false)).witness
      · rfl
      · rename_i a
        have ha := search_sound f xs _ a he
        have hc := search_agrees_outside f xs _ a he i hmark hnd.1
        have ht := hf a ha i (by simp)
        simp [writeBit,ht] at hc
    have hlcount := rejected_subtree_visits_all f xs _ hl
    have hr := ih (writeBit b i true) hnd.2
      (fun j hj => hm j (by simp [hj]))
      (fun a ha j hj => hf a ha j (by simp [hj]))
    simp [search,hl,hlcount,hr,Nat.pow_succ,Nat.mul_two]

theorem finRange_nodup (n : Nat) : (List.finRange n).Nodup := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [List.finRange_succ,List.nodup_cons]
    constructor
    · intro hm
      obtain ⟨i,_,he⟩ := List.mem_map.mp hm
      have hv := congrArg Fin.val he
      simp at hv
    · exact List.Pairwise.map Fin.succ (fun a b (h : a≠b) e => h (Fin.succ_inj.mp e)) ih

theorem backdoor_nodup (f : Formula) : (backdoor f).Nodup := by
  unfold backdoor
  exact filter_nodup _ _ (finRange_nodup _)

theorem forced_backdoor_visits_all (f : Formula)
    (h : ∀ a, evalFormula f a=true → ∀ i∈backdoor f,a i=true) :
    (generate f).leaves=2^(backdoor f).length := by
  exact forced_true_visits_all f _ _ (backdoor_nodup f) (fun _ hi => hi) h

#print axioms search_agrees_outside
#print axioms rejected_subtree_visits_all
#print axioms forced_true_visits_all
#print axioms forced_backdoor_visits_all
end RecursiveGenerator
end AXIOM.Hpoly
