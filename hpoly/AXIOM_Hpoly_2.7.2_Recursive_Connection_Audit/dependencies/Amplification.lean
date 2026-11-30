import HpolySemantics
namespace AXIOM.Hpoly

/-- The Cartesian power is a denotation of independent experiments;
    it is not an instruction to materialize an exponentially large list. -/
def trials {α : Type} (xs : List α) : Nat → List (List α)
  | 0 => [[]]
  | t+1 => xs.flatMap (fun x => (trials xs t).map (x :: ·))

def acceptAny {α : Type} (p : α → Bool) (ys : List α) : Bool :=
  ys.any p

def failAll {α : Type} (p : α → Bool) (ys : List α) : Bool :=
  ys.all (fun x => !p x)

theorem count_append {α : Type} (p : α → Bool) (xs ys : List α) :
    count p (xs ++ ys) = count p xs + count p ys := by
  induction xs with
  | nil => simp [count]
  | cons x xs ih => simp [count, ih, Nat.add_assoc]

theorem count_map {α β : Type} (p : β → Bool) (f : α → β) (xs : List α) :
    count p (xs.map f) = count (fun x => p (f x)) xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [count, ih]

theorem count_true {α : Type} (xs : List α) :
    count (fun _ => true) xs = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [count, ih, Nat.add_comm]

theorem count_false {α : Type} (xs : List α) :
    count (fun _ => false) xs = 0 := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [count, ih]

theorem count_flatMap_mult {α β : Type} (p : β → Bool) (s : α → Bool)
    (xs : List α) (f : α → List β) (k : Nat)
    (hf : ∀ x, count p (f x) = if s x then k else 0) :
    count p (xs.flatMap f) = count s xs * k := by
  induction xs with
  | nil => simp [count]
  | cons x xs ih =>
    simp only [List.flatMap_cons, count_append, hf, ih, count]
    cases hs : s x <;> simp [hs, Nat.add_mul]

theorem trials_length {α : Type} (xs : List α) (t : Nat) :
    (trials xs t).length = xs.length ^ t := by
  induction t with
  | zero => rfl
  | succ t ih =>
    simp only [trials]
    rw [← count_true]
    rw [count_flatMap_mult (fun _ => true) (fun _ => true) xs _
      ((trials xs t).length)]
    · simp [count_true, ih, Nat.pow_succ, Nat.mul_comm]
    · intro x
      simp [count_true]

theorem failAll_eq_not_accept {α : Type} (p : α → Bool) (ys : List α) :
    failAll p ys = !acceptAny p ys := by
  induction ys with
  | nil => rfl
  | cons x ys ih =>
    simp only [failAll, acceptAny, List.all_cons, List.any_cons,
      show ys.all (fun x => !p x) = !ys.any p from ih]
    cases p x <;> cases ys.any p <;> rfl

theorem failure_product {α : Type} (p : α → Bool) (xs : List α) (t : Nat) :
    count (failAll p) (trials xs t) = (count (fun x => !p x) xs)^t := by
  induction t with
  | zero => rfl
  | succ t ih =>
    simp only [trials]
    rw [count_flatMap_mult (failAll p) (fun x => !p x) xs _
      (count (failAll p) (trials xs t))]
    · rw [ih, Nat.pow_succ, Nat.mul_comm]
    · intro x
      rw [count_map]
      cases hp : p x
      · simp [failAll, hp]
        rfl
      · simp [failAll, hp, count_false]

theorem acceptance_partition {α : Type} (p : α → Bool) (xs : List α) (t : Nat) :
    count (acceptAny p) (trials xs t) +
      count (failAll p) (trials xs t) = xs.length ^ t := by
  rw [← trials_length]
  have e : failAll p = fun ys => !acceptAny p ys := by
    funext ys
    exact failAll_eq_not_accept p ys
  rw [e]
  exact complementary_counts (acceptAny p) (trials xs t)

theorem scaled_complement (q good bad total : Nat)
    (hq : 0 < q) (hs : q * good ≥ total) (hpart : good+bad=total) :
    q*bad ≤ (q-1)*total := by
  have h1 : q*good + q*bad = q*total := by rw [← Nat.mul_add,hpart]
  have e : q = (q-1)+1 := by omega
  have h2 : (q-1)*total + total = q*total := by
    calc
      _ = (q-1)*total + 1*total := by simp
      _ = ((q-1)+1)*total := by rw [Nat.add_mul]
      _ = q*total := by rw [← e]
  omega

theorem quarter_failure_general (q bad total : Nat)
    (hq : 0 < q) (hb : q*bad ≤ (q-1)*total) :
    4*bad^(2*q) ≤ total^(2*q) := by
  have hpow := Nat.pow_le_pow_left hb (q+q)
  have hquarter : 4*(q-1)^(q+q) ≤ q^(q+q) := by
    rw [Nat.pow_add, Nat.pow_add]
    exact quarter_failure q hq
  rw [Nat.mul_pow, Nat.mul_pow] at hpow
  have h := calc
    q^(q+q) * (4*bad^(q+q)) = 4*(q^(q+q)*bad^(q+q)) := by
      simp [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm]
    _ ≤ 4*((q-1)^(q+q)*total^(q+q)) := Nat.mul_le_mul_left 4 hpow
    _ = (4*(q-1)^(q+q))*total^(q+q) := by rw [Nat.mul_assoc]
    _ ≤ q^(q+q)*total^(q+q) := Nat.mul_le_mul_right _ hquarter
  have hc := Nat.le_of_mul_le_mul_left h (Nat.pow_pos hq)
  simpa [Nat.two_mul] using hc

/-- Exact integer version of amplification from per-run success ≥ 1/q. -/
theorem independent_amplification {α : Type} (p : α → Bool) (xs : List α)
    (q : Nat) (hq : q>0) (hs : q * count p xs ≥ xs.length) :
    4 * count (failAll p) (trials xs (2*q)) ≤ (trials xs (2*q)).length := by
  rw [failure_product, trials_length]
  exact quarter_failure_general q _ _ hq
    (scaled_complement q _ _ _ hq hs (complementary_counts p xs))

theorem amplified_success {α : Type} (p : α → Bool) (xs : List α)
    (q : Nat) (hq : q>0) (hs : q * count p xs ≥ xs.length) :
    3 * (trials xs (2*q)).length ≤
      4 * count (acceptAny p) (trials xs (2*q)) := by
  have h := independent_amplification p xs q hq hs
  have hp := acceptance_partition p xs (2*q)
  rw [← trials_length] at hp
  omega

theorem all_reject_no_false_positive {α : Type} (p : α → Bool)
    (xs : List α) (t : Nat) (h : ∀ x, p x = false) :
    count (acceptAny p) (trials xs t) = 0 := by
  apply validation_sound
  intro ys
  induction ys with
  | nil => rfl
  | cons y ys ih => simp [acceptAny,h y, show ys.any p = false from ih]

#print axioms failure_product
#print axioms independent_amplification
#print axioms amplified_success
#print axioms all_reject_no_false_positive
end AXIOM.Hpoly
