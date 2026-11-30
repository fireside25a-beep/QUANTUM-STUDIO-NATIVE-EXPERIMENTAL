import GeneralAudit
namespace AXIOM.Hpoly.NativeOracle
open Tseitin Reversible

/-- All gates are exactly the inherited native X/CNOT/Toffoli primitives.
    The types enforce distinct targets and nonduplicated controls. -/
inductive Primitive (n : Nat) where
  | x (t : Fin n)
  | cx (i t : Fin n) (h : i ≠ t)
  | ccx (i j t : Fin n) (hij : i ≠ j) (hit : i ≠ t) (hjt : j ≠ t)

def Primitive.gate {n : Nat} : Primitive n → Gate
  | .x t => .x t.val
  | .cx i t _ => .cx i.val t.val
  | .ccx i j t _ _ _ => .ccx i.val j.val t.val

def Primitive.flip {n : Nat} : Primitive n → Flip n
  | .x t => ⟨[],t,by simp⟩
  | .cx i t h => ⟨[i],t,by simpa using Ne.symm h⟩
  | .ccx i j t _ hi hj => ⟨[i,j],t,by simp [Ne.symm hi,Ne.symm hj]⟩

def Primitive.lift {n : Nat} : Primitive n → Primitive (n+1)
  | .x t => .x t.castSucc
  | .cx i t h => .cx i.castSucc t.castSucc (by
      intro he; exact h (Fin.castSucc_inj.mp he))
  | .ccx i j t hij hit hjt => .ccx i.castSucc j.castSucc t.castSucc
      (by intro he; exact hij (Fin.castSucc_inj.mp he))
      (by intro he; exact hit (Fin.castSucc_inj.mp he))
      (by intro he; exact hjt (Fin.castSucc_inj.mp he))

theorem Primitive.valid {n : Nat} (p : Primitive n) : p.gate.valid n = true := by
  cases p with
  | x t => simp [Primitive.gate,Gate.valid,t.isLt]
  | cx i t h =>
    have v : i.val ≠ t.val := fun h' => h (Fin.ext h')
    simp [Primitive.gate,Gate.valid,i.isLt,t.isLt,v]
  | ccx i j t a b c =>
    have v1 : i.val ≠ j.val := fun h' => a (Fin.ext h')
    have v2 : i.val ≠ t.val := fun h' => b (Fin.ext h')
    have v3 : j.val ≠ t.val := fun h' => c (Fin.ext h')
    simp [Primitive.gate,Gate.valid,i.isLt,j.isLt,t.isLt,v1,v2,v3]

def run {n : Nat} (ps : List (Primitive n)) (s : Assignment n) : Assignment n :=
  exec (ps.map Primitive.flip) s

theorem run_append {n : Nat} (ps qs : List (Primitive n)) (s : Assignment n) :
    run (ps++qs) s = run qs (run ps s) := by
  simp [run,List.map_append,exec_append]

theorem run_inverse {n : Nat} (ps : List (Primitive n)) (s : Assignment n) :
    run ps.reverse (run ps s) = s := by
  simp [run,List.map_reverse,exact_inverse]

theorem old_ne_last {w : Nat} (i : Fin w) : i.castSucc ≠ Fin.last w := by
  intro h
  have he := congrArg Fin.val h
  have hi := i.isLt
  simp at he
  omega

theorem lift_action {w : Nat} (p : Primitive w) (a : Assignment w) (b : Bool) :
    act p.lift.flip (extend a b) = extend (act p.flip a) b := by
  funext i
  refine Fin.lastCases ?_ (fun j => ?_) i
  · cases p <;> simp [Primitive.lift,Primitive.flip,act,Ne.symm (old_ne_last _)]
  · cases p <;> simp [Primitive.lift,Primitive.flip,act,enabled,Fin.castSucc_inj]

theorem lift_run {w : Nat} (ps : List (Primitive w)) (a : Assignment w) (b : Bool) :
    run (ps.map Primitive.lift) (extend a b) = extend (run ps a) b := by
  induction ps generalizing a with
  | nil => rfl
  | cons p ps ih =>
    change run (ps.map Primitive.lift) (act p.lift.flip (extend a b)) =
      extend (run ps (act p.flip a)) b
    rw [lift_action,ih]

def freshCX {w : Nat} (i : Fin w) : Primitive (w+1) :=
  .cx i.castSucc (Fin.last w) (old_ne_last i)

def freshAND {w : Nat} (i j : Fin w) : Primitive (w+1) :=
  if h : i=j then freshCX i else
    .ccx i.castSucc j.castSucc (Fin.last w)
      (fun he => h (Fin.castSucc_inj.mp he)) (old_ne_last i) (old_ne_last j)

theorem fresh_cx_semantics {w : Nat} (i : Fin w) (a : Assignment w) (b : Bool) :
    act (freshCX i).flip (extend a b) = extend a (xor b (a i)) := by
  funext j
  refine Fin.lastCases ?_ (fun k => ?_) j
  · simp [freshCX,Primitive.flip,act,enabled]
  · simp [freshCX,Primitive.flip,act,old_ne_last]

theorem fresh_x_semantics {w : Nat} (a : Assignment w) (b : Bool) :
    act (Primitive.x (Fin.last w)).flip (extend a b) = extend a (!b) := by
  funext j
  refine Fin.lastCases ?_ (fun k => ?_) j
  · cases b <;> simp [Primitive.flip,act,enabled]
  · simp [Primitive.flip,act,old_ne_last]

theorem fresh_and_semantics {w : Nat} (i j : Fin w) (a : Assignment w) (b : Bool) :
    act (freshAND i j).flip (extend a b) = extend a (xor b (a i && a j)) := by
  by_cases he : i=j
  · subst j
    simp [freshAND,fresh_cx_semantics]
  · unfold freshAND
    rw [dif_neg he]
    funext t
    refine Fin.lastCases ?_ (fun k => ?_) t
    · simp [Primitive.flip,act,enabled]
    · simp [Primitive.flip,act,old_ne_last]

/-- Exact reversible implementation of every topologically ordered network.
    No opaque SAT oracle: each Boolean gate is lowered into 1–2 native gates. -/
def prepare {n : Nat} : {w : Nat} → Network n w → List (Primitive w)
  | _, .inputs => []
  | _, .inv c i => (prepare c).map Primitive.lift ++
      [.x (Fin.last _),freshCX i]
  | _, .conj c i j => (prepare c).map Primitive.lift ++ [freshAND i j]

def blank {n : Nat} : {w : Nat} → Network n w → Assignment n → Assignment w
  | _, .inputs, a => a
  | _, .inv c _, a => extend (blank c a) false
  | _, .conj c _ _, a => extend (blank c a) false

theorem prepare_correct {n w : Nat} (c : Network n w) (a : Assignment n) :
    run (prepare c) (blank c a) = trace c a := by
  induction c with
  | inputs => rfl
  | inv c i ih =>
    simp only [prepare,blank,trace,run_append,lift_run,ih]
    change act (freshCX i).flip (act (Primitive.x (Fin.last _)).flip (extend (trace c a) false)) =
      extend (trace c a) (!(trace c a i))
    rw [fresh_x_semantics,fresh_cx_semantics]
    cases trace c a i <;> rfl
  | conj c i j ih =>
    simp only [prepare,blank,trace,run_append,lift_run,ih]
    change act (freshAND i j).flip (extend (trace c a) false) =
      extend (trace c a) (trace c a i && trace c a j)
    rw [fresh_and_semantics]
    simp

theorem prepare_size {n w : Nat} (c : Network n w) :
    (prepare c).length ≤ 2*gateCount c := by
  induction c <;> simp [prepare,gateCount] <;> omega

/-- Compute, copy to the output, uncompute. Workspace returns to zero. -/
def cleanOracle {n w : Nat} (c : Network n w) (out : Fin w) : List (Primitive (w+1)) :=
  let p := (prepare c).map Primitive.lift
  p ++ [freshCX out] ++ p.reverse

theorem cleanOracle_correct {n w : Nat} (c : Network n w) (out : Fin w)
    (a : Assignment n) (b : Bool) :
    run (cleanOracle c out) (extend (blank c a) b) =
      extend (blank c a) (xor b (trace c a out)) := by
  unfold cleanOracle
  rw [run_append,run_append,lift_run,prepare_correct]
  change run ((prepare c).map Primitive.lift).reverse
    (act (freshCX out).flip (extend (trace c a) b)) = _
  rw [fresh_cx_semantics,← List.map_reverse,lift_run]
  rw [← prepare_correct c a,run_inverse]

theorem cleanOracle_size {n w : Nat} (c : Network n w) (out : Fin w) :
    (cleanOracle c out).length ≤ 4*gateCount c+1 := by
  have h := prepare_size c
  simp [cleanOracle]
  omega

def nativeGates {n w : Nat} (c : Network n w) (out : Fin w) : List Gate :=
  (cleanOracle c out).map Primitive.gate

theorem nativeGates_valid {n w : Nat} (c : Network n w) (out : Fin w) :
    (nativeGates c out).all (Gate.valid (w+1)) = true := by
  simp [nativeGates,List.all_eq_true,Primitive.valid]

theorem nativeGates_bound {n w : Nat} (c : Network n w) (out : Fin w) :
    (nativeGates c out).length ≤ 4*gateCount c+1 := by
  simpa [nativeGates] using cleanOracle_size c out

#print axioms prepare_correct
#print axioms cleanOracle_correct
#print axioms nativeGates_valid
#print axioms nativeGates_bound
end AXIOM.Hpoly.NativeOracle
