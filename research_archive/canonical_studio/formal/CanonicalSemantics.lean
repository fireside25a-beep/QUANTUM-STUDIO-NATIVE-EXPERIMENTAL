import Lean

namespace QuantumAXIOM

def parity3 (a b c : Bool) : Bool := xor (xor a b) c
def pivot (a b target : Bool) : Bool := xor (xor a b) target

theorem pivot_satisfies (a b target : Bool) :
    parity3 a b (pivot a b target) = target := by
  cases a <;> cases b <;> cases target <;> decide

theorem parity_unique (a b c target : Bool) :
    parity3 a b c = target ↔ c = pivot a b target := by
  cases a <;> cases b <;> cases c <;> cases target <;> decide

def Assignment := Nat → Bool
def replaceAt (a : Assignment) (i : Nat) (v : Bool) : Assignment :=
  fun j => if j = i then v else a j

theorem replace_same (a : Assignment) (i : Nat) (v : Bool) :
    replaceAt a i v i = v := by simp [replaceAt]

theorem replace_other (a : Assignment) (i j : Nat) (v : Bool) (h : j ≠ i) :
    replaceAt a i v j = a j := by simp [replaceAt,h]

def Independent (P : Assignment → Prop) (i : Nat) : Prop :=
  ∀ a b, (∀ j, j ≠ i → a j = b j) → (P a ↔ P b)

theorem extension_preserves (P : Assignment → Prop) (a : Assignment) (i : Nat)
    (v : Bool) (h : Independent P i) (ha : P a) :
    P (replaceAt a i v) := by
  apply (h a (replaceAt a i v) ?_).mp ha
  intro j hj
  exact (replace_other a i j v hj).symm

theorem fresh_pivot_step (P : Assignment → Prop) (a : Assignment) (x y z : Nat)
    (target : Bool) (h : Independent P z) (hx : x ≠ z) (hy : y ≠ z)
    (ha : P a) :
    let b := replaceAt a z (pivot (a x) (a y) target)
    P b ∧ parity3 (b x) (b y) (b z) = target := by
  dsimp
  refine ⟨extension_preserves P a z _ h ha, ?_⟩
  rw [replace_other a z x _ hx, replace_other a z y _ hy, replace_same]
  exact pivot_satisfies _ _ _

-- Exact integral relative phase arithmetic for an abstract pair of orthogonal
-- branches. The common complex factor is omitted only after stating its norm.
def gaussianMul (u v : Int × Int) : Int × Int :=
  (u.1*v.1-u.2*v.2,u.1*v.2+u.2*v.1)

theorem relative_phase_positive :
    gaussianMul (0,1) (0,-1) = (1,0) := by decide

theorem relative_phase_negative :
    gaussianMul (0,-1) (0,-1) = (-1,0) := by decide

theorem common_factor_norm (s : Int) (h : s = 1 ∨ s = -1) :
    (gaussianMul (1,-1) (s,0)).1 ^ 2 +
    (gaussianMul (1,-1) (s,0)).2 ^ 2 = 2 := by
  rcases h with rfl | rfl <;> decide

-- Compositional measured/reset protocol. The old quantum state is not
-- transported; only the classical observed bit is preserved.
inductive Phase where | exact | tableau deriving DecidableEq, Repr
structure Machine where
  phase : Phase
  measured : Option Bool
  generation : Nat
  initialized : Bool
  deriving DecidableEq, Repr

def measure (s : Machine) (b : Bool) : Machine :=
  {s with measured := some b}
def restartTableau (s : Machine) : Option Machine :=
  match s.phase, s.measured with
  | .exact, some b => some ⟨.tableau, some b, s.generation+1, true⟩
  | _, _ => none

theorem refusal_before_measurement (g : Nat) (i : Bool) :
    restartTableau ⟨.exact, none, g, i⟩ = none := rfl
theorem refusal_second_transition (b : Option Bool) (g : Nat) (i : Bool) :
    restartTableau ⟨.tableau, b, g, i⟩ = none := by cases b <;> rfl
theorem measured_reset (g : Nat) (i b : Bool) :
    restartTableau (measure ⟨.exact, none, g, i⟩ b) =
    some ⟨.tableau, some b, g+1, true⟩ := rfl

-- Finite retry model of one outstanding command. The abstract poll is a
-- scheduler step, not a wall-clock bound or an unbounded fairness assumption.
inductive Signal where | pending | ack | rejected | dead deriving DecidableEq, Repr
inductive Outcome where | accepted | refused | exhausted deriving DecidableEq, Repr
def wait : Nat → List Signal → Outcome × Nat
  | 0, _ => (.exhausted,0)
  | n+1, [] => let r := wait n []; (r.1,r.2+1)
  | n+1, .pending::xs => let r := wait n xs; (r.1,r.2+1)
  | _+1, .ack::_ => (.accepted,1)
  | _+1, .rejected::_ => (.refused,1)
  | _+1, .dead::_ => (.refused,1)

theorem bounded_poll (fuel : Nat) (xs : List Signal) :
    (wait fuel xs).2 ≤ fuel := by
  induction fuel generalizing xs with
  | zero => simp [wait]
  | succ n ih =>
    cases xs with
    | nil => have h := ih []; simp only [wait]; omega
    | cons x xs =>
      cases x <;> simp only [wait]
      · have h := ih xs; omega
      · omega
      · omega
      · omega

theorem no_ack_no_accept (fuel : Nat) (xs : List Signal) (h : Signal.ack ∉ xs) :
    (wait fuel xs).1 ≠ Outcome.accepted := by
  induction fuel generalizing xs with
  | zero => simp [wait]
  | succ n ih =>
    cases xs with
    | nil => simpa [wait] using ih [] (by simp)
    | cons x xs =>
      cases x
      · have hh : Signal.ack ∉ xs := fun hm => h (List.mem_cons_of_mem _ hm)
        simpa [wait] using ih xs hh
      · exact False.elim (h (by simp))
      · simp [wait]
      · simp [wait]

theorem dead_refuses (n : Nat) (xs : List Signal) :
    wait (n+1) (.dead::xs) = (.refused,1) := rfl

theorem explicit_reject_refuses (n : Nat) (xs : List Signal) :
    wait (n+1) (.rejected::xs) = (.refused,1) := rfl

end QuantumAXIOM
