import Std
namespace AXIOM
def xor3 (a b c : Bool) : Bool := (a ^^ b) ^^ c
-- Positive literals in forbidden assignment 000; signs flipped for ones.
def forbids (a b c u v w : Bool) : Bool := (a != u) || (b != v) || (c != w)
def xorEvenCNF (a b c : Bool) : Bool :=
  forbids a b c true false false &&
  forbids a b c false true false &&
  forbids a b c false false true &&
  forbids a b c true true true
def xorOddCNF (a b c : Bool) : Bool :=
  forbids a b c false false false &&
  forbids a b c true true false &&
  forbids a b c true false true &&
  forbids a b c false true true
theorem evenEncoding (a b c : Bool) : xorEvenCNF a b c = !(xor3 a b c) := by
  cases a <;> cases b <;> cases c <;> decide
theorem oddEncoding (a b c : Bool) : xorOddCNF a b c = xor3 a b c := by
  cases a <;> cases b <;> cases c <;> decide
theorem xor3_preserves_equation (a b c rhs : Bool)
    (ha : a = rhs) (hb : b = rhs) (hc : c = rhs) : xor3 a b c = rhs := by
  subst a; subst b; subst c
  cases rhs <;> decide
def xorFold : List Bool → Bool
  | [] => false
  | b :: bs => b ^^ xorFold bs
def eqsTrue {X : Type} (x : X) : List ((X → Bool) × Bool) → Prop
  | [] => True
  | e :: es => e.1 x = e.2 ∧ eqsTrue x es
theorem certificateEquality {X : Type} (x : X) (es : List ((X → Bool) × Bool)) :
    eqsTrue x es →
    xorFold (es.map (fun e => e.1 x)) = xorFold (es.map Prod.snd) := by
  induction es with
  | nil => simp [xorFold]
  | cons e es ih =>
    intro h
    change e.1 x = e.2 ∧ eqsTrue x es at h
    simp only [List.map_cons, xorFold]
    rw [h.1, ih h.2]
-- A certificate proves UNSAT if selected left rows cancel for every x and RHS XOR is 1.
-- The cancellation hypothesis is a checkable property of the selected linear rows,
-- not an assumption that the original formula is unsatisfiable.
theorem parityCertificateUnsat {X : Type} (es : List ((X → Bool) × Bool))
    (cancel : ∀ x, xorFold (es.map (fun e => e.1 x)) = false)
    (rhs : xorFold (es.map Prod.snd) = true) : ¬ ∃ x, eqsTrue x es := by
  rintro ⟨x,h⟩
  have he := certificateEquality x es h
  rw [cancel x, rhs] at he
  contradiction
-- Projection of a set closed under ternary componentwise addition is also closed.
def Closed3 {X : Type} (mix : X → X → X → X) (P : X → Prop) : Prop :=
  ∀ a b c, P a → P b → P c → P (mix a b c)
theorem projectedClosed {X Y : Type} (mx : X → X → X → X) (my : Y → Y → Y → Y)
    (P : X → Y → Prop)
    (h : ∀ a b c u v w, P a u → P b v → P c w → P (mx a b c) (my u v w)) :
    Closed3 mx (fun x => ∃ y, P x y) := by
  intro a b c ha hb hc
  obtain ⟨u,hu⟩ := ha; obtain ⟨v,hv⟩ := hb; obtain ⟨w,hw⟩ := hc
  exact ⟨my u v w,h a b c u v w hu hv hw⟩
abbrev Triple := Bool × Bool × Bool
def mixTriple (a b c : Triple) : Triple :=
  (xor3 a.1 b.1 c.1, xor3 a.2.1 b.2.1 c.2.1, xor3 a.2.2 b.2.2 c.2.2)
def nonzero (x : Triple) : Prop := (x.1 || x.2.1 || x.2.2) = true
theorem orNotAffine : ¬ Closed3 mixTriple nonzero := by
  intro h
  have hh := h (true,false,false) (false,true,false) (true,true,false)
    (by simp [nonzero]) (by simp [nonzero]) (by simp [nonzero])
  have hf : ¬ nonzero (mixTriple (true,false,false) (false,true,false) (true,true,false)) := by simp [nonzero, mixTriple, xor3]
  exact hf hh
-- No projection from a ternary-XOR-closed extended relation realizes 3-OR.
theorem noAffineProjection {Y : Type} (my : Y → Y → Y → Y) (P : Triple → Y → Prop)
    (h : ∀ a b c u v w, P a u → P b v → P c w → P (mixTriple a b c) (my u v w))
    (rep : ∀ x, (∃ y, P x y) ↔ nonzero x) : False := by
  apply orNotAffine
  intro a b c ha hb hc
  exact (rep _).mp (projectedClosed mixTriple my P h a b c
    ((rep _).mpr ha) ((rep _).mpr hb) ((rep _).mpr hc))
-- Explicit linear equation semantics over arbitrarily many labeled bit positions.
abbrev Bits := Nat → Bool
def mixBits (x y z : Bits) : Bits := fun i => xor3 (x i) (y i) (z i)
def rowValue (x : Bits) : List Nat → Bool
  | [] => false
  | i :: is => x i ^^ rowValue x is
theorem xorInterchange (a b c d e f : Bool) :
    (xor3 a b c ^^ xor3 d e f) = xor3 (a ^^ d) (b ^^ e) (c ^^ f) := by
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> decide
theorem rowMix (x y z : Bits) (r : List Nat) :
    rowValue (mixBits x y z) r = xor3 (rowValue x r) (rowValue y r) (rowValue z r) := by
  induction r with
  | nil => rfl
  | cons i r ih =>
    simp only [rowValue, mixBits, ih]
    exact xorInterchange _ _ _ _ _ _
def linearSystem (x : Bits) : List (List Nat × Bool) → Prop
  | [] => True
  | r :: rs => rowValue x r.1 = r.2 ∧ linearSystem x rs
theorem linearSystemClosed (rs : List (List Nat × Bool)) :
    Closed3 mixBits (fun x => linearSystem x rs) := by
  intro x y z hx hy hz
  induction rs with
  | nil => trivial
  | cons r rs ih =>
    change rowValue x r.1 = r.2 ∧ linearSystem x rs at hx
    change rowValue y r.1 = r.2 ∧ linearSystem y rs at hy
    change rowValue z r.1 = r.2 ∧ linearSystem z rs at hz
    change rowValue (mixBits x y z) r.1 = r.2 ∧ linearSystem (mixBits x y z) rs
    exact ⟨(rowMix x y z r.1).trans (xor3_preserves_equation _ _ _ _ hx.1 hy.1 hz.1), ih hx.2 hy.2 hz.2⟩
def project3 (x : Bits) : Triple := (x 0, x 1, x 2)
theorem cannotEncodeORByLinearSystem (rs : List (List Nat × Bool)) :
    ¬ (∀ a : Triple, (∃ x : Bits, linearSystem x rs ∧ project3 x = a) ↔ nonzero a) := by
  intro h
  apply orNotAffine
  intro a b c ha hb hc
  obtain ⟨x,hx,xa⟩ := (h a).mpr ha
  obtain ⟨y,hy,yb⟩ := (h b).mpr hb
  obtain ⟨z,hz,zc⟩ := (h c).mpr hc
  apply (h (mixTriple a b c)).mp
  refine ⟨mixBits x y z,linearSystemClosed rs x y z hx hy hz,?_⟩
  rw [← xa,← yb,← zc]
  rfl
end AXIOM
