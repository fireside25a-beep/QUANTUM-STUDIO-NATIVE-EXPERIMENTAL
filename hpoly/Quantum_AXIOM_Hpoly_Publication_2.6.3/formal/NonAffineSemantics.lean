import Lean
namespace QuantumAXIOM.NonAffine

/-- A Boolean gate toggles a target iff its control predicate is true. -/
def toggle (s : Nat → Bool) (target : Nat) (enable : Bool) : Nat → Bool :=
  fun j => if j = target then s j ^^ enable else s j

theorem bool_xor_twice (a b : Bool) : (a ^^ b) ^^ b = a := by
  cases a <;> cases b <;> decide

theorem unchanged_control (s : Nat → Bool) (t c : Nat) (e : Bool)
    (h : c ≠ t) : toggle s t e c = s c := by
  simp [toggle, h]

theorem toggle_involution (s : Nat → Bool) (t : Nat) (e : Bool) :
    toggle (toggle s t e) t e = s := by
  funext j
  by_cases h : j = t
  · simp [toggle, h, bool_xor_twice]
  · simp [toggle, h]

def cnot (s : Nat → Bool) (c t : Nat) := toggle s t (s c)
def toffoli (s : Nat → Bool) (a b t : Nat) := toggle s t (s a && s b)

theorem cnot_involution (s : Nat → Bool) (c t : Nat) (h : c ≠ t) :
    cnot (cnot s c t) c t = s := by
  unfold cnot
  rw [unchanged_control s t c (s c) h, toggle_involution]

theorem toffoli_involution (s : Nat → Bool) (a b t : Nat)
    (ha : a ≠ t) (hb : b ≠ t) : toffoli (toffoli s a b t) a b t = s := by
  unfold toffoli
  rw [unchanged_control s t a (s a && s b) ha,
      unchanged_control s t b (s a && s b) hb, toggle_involution]

/-- A reversible computation followed by its inverse restores the input. -/
def execute {α : Type} : List (α → α) → α → α
  | [], x => x
  | f :: fs, x => execute fs (f x)

theorem execute_append {α : Type} (a b : List (α → α)) (x : α) :
    execute (a ++ b) x = execute b (execute a x) := by
  induction a generalizing x with
  | nil => rfl
  | cons f fs ih => simp [execute, ih]

theorem execute_reverse {α : Type} (gs : List (α → α))
    (h : ∀ f ∈ gs, ∀ x, f (f x) = x) (x : α) :
    execute gs.reverse (execute gs x) = x := by
  induction gs generalizing x with
  | nil => rfl
  | cons f fs ih =>
    have hf : ∀ x, f (f x) = x := h f (by simp)
    have hs : ∀ g ∈ fs, ∀ y, g (g y) = y := by
      intro g hg
      exact h g (by simp [hg])
    simp only [List.reverse_cons, execute_append, execute]
    rw [ih hs (f x)]
    simpa [execute] using hf x

/-- A finite binary decision tree. Shared graph nodes unfold into this semantics. -/
inductive Tree where
  | no : Tree
  | yes : Tree
  | fork : Tree → Tree → Tree
  deriving Repr

def Tree.count : Tree → Nat
  | .no => 0
  | .yes => 1
  | .fork l r => l.count + r.count

def Tree.models : Tree → List (List Bool)
  | .no => []
  | .yes => [[]]
  | .fork l r => l.models.map (false :: ·) ++ r.models.map (true :: ·)

theorem count_exact (t : Tree) : t.count = t.models.length := by
  induction t with
  | no => rfl
  | yes => rfl
  | fork l r hl hr => simp [Tree.count, Tree.models, hl, hr]

/-- Existence of a model is exactly positive completion count. -/
theorem count_zero_iff_empty (t : Tree) : t.count = 0 ↔ t.models = [] := by
  rw [count_exact]
  exact List.length_eq_zero_iff

/-- An accepting path's product of child/parent counts, kept as integer products.
    Return (numerator product, denominator product). -/
def pathProducts : Tree → List Bool → Option (Nat × Nat)
  | .yes, [] => some (1, 1)
  | .fork l r, false :: xs =>
      (pathProducts l xs).map fun (p,q) => (l.count * p, (l.count+r.count)*q)
  | .fork l r, true :: xs =>
      (pathProducts r xs).map fun (p,q) => (r.count * p, (l.count+r.count)*q)
  | _, _ => none

/-- The exact probability telescopes to 1/count(root), without floating point. -/
theorem path_telescopes (t : Tree) (xs : List Bool) (p q : Nat)
    (h : pathProducts t xs = some (p,q)) : p * t.count = q ∧ p > 0 ∧ q > 0 := by
  induction t generalizing xs p q with
  | no => simp [pathProducts] at h
  | yes =>
    cases xs with
    | nil => simp [pathProducts] at h; rcases h with ⟨hp,hq⟩; simp [←hp, ←hq, Tree.count]
    | cons b xs => simp [pathProducts] at h
  | fork l r hl hr =>
    cases xs with
    | nil => simp [pathProducts] at h
    | cons b xs =>
      cases b
      · cases e : pathProducts l xs with
        | none => simp [pathProducts,e] at h
        | some pair =>
          rcases pair with ⟨u,v⟩
          have ih := hl xs u v e
          simp [pathProducts,e] at h
          rcases h with ⟨hp,hq⟩
          subst p; subst q
          constructor
          · simp only [Tree.count]
            calc
              l.count * u * (l.count + r.count) = (l.count+r.count) * (u*l.count) := by ac_rfl
              _ = (l.count+r.count)*v := by rw [ih.1]
          · have hc : l.count > 0 := by
              by_cases hz : l.count = 0
              · have hh := ih.1
                simp [hz] at hh
                have hv := ih.2.2
                omega
              · omega
            exact ⟨Nat.mul_pos hc ih.2.1, Nat.mul_pos (by omega) ih.2.2⟩
      · cases e : pathProducts r xs with
        | none => simp [pathProducts,e] at h
        | some pair =>
          rcases pair with ⟨u,v⟩
          have ih := hr xs u v e
          simp [pathProducts,e] at h
          rcases h with ⟨hp,hq⟩
          subst p; subst q
          constructor
          · simp only [Tree.count]
            calc
              r.count * u * (l.count + r.count) = (l.count+r.count) * (u*r.count) := by ac_rfl
              _ = (l.count+r.count)*v := by rw [ih.1]
          · have hc : r.count > 0 := by
              by_cases hz : r.count = 0
              · have hh := ih.1
                simp [hz] at hh
                have hv := ih.2.2
                omega
              · omega
            exact ⟨Nat.mul_pos hc ih.2.1, Nat.mul_pos (by omega) ih.2.2⟩

/-- Clause truth is the complement of its violation flag. -/
def clause3 (a b c : Bool) := a || b || c
def violation3 (a b c : Bool) := !a && !b && !c

theorem clause_complement (a b c : Bool) :
    !(violation3 a b c) = clause3 a b c := by
  cases a <;> cases b <;> cases c <;> decide

/-- A list of clean violation flags is zero exactly when the conjunction holds. -/
theorem flags_zero_iff (xs : List Bool) :
    (xs.all (fun x => !x)) = !(xs.any id) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases x <;> simp [List.all_cons, List.any_cons, ih]

/-- Compute-copy-uncompute, for any reversible permutation and Boolean mark.
    The record returns exactly to its original input. -/
theorem clean_oracle {α : Type} (f inv : α → α) (mark : α → Bool)
    (h : ∀ x, inv (f x) = x) (x : α) (b : Bool) :
    (inv (f x), b ^^ mark (f x)) = (x, b ^^ mark (f x)) := by
  rw [h x]

/-- XOR lookup is reversible even when the destination is dirty. -/
theorem lookup_involution (x child : Nat) :
    Nat.xor (Nat.xor x child) child = x := by
  change (x ^^^ child) ^^^ child = x
  rw [Nat.xor_assoc, Nat.xor_self, Nat.xor_zero]

/-- Partition a literal row at a variable cut. -/
theorem clause_split (a b : List Bool) :
    (a ++ b).any id = (a.any id || b.any id) := by
  induction a with
  | nil => simp
  | cons x xs ih =>
    cases x <;> simp [List.any_cons, ih]

/-- Delete clauses already satisfied by the prefix. The remaining suffix
    predicate is exact. This is the semantic invariant of frontier merging. -/
def residualTruth : List (Bool × Bool) → Bool
  | [] => true
  | (p,s) :: xs => if p then residualTruth xs else s && residualTruth xs

theorem residual_exact (rows : List (Bool × Bool)) :
    residualTruth rows = rows.all (fun row => row.1 || row.2) := by
  induction rows with
  | nil => rfl
  | cons row rows ih =>
    rcases row with ⟨p,s⟩
    cases p <;> simp [residualTruth, List.all_cons, ih]

end QuantumAXIOM.NonAffine
