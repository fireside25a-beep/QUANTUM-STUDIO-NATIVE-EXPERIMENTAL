import HornCosted
namespace AXIOM.Hpoly
namespace RecursiveGenerator

/-- All positive occurrences except the first in any clause are marked.
Sorting by the full variable range makes the backdoor deterministic and
deduplicated even when a variable is repeated in multiple clauses. -/
def positives {n : Nat} (c : Clause n) : List (Literal n) :=
  c.val.filter (·.positive)
def negatives {n : Nat} (c : Clause n) : List (Fin n) :=
  (c.val.filter (fun l => !l.positive)).map Literal.idx
def candidates (f : Formula) : List (Fin f.width) :=
  f.clauses.flatMap (fun c => ((positives c).drop 1).map Literal.idx)
def backdoor (f : Formula) : List (Fin f.width) :=
  (List.finRange f.width).filter (fun i => (candidates f).contains i)
def marked (f : Formula) (i : Fin f.width) : Bool := (backdoor f).contains i

theorem backdoor_contains_tail (f : Formula) (c : Clause f.width)
    (hc : c ∈ f.clauses) (l : Literal f.width) (hl : l ∈ (positives c).drop 1) :
    marked f l.idx = true := by
  have hm : l.idx ∈ candidates f := by
    apply List.mem_flatMap.mpr
    exact ⟨c,hc,List.mem_map.mpr ⟨l,hl,rfl⟩⟩
  simp [marked,backdoor, Horn.mem_finRange,hm]

/-- A residual clause is either already satisfied by a marked positive
literal, or a Horn rule. Negative literals remain as body variables;
chosen values are fixed by units. -/
def residualClause (f : Formula) (b : Assignment f.width) (c : Clause f.width) :
    Option (Horn.Rule f.width) :=
  if (positives c).any (fun l => marked f l.idx && b l.idx) then none
  else some ⟨negatives c, ((positives c).find? (fun l => !marked f l.idx)).map Literal.idx⟩

def fixRule {n : Nat} (b : Assignment n) (i : Fin n) : Horn.Rule n :=
  if b i then ⟨[], some i⟩ else ⟨[i],none⟩

def residual (f : Formula) (b : Assignment f.width) : List (Horn.Rule f.width) :=
  (backdoor f).map (fixRule b) ++ f.clauses.filterMap (residualClause f b)

def agrees (f : Formula) (a b : Assignment f.width) : Prop :=
  ∀ i ∈ backdoor f, a i=b i

theorem fixed_rule_semantics {n : Nat} (a b : Assignment n) (i : Fin n) :
    Horn.satisfied a (fixRule b i) ↔ a i = b i := by
  unfold fixRule
  cases hb : b i <;> cases ha : a i <;>
    simp [hb,ha,Horn.satisfied,Horn.fires]

theorem positives_or_negatives {n : Nat} (c : Clause n) (a : Assignment n) :
    evalClause a c = true ↔
      (∃ l ∈ positives c, a l.idx = true) ∨
      (∃ i ∈ negatives c, a i = false) := by
  rw [clause_semantics]
  simp only [positives,negatives,List.mem_filter,List.mem_map,Bool.not_eq_true]
  constructor
  · rintro ⟨l,hl,he⟩
    cases hp : l.positive
    · exact Or.inr ⟨l.idx,⟨l,⟨hl,by simp [hp]⟩,rfl⟩,he.trans hp⟩
    · exact Or.inl ⟨l,⟨hl,hp⟩,he.trans hp⟩
  · intro h
    rcases h with ⟨l,⟨hl,hp⟩,he⟩ | ⟨i,⟨l,⟨hl,hp⟩,rfl⟩,he⟩
    · exact ⟨l,hl,he.trans hp.symm⟩
    · exact ⟨l,hl,he.trans (by cases h : l.positive <;> simp_all)⟩

theorem horn_rule_eval {n : Nat} (a : Assignment n) (r : Horn.Rule n) :
    Horn.satisfied a r ↔ (∃ i ∈ r.body, a i=false) ∨
      (∃ h, r.head=some h ∧ a h=true) := by
  unfold Horn.satisfied Horn.fires
  constructor
  · intro h
    cases hb : r.body.all a
    · left
      have hn : ¬ ∀ i ∈ r.body, a i=true := fun hh => by
        have he := List.all_eq_true.mpr hh
        rw [hb] at he
        contradiction
      apply Classical.byContradiction
      intro hc
      apply hn
      intro i hi
      cases hv : a i
      · exact False.elim (hc ⟨i,hi,hv⟩)
      · rfl
    · exact Or.inr (h hb)
  · intro h hb
    rcases h with ⟨i,hi,hfalse⟩ | h
    · have hh := List.all_eq_true.mp hb i hi
      rw [hfalse] at hh
      contradiction
    · exact h

theorem residual_clause_semantics (f : Formula) (a b : Assignment f.width)
    (ha : agrees f a b) (c : Clause f.width) (hc : c ∈ f.clauses) :
    evalClause a c = true ↔
      ∀ r, residualClause f b c = some r → Horn.satisfied a r := by
  rw [positives_or_negatives]
  have hmarked : ∀ l : Literal f.width, marked f l.idx = true → a l.idx=b l.idx := by
    intro l hl
    apply ha l.idx
    simpa [marked] using hl
  have ht : ∀ l ∈ (positives c).drop 1, marked f l.idx = true :=
    fun l hl => backdoor_contains_tail f c hc l hl
  unfold residualClause
  cases he : (positives c).any (fun l => marked f l.idx && b l.idx)
  · simp only [Bool.false_eq_true, ↓reduceIte]
    have hz : ∀ l ∈ positives c, marked f l.idx = true → a l.idx=false := by
      intro l hl hm
      have hb : b l.idx=false := by
        cases h : b l.idx
        · rfl
        · have htrue : (positives c).any (fun l => marked f l.idx && b l.idx) = true :=
            List.any_eq_true.mpr ⟨l,hl,by simp [hm,h]⟩
          rw [he] at htrue
          contradiction
      exact (hmarked l hm).trans hb
    have hu : ∀ l ∈ (positives c).drop 1, a l.idx = false := by
      intro l hl
      exact hz l (List.mem_of_mem_drop hl) (ht l hl)
    let r : Horn.Rule f.width := ⟨negatives c, ((positives c).find? (fun l => !marked f l.idx)).map Literal.idx⟩
    change _ ↔ ∀ r', some r=some r' → Horn.satisfied a r'
    have hfor : (∀ r', some r=some r' → Horn.satisfied a r') ↔ Horn.satisfied a r := by
      constructor
      · intro h; exact h r rfl
      · intro h r' hr; cases Option.some.inj hr; exact h
    rw [hfor,horn_rule_eval]
    have hh : (∃ l ∈ positives c, a l.idx=true) ↔
        (∃ h, r.head=some h ∧ a h=true) := by
      cases hp : positives c with
      | nil => simp [r,hp]
      | cons p ps =>
        have htail : ∀ l ∈ ps, marked f l.idx=true := by simpa [hp] using ht
        have htailFalse : ∀ l ∈ ps, a l.idx=false := by simpa [hp] using hu
        have hfind : ps.find? (fun l => !marked f l.idx) = none := by
          apply List.find?_eq_none.mpr
          intro l hl
          simp [htail l hl]
        have hpos : (∃ l ∈ p::ps, a l.idx=true) ↔ a p.idx=true := by
          constructor
          · rintro ⟨l,hl,hv⟩
            rw [List.mem_cons] at hl
            rcases hl with rfl | hm
            · exact hv
            · have := htailFalse l hm
              simp_all
          · intro h
            exact ⟨p,by simp,h⟩
        rw [hpos]
        cases hm : marked f p.idx
        · simp [r,hp,hm,hfind]
        · have hfalse := hz p (by simp [hp]) hm
          simp [r,hp,hm,hfind,hfalse]
    change ((∃ l ∈ positives c, a l.idx=true) ∨ _) ↔ _ ∨ _
    rw [hh]
    exact or_comm
  · obtain ⟨l,hl,hpred⟩ := List.any_eq_true.mp he
    have hh : marked f l.idx=true ∧ b l.idx=true := by simpa only [Bool.and_eq_true] using hpred
    constructor
    · intro _ r hr
      simp at hr
    · intro _
      exact Or.inl ⟨l,hl,(hmarked l hh.1).trans hh.2⟩

/-- The exact branch decomposition: a model of the Horn residual is a
model of the original formula with the selected bits, and conversely. -/
theorem residual_equivalence (f : Formula) (b a : Assignment f.width) :
    Horn.model a (residual f b) ↔ agrees f a b ∧ evalFormula f a=true := by
  unfold Horn.model residual
  constructor
  · intro h
    have hag : agrees f a b := by
      intro i hi
      apply (fixed_rule_semantics a b i).1
      apply h
      exact List.mem_append_left _ (List.mem_map.mpr ⟨i,hi,rfl⟩)
    refine ⟨hag,?_⟩
    apply List.all_eq_true.mpr
    intro c hc
    apply (residual_clause_semantics f a b hag c hc).2
    intro r hr
    apply h
    apply List.mem_append_right
    exact List.mem_filterMap.mpr ⟨c,hc,hr⟩
  · rintro ⟨ha,hf⟩ r hr
    rw [List.mem_append] at hr
    rcases hr with hr | hr
    · obtain ⟨i,hi,rfl⟩ := List.mem_map.mp hr
      exact (fixed_rule_semantics a b i).2 (ha i hi)
    · obtain ⟨c,hc,hcr⟩ := List.mem_filterMap.mp hr
      exact (residual_clause_semantics f a b ha c hc).1
        (List.all_eq_true.mp hf c hc) r hcr

#print axioms residual_clause_semantics
#print axioms residual_equivalence
end RecursiveGenerator
end AXIOM.Hpoly
