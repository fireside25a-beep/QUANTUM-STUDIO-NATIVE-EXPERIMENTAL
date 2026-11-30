prelude
universe u
inductive Bit : Type where
  | zero : Bit
  | one : Bit
inductive Equal {A : Sort u} (a : A) : A → Prop where
  | refl : Equal a a
noncomputable def flip : Bit → Bit := @Bit.rec (fun _ => Bit) Bit.one Bit.zero
noncomputable def parity : Bit → Bit → Bit :=
  @Bit.rec (fun _ => Bit → Bit) (fun b => b) flip
theorem flipTwice : (b : Bit) → Equal (flip (flip b)) b :=
  @Bit.rec (fun b => Equal (flip (flip b)) b)
    (Equal.refl) (Equal.refl)
theorem xorEcho : (a b : Bit) → Equal (parity (parity a b) b) a :=
  @Bit.rec (fun a => (b : Bit) → Equal (parity (parity a b) b) a)
    (@Bit.rec (fun b => Equal (parity (parity Bit.zero b) b) Bit.zero)
      Equal.refl Equal.refl)
    (@Bit.rec (fun b => Equal (parity (parity Bit.one b) b) Bit.one)
      Equal.refl Equal.refl)
theorem pivotSatisfies : (a b target : Bit) →
    Equal (parity (parity a b) (parity (parity a b) target)) target :=
  @Bit.rec (fun a => (b target : Bit) → Equal (parity (parity a b) (parity (parity a b) target)) target)
    (@Bit.rec (fun b => (target : Bit) → Equal (parity (parity Bit.zero b) (parity (parity Bit.zero b) target)) target)
      (fun _ => Equal.refl) flipTwice)
    (@Bit.rec (fun b => (target : Bit) → Equal (parity (parity Bit.one b) (parity (parity Bit.one b) target)) target)
      flipTwice (fun _ => Equal.refl))
