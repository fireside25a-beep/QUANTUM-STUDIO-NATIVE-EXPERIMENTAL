import BinaryResource
namespace AXIOM.Hpoly
namespace BinaryProjection

/-- One marked variable is sufficient to reduce each width-three clause
to width at most two, after substituting the marked assignment. -/
def ternaryCandidates (f : Formula) : List (Fin f.width) :=
  f.clauses.filterMap (fun c =>
    if c.val.length=3 then c.val.head?.map Literal.idx else none)
def ternaryBackdoor (f : Formula) : List (Fin f.width) :=
  (List.finRange f.width).filter (fun i => (ternaryCandidates f).contains i)
def selected (f : Formula) (i : Fin f.width) : Bool :=
  (ternaryBackdoor f).contains i

theorem selected_head (f : Formula) (c : Clause f.width)
    (hc : c∈f.clauses) (h3 : c.val.length=3) (l : Literal f.width)
    (hl : c.val.head?=some l) :
    selected f l.idx=true := by
  have hm : l.idx∈ternaryCandidates f := by
    apply List.mem_filterMap.mpr
    exact ⟨c,hc,by simp [h3,hl]⟩
  simp [selected,ternaryBackdoor,Horn.mem_finRange,hm]

def freeLits (f : Formula) (c : Clause f.width) : List (Literal f.width) :=
  c.val.filter (fun l => !selected f l.idx)
def selectedTrue (f : Formula) (b : Assignment f.width) (c : Clause f.width) : Bool :=
  c.val.any (fun l => selected f l.idx && evalLiteral b l)

theorem free_lits_binary (f : Formula) (c : Clause f.width) (hc : c∈f.clauses) :
    (freeLits f c).length≤2 := by
  by_cases h3 : c.val.length=3
  · cases he : c.val with
    | nil => simp [he] at h3
    | cons l ls =>
      have hh : c.val.head?=some l := by simp [he]
      have hm := selected_head f c hc h3 l hh
      unfold freeLits
      rw [he,List.filter_cons]
      simp only [hm,Bool.not_true,Bool.false_eq_true,↓reduceIte]
      have hb := List.length_filter_le (fun l : Literal f.width => !selected f l.idx) ls
      simp [he] at h3
      omega
  · have hp := List.length_filter_le (fun l : Literal f.width => !selected f l.idx) c.val
    have hb := c.property
    unfold freeLits
    omega

def residualBinaryClause (f : Formula) (b : Assignment f.width) (c : Clause f.width) :
    Option (BClause f.width) :=
  if selectedTrue f b c then none
  else some ((freeLits f c)[0]?,(freeLits f c)[1]?)

def fixedSlot {n : Nat} (b : Assignment n) (i : Fin n) : BClause n :=
  (some ⟨i,b i⟩,none)
def binaryResidual (f : Formula) (b : Assignment f.width) : BinaryCNF f.width :=
  (ternaryBackdoor f).map (fixedSlot b) ++ f.clauses.filterMap (residualBinaryClause f b)
def agreesT (f : Formula) (a b : Assignment f.width) : Prop :=
  ∀ i∈ternaryBackdoor f,a i=b i

theorem fixedSlot_semantics {n : Nat} (a b : Assignment n) (i : Fin n) :
    evalB a (fixedSlot b i)=true ↔ a i=b i := by
  simp [fixedSlot,evalB,evalSlot,evalLiteral]

theorem eval_pair_of_list {n : Nat} (a : Assignment n) (ls : List (Literal n))
    (h : ls.length≤2) :
    evalB a (ls[0]?,ls[1]?)=ls.any (evalLiteral a) := by
  cases ls with
  | nil => rfl
  | cons x xs =>
    cases xs with
    | nil => simp [evalB,evalSlot]
    | cons y ys =>
      cases ys with
      | nil => simp [evalB,evalSlot]
      | cons z zs => simp at h

theorem selected_clause_semantics (f : Formula) (a b : Assignment f.width)
    (ha : agreesT f a b) (c : Clause f.width) :
    evalClause a c=true ↔ selectedTrue f b c=true ∨ (freeLits f c).any (evalLiteral a)=true := by
  unfold evalClause selectedTrue freeLits
  simp only [List.any_eq_true,List.mem_filter,Bool.not_eq_true,Bool.and_eq_true]
  constructor
  · rintro ⟨l,hl,hv⟩
    cases hm : selected f l.idx
    · exact Or.inr ⟨l,⟨hl,by simp [hm]⟩,hv⟩
    · left
      have he : a l.idx=b l.idx := ha l.idx (by simpa [selected] using hm)
      exact ⟨l,hl,hm,by simpa [evalLiteral,← he] using hv⟩
  · rintro (⟨l,hl,hm,hv⟩ | ⟨l,⟨hl,hm⟩,hv⟩)
    · have he : a l.idx=b l.idx := ha l.idx (by simpa [selected] using hm)
      exact ⟨l,hl,by simpa [evalLiteral,he] using hv⟩
    · exact ⟨l,hl,hv⟩

theorem residual_binary_clause_correct (f : Formula) (a b : Assignment f.width)
    (ha : agreesT f a b) (c : Clause f.width) (hc : c∈f.clauses) :
    evalClause a c=true ↔ ∀ r,residualBinaryClause f b c=some r → evalB a r=true := by
  rw [selected_clause_semantics f a b ha c]
  unfold residualBinaryClause
  cases h : selectedTrue f b c
  · simp only [Bool.false_eq_true,false_or,↓reduceIte,Option.some.injEq]
    constructor
    · intro he r hr
      subst r
      rw [eval_pair_of_list a _ (free_lits_binary f c hc)]
      exact he
    · intro he
      have hh := he _ rfl
      rw [eval_pair_of_list a _ (free_lits_binary f c hc)] at hh
      exact hh
  · simp

theorem binary_residual_equivalence (f : Formula) (a b : Assignment f.width) :
    models a (binaryResidual f b) ↔ agreesT f a b ∧ evalFormula f a=true := by
  unfold models binaryResidual
  constructor
  · intro h
    have hag : agreesT f a b := by
      intro i hi
      apply (fixedSlot_semantics a b i).1
      exact h _ (List.mem_append_left _ (List.mem_map.mpr ⟨i,hi,rfl⟩))
    refine ⟨hag,?_⟩
    apply List.all_eq_true.mpr
    intro c hc
    apply (residual_binary_clause_correct f a b hag c hc).2
    intro r hr
    exact h r (List.mem_append_right _ (List.mem_filterMap.mpr ⟨c,hc,hr⟩))
  · rintro ⟨ha,hf⟩ r hr
    rw [List.mem_append] at hr
    rcases hr with hr | hr
    · obtain ⟨i,hi,rfl⟩ := List.mem_map.mp hr
      exact (fixedSlot_semantics a b i).2 (ha i hi)
    · obtain ⟨c,hc,hcr⟩ := List.mem_filterMap.mp hr
      exact (residual_binary_clause_correct f a b ha c hc).1
        (List.all_eq_true.mp hf c hc) r hcr

def solveLeaf (f : Formula) (b : Assignment f.width) : Option (Assignment f.width) :=
  solve (binaryResidual f b)

theorem solveLeaf_correct (f : Formula) (b : Assignment f.width) :
    match solveLeaf f b with
    | some a => agreesT f a b ∧ evalFormula f a=true
    | none => ¬∃ a,agreesT f a b ∧ evalFormula f a=true := by
  have h := solve_correct (binaryResidual f b)
  unfold solveLeaf
  cases he : solve (binaryResidual f b) with
  | some a => rw [he] at h; exact (binary_residual_equivalence f a b).1 h
  | none =>
    rw [he] at h
    rintro ⟨a,ha⟩
    exact h ⟨a,(binary_residual_equivalence f a b).2 ha⟩

open RecursiveGenerator (writeBit forcedUnit SearchResult)

def freeTernary (f : Formula) : List (Fin f.width) :=
  (ternaryBackdoor f).filter (fun i => !forcedUnit f i)

def searchT (f : Formula) : List (Fin f.width) → Assignment f.width → SearchResult f.width
  | [],b => ⟨solveLeaf f b,1⟩
  | i::xs,b =>
    let l := searchT f xs (writeBit b i false)
    match l.witness with
    | some _ => l
    | none =>
      let r := searchT f xs (writeBit b i true)
      ⟨r.witness,l.leaves+r.leaves⟩

def compatibleT (f : Formula) (a b : Assignment f.width) (xs : List (Fin f.width)) : Prop :=
  ∀ i∈ternaryBackdoor f,i∉xs → a i=b i

theorem compatibleT_step (f : Formula) (a b : Assignment f.width)
    (i : Fin f.width) (xs : List (Fin f.width))
    (h : compatibleT f a b (i::xs)) :
    compatibleT f a (writeBit b i (a i)) xs := by
  intro j hj hn
  by_cases he : j=i
  · subst j; simp [writeBit]
  · have hnot : j∉i::xs := by simp [he,hn]
    simp [writeBit,he,h j hj hnot]

theorem searchT_sound (f : Formula) (xs : List (Fin f.width)) (b a : Assignment f.width)
    (h : (searchT f xs b).witness=some a) :
    evalFormula f a=true := by
  induction xs generalizing b with
  | nil =>
    have he : solveLeaf f b=some a := h
    have hh := solveLeaf_correct f b
    rw [he] at hh
    exact hh.2
  | cons i xs ih =>
    cases he : (searchT f xs (writeBit b i false)).witness
    · exact ih (writeBit b i true) (by simpa [searchT,he] using h)
    · exact ih (writeBit b i false) (by simpa [searchT,he] using h)

theorem searchT_complete (f : Formula) (xs : List (Fin f.width)) (b a : Assignment f.width)
    (ha : evalFormula f a=true) (hc : compatibleT f a b xs) :
    (searchT f xs b).witness.isSome=true := by
  induction xs generalizing b with
  | nil =>
    have hl := solveLeaf_correct f b
    cases he : solveLeaf f b with
    | some z => simp [searchT,he]
    | none =>
      rw [he] at hl
      exact False.elim (hl ⟨a,fun i hi => hc i hi (by simp),ha⟩)
  | cons i xs ih =>
    have hh := compatibleT_step f a b i xs hc
    cases hb : a i
    · rw [hb] at hh
      have hl := ih (writeBit b i false) hh
      cases he : (searchT f xs (writeBit b i false)).witness with
      | none => simp [he] at hl
      | some z => simp [searchT,he]
    · rw [hb] at hh
      have hr := ih (writeBit b i true) hh
      cases he : (searchT f xs (writeBit b i false)).witness with
      | none => simpa [searchT,he] using hr
      | some z => simp [searchT,he]

theorem searchT_bound (f : Formula) (xs : List (Fin f.width)) (b : Assignment f.width) :
    0<(searchT f xs b).leaves ∧ (searchT f xs b).leaves≤2^xs.length := by
  induction xs generalizing b with
  | nil => simp [searchT]
  | cons i xs ih =>
    have hl := ih (writeBit b i false)
    have hr := ih (writeBit b i true)
    cases he : (searchT f xs (writeBit b i false)).witness <;>
      simp only [searchT,he,List.length_cons,Nat.pow_succ] <;> omega

def generateT (f : Formula) : SearchResult f.width :=
  searchT f (freeTernary f) (forcedUnit f)

theorem generateT_correct (f : Formula) :
    match (generateT f).witness with
    | some a => evalFormula f a=true
    | none => ¬Satisfiable f := by
  cases he : (generateT f).witness with
  | some a => exact searchT_sound f _ _ a he
  | none =>
    intro hs
    obtain ⟨a,ha⟩ := hs
    have hc : compatibleT f a (forcedUnit f) (freeTernary f) := by
      intro i hi hn
      cases hf : forcedUnit f i
      · have hm : i∈freeTernary f := by simp [freeTernary,hi,hf]
        exact False.elim (hn hm)
      · exact RecursiveGenerator.forcedUnit_sound f a ha i hf
    have h := searchT_complete f _ _ a ha hc
    change (generateT f).witness.isSome=true at h
    simp [he] at h

#print axioms free_lits_binary
#print axioms binary_residual_equivalence
#print axioms generateT_correct
#print axioms searchT_bound
end BinaryProjection
end AXIOM.Hpoly
