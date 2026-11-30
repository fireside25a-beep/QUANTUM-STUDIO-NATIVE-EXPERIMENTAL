import FinalGenerator
namespace AXIOM.Hpoly
namespace BinaryProjection

/-- Slots may be empty; (none,none) is contradiction. Ordered pairs are
used to make canonical finite representation and bounds explicit. -/
abbrev BClause (n : Nat) := Option (Literal n) × Option (Literal n)
abbrev BinaryCNF (n : Nat) := List (BClause n)

def evalSlot {n : Nat} (a : Assignment n) : Option (Literal n) → Bool
  | none => false
  | some l => evalLiteral a l
def evalB {n : Nat} (a : Assignment n) (c : BClause n) : Bool :=
  evalSlot a c.1 || evalSlot a c.2
def models {n : Nat} (a : Assignment n) (cs : BinaryCNF n) : Prop :=
  ∀ c∈cs, evalB a c=true

def slotIs {n : Nat} (x : Fin n) (b : Bool) : Option (Literal n) → Bool
  | none => false
  | some l => decide (l.idx=x) && (l.positive == b)
def has {n : Nat} (x : Fin n) (b : Bool) (c : BClause n) : Bool :=
  slotIs x b c.1 || slotIs x b c.2
def eraseSlot {n : Nat} (x : Fin n) : Option (Literal n) → Option (Literal n)
  | none => none
  | some l => if l.idx=x then none else some l
def remaining {n : Nat} (x : Fin n) (c : BClause n) : Option (Literal n) :=
  (eraseSlot x c.1).or (eraseSlot x c.2)
def untouched {n : Nat} (x : Fin n) (c : BClause n) : Bool :=
  !has x true c && !has x false c
def positive {n : Nat} (x : Fin n) (c : BClause n) : Bool :=
  has x true c && !has x false c
def negative {n : Nat} (x : Fin n) (c : BClause n) : Bool :=
  has x false c && !has x true c

def posRemainders {n : Nat} (x : Fin n) (cs : BinaryCNF n) : List (Option (Literal n)) :=
  (cs.filter (positive x)).map (remaining x)
def negRemainders {n : Nat} (x : Fin n) (cs : BinaryCNF n) : List (Option (Literal n)) :=
  (cs.filter (negative x)).map (remaining x)
def rawProject {n : Nat} (x : Fin n) (cs : BinaryCNF n) : BinaryCNF n :=
  (cs.filter (untouched x)) ++
    (posRemainders x cs).flatMap (fun p => (negRemainders x cs).map (fun q => (p,q)))

-- A clause's semantics under a bit update is completely local.
theorem evalSlot_update {n : Nat} (a : Assignment n) (x : Fin n) (b : Bool)
    (s : Option (Literal n)) :
    evalSlot (RecursiveGenerator.writeBit a x b) s =
      (slotIs x b s || evalSlot a (eraseSlot x s)) := by
  cases s with
  | none => rfl
  | some l =>
    by_cases h : l.idx=x
    · subst x; cases b <;> cases l.positive <;> simp_all [evalSlot,evalLiteral,slotIs,eraseSlot,RecursiveGenerator.writeBit]
    · simp [evalSlot,evalLiteral,slotIs,eraseSlot,RecursiveGenerator.writeBit,h]

theorem eraseSlot_none_for_hit {n : Nat} (x : Fin n) (b : Bool) (s : Option (Literal n))
    (h : slotIs x b s=true) : eraseSlot x s=none := by
  cases s with
  | none => contradiction
  | some l =>
    have he : l.idx=x := by
      simp [slotIs] at h
      exact h.1
    simp [eraseSlot,he]

theorem evalSlot_or_none {n : Nat} (a : Assignment n) (s t : Option (Literal n))
    (h : s=none ∨ t=none) :
    evalSlot a (s.or t)= (evalSlot a s || evalSlot a t) := by
  rcases h with rfl | rfl
  · rfl
  · cases s <;> simp [evalSlot]

theorem remainder_eval {n : Nat} (a : Assignment n) (x : Fin n) (c : BClause n)
    (h : has x true c=true ∨ has x false c=true) :
    evalSlot a (remaining x c) =
      (evalSlot a (eraseSlot x c.1) || evalSlot a (eraseSlot x c.2)) := by
  apply evalSlot_or_none
  rcases h with hp | hn
  · simp only [has,Bool.or_eq_true] at hp
    exact hp.imp (eraseSlot_none_for_hit x true _) (eraseSlot_none_for_hit x true _)
  · simp only [has,Bool.or_eq_true] at hn
    exact hn.imp (eraseSlot_none_for_hit x false _) (eraseSlot_none_for_hit x false _)

theorem hit_update {n : Nat} (a : Assignment n) (x : Fin n) (b : Bool) (c : BClause n)
    (h : has x true c=true ∨ has x false c=true) :
    evalB (RecursiveGenerator.writeBit a x b) c =
      (has x b c || evalSlot a (remaining x c)) := by
  simp only [evalB,evalSlot_update,has,remainder_eval a x c h]
  cases slotIs x b c.1 <;> cases slotIs x b c.2 <;>
    cases evalSlot a (eraseSlot x c.1) <;> cases evalSlot a (eraseSlot x c.2) <;> rfl

theorem no_hit_slot {n : Nat} (x : Fin n) (s : Option (Literal n))
    (ht : slotIs x true s=false) (hf : slotIs x false s=false) :
    eraseSlot x s=s := by
  cases s with
  | none => rfl
  | some l =>
    by_cases h : l.idx=x
    · cases l.positive <;> simp_all [slotIs]
    · simp [eraseSlot,h]

theorem untouched_update {n : Nat} (a : Assignment n) (x : Fin n) (b : Bool) (c : BClause n)
    (ht : untouched x c=true) :
    evalB (RecursiveGenerator.writeBit a x b) c=evalB a c := by
  have hh : has x true c=false ∧ has x false c=false := by
    simpa [untouched] using ht
  have h1 : slotIs x true c.1=false ∧ slotIs x true c.2=false := by
    simpa [has] using hh.1
  have h2 : slotIs x false c.1=false ∧ slotIs x false c.2=false := by
    simpa [has] using hh.2
  simp only [evalB,evalSlot_update,no_hit_slot x c.1 h1.1 h2.1,no_hit_slot x c.2 h1.2 h2.2]
  cases b <;> simp_all

theorem positive_update {n : Nat} (a : Assignment n) (x : Fin n) (b : Bool) (c : BClause n)
    (h : positive x c=true) :
    evalB (RecursiveGenerator.writeBit a x b) c = (b || evalSlot a (remaining x c)) := by
  have hh : has x true c=true ∧ has x false c=false := by simpa [positive] using h
  rw [hit_update a x b c (Or.inl hh.1)]
  cases b <;> simp [hh.1,hh.2]

theorem negative_update {n : Nat} (a : Assignment n) (x : Fin n) (b : Bool) (c : BClause n)
    (h : negative x c=true) :
    evalB (RecursiveGenerator.writeBit a x b) c = (!b || evalSlot a (remaining x c)) := by
  have hh : has x false c=true ∧ has x true c=false := by simpa [negative] using h
  rw [hit_update a x b c (Or.inr hh.1)]
  cases b <;> simp [hh.1,hh.2]

theorem taut_update {n : Nat} (a : Assignment n) (x : Fin n) (b : Bool) (c : BClause n)
    (ht : has x true c=true) (hf : has x false c=true) :
    evalB (RecursiveGenerator.writeBit a x b) c=true := by
  rw [hit_update a x b c (Or.inl ht)]
  cases b <;> simp [ht,hf]

/-- Projection is exact for arbitrary binary clauses, including units,
empty clauses, doubles and tautologies. No branch on both values is required. -/
def recoverBit {n : Nat} (a : Assignment n) (x : Fin n) (cs : BinaryCNF n) : Bool :=
  (posRemainders x cs).any (fun p => !evalSlot a p)

theorem raw_project_forward {n : Nat} (a : Assignment n) (x : Fin n)
    (cs : BinaryCNF n) (b : Bool)
    (h : models (RecursiveGenerator.writeBit a x b) cs) :
    models a (rawProject x cs) := by
  intro c hc
  rw [rawProject,List.mem_append] at hc
  rcases hc with hc | hc
  · obtain ⟨hm,hu⟩ := List.mem_filter.mp hc
    rw [← untouched_update a x b c hu]
    exact h c hm
  · obtain ⟨p,hp,hc⟩ := List.mem_flatMap.mp hc
    obtain ⟨q,hq,rfl⟩ := List.mem_map.mp hc
    obtain ⟨cp,hcp,rfl⟩ := List.mem_map.mp hp
    obtain ⟨cq,hcq,rfl⟩ := List.mem_map.mp hq
    obtain ⟨hp,hpp⟩ := List.mem_filter.mp hcp
    obtain ⟨hq,hqn⟩ := List.mem_filter.mp hcq
    have h1 := h cp hp
    have h2 := h cq hq
    rw [positive_update a x b cp hpp] at h1
    rw [negative_update a x b cq hqn] at h2
    cases b <;> simp_all [evalB]

theorem raw_project_backward {n : Nat} (a : Assignment n) (x : Fin n)
    (cs : BinaryCNF n) (h : models a (rawProject x cs)) :
    models (RecursiveGenerator.writeBit a x (recoverBit a x cs)) cs := by
  intro c hc
  let b := recoverBit a x cs
  cases ht : has x true c <;> cases hf : has x false c
  · have hu : untouched x c=true := by simp [untouched,ht,hf]
    rw [untouched_update a x b c hu]
    exact h c (List.mem_append_left _ (List.mem_filter.mpr ⟨hc,hu⟩))
  · have hn : negative x c=true := by simp [negative,ht,hf]
    rw [negative_update a x b c hn]
    cases hb : b
    · rfl
    · have he : recoverBit a x cs=true := hb
      obtain ⟨p,hp,hfalse⟩ := List.any_eq_true.mp he
      have hq : remaining x c ∈ negRemainders x cs :=
        List.mem_map.mpr ⟨c,List.mem_filter.mpr ⟨hc,hn⟩,rfl⟩
      have hres : (p,remaining x c) ∈ rawProject x cs := by
        apply List.mem_append_right
        exact List.mem_flatMap.mpr ⟨p,hp,List.mem_map.mpr ⟨remaining x c,hq,rfl⟩⟩
      have hr := h _ hres
      have hzero : evalSlot a p=false := by simpa using hfalse
      simpa [evalB,hzero] using hr
  · have hp : positive x c=true := by simp [positive,ht,hf]
    rw [positive_update a x b c hp]
    cases hb : b
    · have hfalse : recoverBit a x cs=false := hb
      have hm : remaining x c∈posRemainders x cs :=
        List.mem_map.mpr ⟨c,List.mem_filter.mpr ⟨hc,hp⟩,rfl⟩
      cases he : evalSlot a (remaining x c)
      · have hh : recoverBit a x cs=true := List.any_eq_true.mpr ⟨_,hm,by simp [he]⟩
        rw [hfalse] at hh
        contradiction
      · rfl
    · rfl
  · exact taut_update a x b c ht hf

#print axioms raw_project_forward
#print axioms raw_project_backward
end BinaryProjection
end AXIOM.Hpoly
