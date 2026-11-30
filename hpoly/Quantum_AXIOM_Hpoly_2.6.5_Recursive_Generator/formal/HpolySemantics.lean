import Lean
namespace AXIOM.Hpoly
def count {α : Type} (p : α → Bool) : List α → Nat
  | [] => 0
  | x :: xs => (if p x then 1 else 0) + count p xs
theorem partition_count {α : Type} (p s : α → Bool) (xs : List α) :
    count p xs = count (fun x => p x && s x) xs +
      count (fun x => p x && !s x) xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases hp : p x <;> cases hs : s x <;>
      simp [count, hp, hs, ih, Nat.add_assoc, Nat.add_comm, Nat.add_left_comm]
theorem validation_sound {α : Type} (p : α → Bool) (xs : List α)
    (h : ∀ x, p x = false) : count p xs = 0 := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [count, h x, ih]
theorem branch_witness {α : Type} (p s : α → Bool) (x : α)
    (h : (p x && s x) = true) : p x = true := by
  cases hp : p x <;> simp_all
theorem count_positive {α : Type} (p : α → Bool) (xs : List α) :
    count p xs > 0 ↔ ∃ x, x ∈ xs ∧ p x = true := by
  induction xs with
  | nil => simp [count]
  | cons x xs ih =>
    cases hp : p x <;> simp [count, hp, ih, List.mem_cons] <;> omega
theorem complementary_counts {α : Type} (p : α → Bool) (xs : List α) :
    count p xs + count (fun x => !p x) xs = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases hp : p x <;> simp [count, hp, ← ih, Nat.add_assoc, Nat.add_comm, Nat.add_left_comm]
theorem bernoulli_nat (k t : Nat) :
    k * (k+1)^t ≥ (k+t) * k^t := by
  induction t with
  | zero => simp
  | succ t ih =>
    rw [Nat.pow_succ, Nat.pow_succ]
    have hl : (k+(t+1)) * (k^t*k) ≤ ((k+t) * k^t) * (k+1) := by
      have he : ((k+t)*k^t)*(k+1) =
          (k+(t+1))*(k^t*k) + t*k^t := by
        simp [Nat.add_mul, Nat.mul_add, Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]
        omega
      rw [he]
      omega
    calc
      (k+(t+1)) * (k^t*k) ≤ ((k+t) * k^t) * (k+1) := hl
      _ ≤ (k * (k+1)^t) * (k+1) := Nat.mul_le_mul_right _ ih
      _ = k * ((k+1)^t * (k+1)) := by simp [Nat.mul_assoc]
theorem half_failure (q : Nat) (hq : q > 0) :
    2*(q-1)^q ≤ q^q := by
  cases q with
  | zero => omega
  | succ k =>
    cases k with
    | zero => decide
    | succ k =>
      have h := bernoulli_nat (k+1) (k+2)
      have h1 : 2*(k+1) ≤ (k+1)+(k+2) := by omega
      have h2 := Nat.mul_le_mul_right ((k+1)^(k+2)) h1
      have h3 : (k+1)*(2*(k+1)^(k+2)) ≤ (k+1)*((k+2)^(k+2)) := by
        calc
          _ = (2*(k+1))*((k+1)^(k+2)) := by simp [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm]
          _ ≤ ((k+1)+(k+2))*((k+1)^(k+2)) := h2
          _ ≤ _ := h
      have hc := Nat.le_of_mul_le_mul_left h3 (by omega : 0 < k+1)
      simpa [Nat.succ_eq_add_one, Nat.add_assoc] using hc
theorem quarter_failure (q : Nat) (hq : q > 0) :
    4*((q-1)^q * (q-1)^q) ≤ q^q*q^q := by
  have h := half_failure q hq
  calc
    _ = (2*(q-1)^q)*(2*(q-1)^q) := by simp [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm]
    _ ≤ _ := Nat.mul_le_mul h h
def parameters : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => (parameters n).map (false :: ·) ++ (parameters n).map (true :: ·)
theorem parameter_count (d : Nat) : (parameters d).length = 2^d := by
  induction d with
  | zero => rfl
  | succ d ih => simp [parameters,ih,Nat.pow_succ,Nat.mul_two]
#print axioms partition_count
#print axioms validation_sound
#print axioms branch_witness
#print axioms count_positive
#print axioms complementary_counts
#print axioms bernoulli_nat
#print axioms half_failure
#print axioms quarter_failure
#print axioms parameter_count
end AXIOM.Hpoly
