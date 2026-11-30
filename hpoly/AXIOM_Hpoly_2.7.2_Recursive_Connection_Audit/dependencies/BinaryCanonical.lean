import BinaryProjection
namespace AXIOM.Hpoly
namespace BinaryProjection

def slots (n : Nat) : List (Option (Literal n)) :=
  none :: (List.finRange n).flatMap (fun i => [some ⟨i,false⟩,some ⟨i,true⟩])
def clauseSpace (n : Nat) : BinaryCNF n :=
  (slots n).flatMap (fun p => (slots n).map (fun q => (p,q)))

theorem slot_mem {n : Nat} (p : Option (Literal n)) : p∈slots n := by
  cases p with
  | none => simp [slots]
  | some l =>
    unfold slots
    apply List.mem_cons_of_mem
    apply List.mem_flatMap.mpr
    refine ⟨l.idx,Horn.mem_finRange l.idx,?_⟩
    cases l with
    | mk idx pol => cases pol <;> simp
theorem clauseSpace_mem {n : Nat} (p : BClause n) : p∈clauseSpace n := by
  exact List.mem_flatMap.mpr ⟨p.1,slot_mem _,List.mem_map.mpr ⟨p.2,slot_mem _,rfl⟩⟩

def canonical {n : Nat} (cs : BinaryCNF n) : BinaryCNF n :=
  (clauseSpace n).filter (fun c => decide (c∈cs))

theorem canonical_mem {n : Nat} (cs : BinaryCNF n) (c : BClause n) :
    c∈canonical cs ↔ c∈cs := by
  simp [canonical,clauseSpace_mem]
theorem canonical_models {n : Nat} (a : Assignment n) (cs : BinaryCNF n) :
    models a (canonical cs) ↔ models a cs := by
  simp [models,canonical_mem]

theorem length_flatMap_constant {α β : Type} (xs : List α) (f : α→List β) (k : Nat)
    (h : ∀ x∈xs,(f x).length=k) : (xs.flatMap f).length=xs.length*k := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    simp only [List.flatMap_cons,List.length_append,List.length_cons,Nat.add_mul,Nat.one_mul]
    rw [h x (by simp),ih (fun y hy => h y (by simp [hy])),Nat.add_comm]

theorem slots_length (n : Nat) : (slots n).length=2*n+1 := by
  unfold slots
  rw [List.length_cons,length_flatMap_constant _ _ 2 (by intro; simp),List.length_finRange]
  omega

theorem clauseSpace_length (n : Nat) : (clauseSpace n).length=(2*n+1)^2 := by
  unfold clauseSpace
  rw [length_flatMap_constant _ _ (slots n).length (by intro; simp),slots_length,Nat.pow_two]

theorem canonical_length {n : Nat} (cs : BinaryCNF n) :
    (canonical cs).length≤(2*n+1)^2 := by
  unfold canonical
  exact Nat.le_trans (List.length_filter_le _ _) (by rw [clauseSpace_length];exact Nat.le_refl _)

def project {n : Nat} (x : Fin n) (cs : BinaryCNF n) : BinaryCNF n :=
  canonical (rawProject x cs)

theorem project_forward {n : Nat} (a : Assignment n) (x : Fin n) (cs : BinaryCNF n) (b : Bool)
    (h : models (RecursiveGenerator.writeBit a x b) cs) :
    models a (project x cs) :=
  (canonical_models _ _).2 (raw_project_forward a x cs b h)

theorem project_backward {n : Nat} (a : Assignment n) (x : Fin n) (cs : BinaryCNF n)
    (h : models a (project x cs)) :
    models (RecursiveGenerator.writeBit a x (recoverBit a x cs)) cs :=
  raw_project_backward a x cs ((canonical_models _ _).1 h)

def supportSlot {n : Nat} (xs : List (Fin n)) (s : Option (Literal n)) : Prop :=
  ∀ l,s=some l → l.idx∈xs
def supportClause {n : Nat} (xs : List (Fin n)) (c : BClause n) : Prop :=
  supportSlot xs c.1 ∧ supportSlot xs c.2
def supported {n : Nat} (xs : List (Fin n)) (cs : BinaryCNF n) : Prop :=
  ∀ c∈cs,supportClause xs c

theorem eraseSlot_some {n : Nat} (x : Fin n) (s : Option (Literal n)) (l : Literal n)
    (h : eraseSlot x s=some l) : s=some l ∧ l.idx≠x := by
  cases s with
  | none => contradiction
  | some u =>
    by_cases hn : u.idx=x
    · simp [eraseSlot,hn] at h
    · have he : u=l := by simpa [eraseSlot,hn] using h
      subst u
      exact ⟨rfl,hn⟩

theorem remaining_some {n : Nat} (x : Fin n) (c : BClause n) (l : Literal n)
    (h : remaining x c=some l) :
    (c.1=some l ∨ c.2=some l) ∧ l.idx≠x := by
  unfold remaining at h
  cases h1 : eraseSlot x c.1
  · have h2 : eraseSlot x c.2=some l := by simpa [h1] using h
    have he := eraseSlot_some x _ _ h2
    exact ⟨Or.inr he.1,he.2⟩
  · have h2 : eraseSlot x c.1=some l := by simpa [h1] using h
    have he := eraseSlot_some x _ _ h2
    exact ⟨Or.inl he.1,he.2⟩

theorem remaining_supported {n : Nat} (x : Fin n) (xs : List (Fin n)) (c : BClause n)
    (hc : supportClause (x::xs) c) :
    supportSlot xs (remaining x c) := by
  intro l hl
  obtain ⟨hm,hn⟩ := remaining_some x c l hl
  have h : l.idx∈x::xs := by
    rcases hm with h | h
    · exact hc.1 l h
    · exact hc.2 l h
  simpa [hn] using h

theorem untouched_supported {n : Nat} (x : Fin n) (xs : List (Fin n)) (c : BClause n)
    (hc : supportClause (x::xs) c) (hu : untouched x c=true) :
    supportClause xs c := by
  have hh : has x true c=false ∧ has x false c=false := by simpa [untouched] using hu
  have h1 : slotIs x true c.1=false ∧ slotIs x true c.2=false := by simpa [has] using hh.1
  have h2 : slotIs x false c.1=false ∧ slotIs x false c.2=false := by simpa [has] using hh.2
  constructor
  · intro l hl
    have he := no_hit_slot x c.1 h1.1 h2.1
    rw [hl] at he
    have hn := (eraseSlot_some x (some l) l he).2
    simpa [hn] using hc.1 l hl
  · intro l hl
    have he := no_hit_slot x c.2 h1.2 h2.2
    rw [hl] at he
    have hn := (eraseSlot_some x (some l) l he).2
    simpa [hn] using hc.2 l hl

theorem project_supported {n : Nat} (x : Fin n) (xs : List (Fin n)) (cs : BinaryCNF n)
    (hc : supported (x::xs) cs) : supported xs (project x cs) := by
  intro c h
  have hraw := (canonical_mem _ _).1 h
  rw [rawProject,List.mem_append] at hraw
  rcases hraw with h | h
  · obtain ⟨hm,hu⟩ := List.mem_filter.mp h
    exact untouched_supported x xs c (hc c hm) hu
  · obtain ⟨p,hp,he⟩ := List.mem_flatMap.mp h
    obtain ⟨q,hq,rfl⟩ := List.mem_map.mp he
    obtain ⟨cp,hcp,rfl⟩ := List.mem_map.mp hp
    obtain ⟨cq,hcq,rfl⟩ := List.mem_map.mp hq
    exact ⟨remaining_supported x xs cp (hc cp (List.mem_filter.mp hcp).1),
      remaining_supported x xs cq (hc cq (List.mem_filter.mp hcq).1)⟩

theorem supported_all {n : Nat} (cs : BinaryCNF n) : supported (List.finRange n) cs := by
  intro c hc
  exact ⟨fun l _ => Horn.mem_finRange l.idx,fun l _ => Horn.mem_finRange l.idx⟩

/-- Recursive quantifier elimination, not assignment enumeration.
One projected problem per variable; back-substitution recovers a model. -/
def solveRec {n : Nat} : List (Fin n) → BinaryCNF n → Option (Assignment n)
  | [],cs => if cs.all (evalB (fun _ => false)) then some (fun _ => false) else none
  | x::xs,cs =>
    match solveRec xs (project x cs) with
    | none => none
    | some a => some (RecursiveGenerator.writeBit a x (recoverBit a x cs))

theorem empty_support_no_dependence {n : Nat} (a b : Assignment n) (c : BClause n)
    (h : supportClause [] c) : evalB a c=evalB b c := by
  obtain ⟨u,v⟩ := c
  cases u <;> cases v
  · rfl
  · exfalso; simpa using (h.2 _ rfl)
  · exfalso; simpa using (h.1 _ rfl)
  · exfalso; simpa using (h.1 _ rfl)

theorem solveRec_correct {n : Nat} (xs : List (Fin n)) (cs : BinaryCNF n)
    (hs : supported xs cs) :
    match solveRec xs cs with
    | some a => models a cs
    | none => ¬∃ a,models a cs := by
  induction xs generalizing cs with
  | nil =>
    cases he : cs.all (evalB (fun _ => false))
    · simp only [solveRec,he,Bool.false_eq_true,↓reduceIte]
      rintro ⟨a,ha⟩
      have hh : cs.all (evalB (fun _ => false))=true := by
        apply List.all_eq_true.mpr
        intro c hc
        rw [empty_support_no_dependence _ a c (hs c hc)]
        exact ha c hc
      rw [he] at hh
      contradiction
    · simp only [solveRec,he,↓reduceIte]
      exact List.all_eq_true.mp he
  | cons x xs ih =>
    have hp := ih (project x cs) (project_supported x xs cs hs)
    simp only [solveRec]
    cases he : solveRec xs (project x cs) with
    | some a =>
      rw [he] at hp
      exact project_backward a x cs hp
    | none =>
      rw [he] at hp
      rintro ⟨a,ha⟩
      apply hp
      refine ⟨a,project_forward a x cs (a x) ?_⟩
      have hh : RecursiveGenerator.writeBit a x (a x)=a := by
        funext i
        by_cases he : i=x <;> simp [RecursiveGenerator.writeBit,he]
      rw [hh]
      exact ha

def solve {n : Nat} (cs : BinaryCNF n) : Option (Assignment n) :=
  solveRec (List.finRange n) (canonical cs)

theorem solve_correct {n : Nat} (cs : BinaryCNF n) :
    match solve cs with
    | some a => models a cs
    | none => ¬∃ a,models a cs := by
  have h := solveRec_correct (List.finRange n) (canonical cs) (supported_all _)
  unfold solve
  cases he : solveRec (List.finRange n) (canonical cs) with
  | some a => rw [he] at h; exact (canonical_models _ _).1 h
  | none =>
    rw [he] at h
    rintro ⟨a,ha⟩
    exact h ⟨a,(canonical_models _ _).2 ha⟩

#print axioms canonical_models
#print axioms canonical_length
#print axioms project_supported
#print axioms solve_correct
end BinaryProjection
end AXIOM.Hpoly
