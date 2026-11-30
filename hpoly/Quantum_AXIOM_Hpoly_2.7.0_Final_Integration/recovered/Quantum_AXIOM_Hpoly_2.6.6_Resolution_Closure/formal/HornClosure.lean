import Complexity
namespace AXIOM.Hpoly.Horn
open AXIOM.Hpoly
structure Rule (n : Nat) where
  body : List (Fin n)
  head : Option (Fin n)
def fires {n : Nat} (a : Assignment n) (r : Rule n) : Bool :=
  r.body.all a
def satisfied {n : Nat} (a : Assignment n) (r : Rule n) : Prop :=
  fires a r = true → ∃ h, r.head = some h ∧ a h = true
def model {n : Nat} (a : Assignment n) (rs : List (Rule n)) : Prop :=
  ∀ r ∈ rs, satisfied a r
def below {n : Nat} (a b : Assignment n) : Prop :=
  ∀ i, a i = true → b i = true
def setTrue {n : Nat} (a : Assignment n) (h : Fin n) : Assignment n :=
  fun i => if i=h then true else a i
def applyRule {n : Nat} (r : Rule n) (a : Assignment n) : Option (Assignment n) :=
  if fires a r then
    match r.head with
    | none => none
    | some h => some (setTrue a h)
  else some a
def sweep {n : Nat} (rs : List (Rule n)) (a : Assignment n) : Option (Assignment n) :=
  match rs with
  | [] => some a
  | r::rs => (applyRule r a).bind (sweep rs)
theorem below_refl {n : Nat} (a : Assignment n) : below a a := fun _ h => h
theorem below_trans {n : Nat} {a b c : Assignment n}
    (h : below a b) (h' : below b c) : below a c := fun i hi => h' i (h i hi)
theorem below_antisymm {n : Nat} {a b : Assignment n}
    (h : below a b) (h' : below b a) : a=b := by
  funext i
  cases ha : a i <;> cases hb : b i <;> try rfl
  · have := h' i hb
    simp_all
  · have := h i ha
    simp_all
theorem fires_mono {n : Nat} {a b : Assignment n} (h : below a b) (r : Rule n) :
    fires a r = true → fires b r = true := by
  simp only [fires,List.all_eq_true]
  intro ha i hi
  exact h i (ha i hi)
theorem apply_grows {n : Nat} (r : Rule n) (a b : Assignment n)
    (h : applyRule r a = some b) : below a b := by
  unfold applyRule at h
  split at h
  · split at h
    · contradiction
    · rename_i j hj
      simp only [Option.some.injEq] at h
      subst b
      intro i hi
      simp [setTrue,hi]
  · simp only [Option.some.injEq] at h
    subst b
    exact below_refl a
theorem apply_preserves_model {n : Nat} (r : Rule n) (a m : Assignment n)
    (h : below a m) (hm : satisfied m r) :
    ∃ b, applyRule r a = some b ∧ below b m := by
  unfold applyRule
  split
  · rename_i hf
    obtain ⟨j,hj,hv⟩ := hm (fires_mono h r hf)
    rw [hj]
    refine ⟨setTrue a j,rfl,?_⟩
    intro i hi
    by_cases he : i=j
    · simpa [he] using hv
    · exact h i (by simpa [setTrue,he] using hi)
  · exact ⟨a,rfl,h⟩
theorem sweep_grows {n : Nat} (rs : List (Rule n)) (a b : Assignment n)
    (h : sweep rs a = some b) : below a b := by
  induction rs generalizing a with
  | nil =>
    simp [sweep] at h
    subst b
    exact below_refl a
  | cons r rs ih =>
    cases he : applyRule r a with
    | none => simp [sweep,he] at h
    | some c =>
      have hh : sweep rs c = some b := by simpa [sweep,he] using h
      exact below_trans (apply_grows r a c he) (ih c hh)
theorem sweep_preserves_model {n : Nat} (rs : List (Rule n)) (a m : Assignment n)
    (h : below a m) (hm : model m rs) :
    ∃ b, sweep rs a = some b ∧ below b m := by
  induction rs generalizing a with
  | nil => exact ⟨a,rfl,h⟩
  | cons r rs ih =>
    obtain ⟨c,hc,hcm⟩ := apply_preserves_model r a m h (hm r (by simp))
    obtain ⟨b,hb,hbm⟩ := ih c hcm (fun s hs => hm s (by simp [hs]))
    exact ⟨b,by simp [sweep,hc,hb],hbm⟩
theorem apply_fixed_satisfied {n : Nat} (r : Rule n) (a : Assignment n)
    (h : applyRule r a = some a) : satisfied a r := by
  intro hf
  simp only [applyRule,hf,if_true] at h
  cases he : r.head with
  | none => simp [he] at h
  | some j =>
    refine ⟨j,?_,?_⟩
    · rfl
    · have h' : setTrue a j = a := by simpa [he] using h
      have hk := congrFun h' j
      simpa [setTrue] using hk.symm
theorem fixed_sweep_model {n : Nat} (rs : List (Rule n)) (a : Assignment n)
    (h : sweep rs a = some a) : model a rs := by
  induction rs with
  | nil => simp [model]
  | cons r rs ih =>
    cases he : applyRule r a with
    | none => simp [sweep,he] at h
    | some c =>
      have hh : sweep rs c = some a := by simpa [sweep,he] using h
      have eq : a=c := below_antisymm (apply_grows r a c he) (sweep_grows rs c a hh)
      subst c
      intro s hs
      simp at hs
      rcases hs with rfl | hs
      · exact apply_fixed_satisfied s a he
      · exact ih hh s hs
theorem refusal_sound {n : Nat} (rs : List (Rule n)) (a m : Assignment n)
    (h : below a m) (hf : sweep rs a = none) : ¬ model m rs := by
  intro hm
  obtain ⟨b,hb,_⟩ := sweep_preserves_model rs a m h hm
  rw [hf] at hb
  contradiction

theorem mem_finRange {n : Nat} (i : Fin n) : i ∈ List.finRange n := by
  have h : i.val < (List.finRange n).length := by simpa using i.isLt
  have hm := List.getElem_mem (l := List.finRange n) h
  simpa using hm

def measure {n : Nat} (a : Assignment n) : Nat :=
  count a (List.finRange n)
theorem measure_le_width {n : Nat} (a : Assignment n) : measure a ≤ n := by
  have h := complementary_counts a (List.finRange n)
  simp at h
  unfold measure
  omega
theorem count_difference {α : Type} (a b : α → Bool) (xs : List α)
    (h : ∀ i, a i = true → b i = true) :
    count b xs = count a xs + count (fun i => !a i && b i) xs := by
  induction xs with
  | nil => rfl
  | cons i xs ih =>
    cases ha : a i <;> cases hb : b i <;> simp [count,ha,hb,ih,Nat.add_assoc,Nat.add_comm,Nat.add_left_comm]
    exact False.elim (by have := h i ha; simp_all)
theorem measure_strict {n : Nat} {a b : Assignment n}
    (h : below a b) (he : a≠b) : measure a < measure b := by
  have hdiff : ∃ i : Fin n, (!a i && b i) = true := by
    apply Classical.byContradiction
    intro hn
    apply he
    funext i
    cases ha : a i <;> cases hb : b i <;> try rfl
    · apply False.elim
      exact hn ⟨i,by simp [ha,hb]⟩
    · have hc := h i ha
      simp [hb] at hc
  obtain ⟨i,hi⟩ := hdiff
  have hp : count (fun i => !a i && b i) (List.finRange n) > 0 :=
    (count_positive _ _).2 ⟨i,mem_finRange i,hi⟩
  have hq := count_difference a b (List.finRange n) h
  unfold measure
  omega
def equalAssignment {n : Nat} (a b : Assignment n) : Bool :=
  (List.finRange n).all (fun i => a i == b i)
theorem equalAssignment_correct {n : Nat} (a b : Assignment n) :
    equalAssignment a b = true ↔ a=b := by
  simp only [equalAssignment,List.all_eq_true,beq_iff_eq]
  constructor
  · intro h
    funext i
    exact h i (mem_finRange i)
  · intro h i hi
    exact congrFun h i
inductive Result (n : Nat)
  | sat (a : Assignment n)
  | unsat
  | exhausted
def solveFrom {n : Nat} (rs : List (Rule n)) : Nat → Assignment n → Result n
  | 0,_ => .exhausted
  | fuel+1,a =>
    match sweep rs a with
    | none => .unsat
    | some b =>
      if equalAssignment a b then .sat b else solveFrom rs fuel b
theorem solver_correct {n : Nat} (rs : List (Rule n)) (fuel : Nat) (a : Assignment n)
    (hbudget : n < fuel + measure a) :
    match solveFrom rs fuel a with
    | .sat b => model b rs
    | .unsat => ∀ m, below a m → ¬ model m rs
    | .exhausted => False := by
  induction fuel generalizing a with
  | zero =>
    have := measure_le_width a
    omega
  | succ fuel ih =>
    cases hsw : sweep rs a with
    | none =>
      simp [solveFrom,hsw]
      exact fun m hm => refusal_sound rs a m hm hsw
    | some b =>
      have hg := sweep_grows rs a b hsw
      cases he : equalAssignment a b with
      | true =>
        have h := (equalAssignment_correct a b).1 he
        subst b
        simp [solveFrom,hsw,he]
        exact fixed_sweep_model rs a hsw
      | false =>
        have hn : a≠b := by
          intro heq
          have := (equalAssignment_correct a b).2 heq
          simp_all
        have hs := measure_strict hg hn
        have hb : n < fuel + measure b := by omega
        have hk := ih b hb
        simp [solveFrom,hsw,he]
        cases hr : solveFrom rs fuel b with
        | sat c => simpa [hr] using hk
        | exhausted => simpa [hr] using hk
        | unsat =>
          intro m hm hmodel
          obtain ⟨d,hd,hdm⟩ := sweep_preserves_model rs a m hm hmodel
          rw [hsw] at hd
          injection hd with heq
          subst d
          have hu : ∀ m, below b m → ¬ model m rs := by simpa [hr] using hk
          exact hu m hdm hmodel
def solve {n : Nat} (rs : List (Rule n)) : Result n :=
  solveFrom rs (n+1) (fun _ => false)
theorem horn_closure {n : Nat} (rs : List (Rule n)) :
    match solve rs with
    | .sat a => model a rs
    | .unsat => ¬ ∃ a, model a rs
    | .exhausted => False := by
  unfold solve
  have h := solver_correct rs (n+1) (fun _ => false) (by omega)
  cases hr : solveFrom rs (n+1) (fun _ => false) with
  | sat a => simpa [hr] using h
  | exhausted => simpa [hr] using h
  | unsat =>
    simp [hr] at h ⊢
    intro m hm
    exact h m (by intro i hi; contradiction) hm

#print axioms sweep_preserves_model
#print axioms fixed_sweep_model
#print axioms measure_strict
#print axioms solver_correct
#print axioms horn_closure
end AXIOM.Hpoly.Horn
