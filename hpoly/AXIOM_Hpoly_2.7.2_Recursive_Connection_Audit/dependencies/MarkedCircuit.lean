import QuantumOracle
namespace AXIOM.Hpoly.NativeOracle
open Tseitin Reversible

theorem mask_extend_false (w z : Nat) (h : z<2^w) :
    maskAssignment (w+1) z = extend (maskAssignment w z) false := by
  funext i
  refine Fin.lastCases ?_ (fun j => ?_) i
  · simp [maskAssignment,Nat.testBit_lt_two_pow h]
  · simp [maskAssignment]

theorem blank_mask {n w : Nat} (c : Network n w) (z : Nat) (hz : z<2^n) :
    blank c (maskAssignment n z) = maskAssignment w z := by
  induction c with
  | inputs => rfl
  | @inv v c i ih =>
    have hw : z<2^v := Nat.lt_of_lt_of_le hz
      (Nat.pow_le_pow_right (by decide : 0<2) (by have h := wire_count c; omega))
    rw [blank,ih,mask_extend_false _ _ hw]
  | @conj v c i j ih =>
    have hw : z<2^v := Nat.lt_of_lt_of_le hz
      (Nat.pow_le_pow_right (by decide : 0<2) (by have h := wire_count c; omega))
    rw [blank,ih,mask_extend_false _ _ hw]

def markedCircuit (f : Formula) : Circuit :=
  let c := compiledFormula f
  ⟨c.width+1, (List.range f.width).map Gate.h ++ formulaGates f, [c.width]⟩

theorem markedCircuit_valid (f : Formula) : (markedCircuit f).valid = true := by
  have h := wire_count (compiledFormula f).net
  have hwidth : f.width ≤ (compiledFormula f).width := by omega
  simp only [markedCircuit,Circuit.valid,List.all_append,Bool.and_eq_true]
  refine ⟨⟨?_,formulaGates_valid f⟩,?_⟩
  · apply List.all_eq_true.mpr
    intro g hg
    obtain ⟨j,hj,rfl⟩ := List.mem_map.mp hg
    have hj' := List.mem_range.mp hj
    simp [Gate.valid,show j < (compiledFormula f).width+1 by omega]
  · simp

theorem markedCircuit_size (f : Formula) :
    (markedCircuit f).size ≤ 2*f.width+80*f.clauses.length+9 := by
  have hw := formulaWidth_bound f
  have hg := formulaGates_bound f
  simp [markedCircuit,Circuit.size]
  omega

theorem marked_input (f : Formula) (z : Nat) (hz : z<2^f.width) :
    maskAssignment ((compiledFormula f).width+1) z =
      extend (blank (compiledFormula f).net
        (extend (maskAssignment f.width z) false)) false := by
  have h := wire_count (compiledFormula f).net
  have hn : z<2^(f.width+1) :=
    Nat.lt_of_lt_of_le hz (Nat.pow_le_pow_right (by decide) (by omega))
  have hw : z<2^(compiledFormula f).width :=
    Nat.lt_of_lt_of_le hz (Nat.pow_le_pow_right (by decide) (by omega))
  rw [mask_extend_false _ _ hw,← blank_mask (compiledFormula f).net z hn,
    mask_extend_false f.width z hz]

def markerMask (f : Formula) (z : Nat) : Nat :=
  runMask (cleanOracle (compiledFormula f).net (compiledFormula f).out) z

def markerInv (f : Formula) (z : Nat) : Nat :=
  runMask (cleanOracle (compiledFormula f).net (compiledFormula f).out).reverse z

theorem markerInv_left (f : Formula) (z : Nat) : markerInv f (markerMask f z)=z :=
  runMask_inverse _ _

theorem markerInv_right (f : Formula) (z : Nat) : markerMask f (markerInv f z)=z := by
  unfold markerMask markerInv
  simpa using runMask_inverse
    (cleanOracle (compiledFormula f).net (compiledFormula f).out).reverse z

theorem marked_outcome (f : Formula) (z : Nat) (hz : z<2^f.width) :
    (markedCircuit f).outcome (markerMask f z) = [evalMask f z] := by
  have h := quantum_formula_mark f (maskAssignment f.width z) false z (marked_input f z hz)
  dsimp at h
  have hh := congrFun h.2 (Fin.last (compiledFormula f).width)
  simpa [markedCircuit,Circuit.outcome,markerMask,maskAssignment,evalMask] using hh

theorem marked_amplitude (f : Formula) (z : Nat) :
    (markedCircuit f).amplitude z = if markerInv f z < 2^f.width then 1 else 0 := by
  unfold markedCircuit Circuit.amplitude
  rw [List.foldl_append]
  change (formulaGates f).foldl (fun a g => g.apply a)
    (uniformCircuit f.width).amplitude z = _
  rw [uniform_amplitude]
  exact gate_sequence_amplitude _ _ _

theorem nodup_map_inj_nat (xs : List Nat) (f : Nat → Nat)
    (hf : ∀ a b, f a=f b → a=b) (hn : xs.Nodup) : (xs.map f).Nodup := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    rw [List.nodup_cons] at hn
    simp only [List.map_cons,List.nodup_cons]
    refine ⟨?_,ih hn.2⟩
    intro h
    obtain ⟨a,ha,he⟩ := List.mem_map.mp h
    have he' := hf a x he
    exact hn.1 (he' ▸ ha)

theorem nodup_count_nat (xs : List Nat) (hn : xs.Nodup) (a : Nat) :
    xs.count a = if a∈xs then 1 else 0 := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    rw [List.nodup_cons] at hn
    by_cases he : x=a
    · subst x
      simp [List.count_cons,List.count_eq_zero_of_not_mem hn.1]
    · simp [List.count_cons,he,Ne.symm he,ih hn.2]

theorem marked_support_perm (f : Formula) :
    ((List.range (2^(markedCircuit f).width)).filter
      (fun z => decide (markerInv f z < 2^f.width))).Perm
      ((List.range (2^f.width)).map (markerMask f)) := by
  let xs := (List.range (2^(markedCircuit f).width)).filter
      (fun z => decide (markerInv f z < 2^f.width))
  let ys := (List.range (2^f.width)).map (markerMask f)
  have hn : xs.Nodup := filter_nodup _ _ List.nodup_range
  have hy : ys.Nodup := nodup_map_inj_nat _ _ (by
    intro a b h
    have h' := congrArg (markerInv f) h
    simpa [markerInv_left] using h') List.nodup_range
  apply List.perm_iff_count.mpr
  intro z
  rw [nodup_count_nat _ hn,nodup_count_nat _ hy]
  have he : z∈xs ↔ z∈ys := by
    simp only [xs,ys,List.mem_filter,List.mem_range,decide_eq_true_eq,List.mem_map]
    constructor
    · rintro ⟨_,h⟩
      exact ⟨markerInv f z,h,markerInv_right f z⟩
    · rintro ⟨y,hy,rfl⟩
      have h := wire_count (compiledFormula f).net
      have hw' : y < 2^((compiledFormula f).width+1) :=
        Nat.lt_of_lt_of_le hy (Nat.pow_le_pow_right (by decide) (by omega))
      refine ⟨?_,?_⟩
      · exact runMask_width _ _ hw'
      · simpa [markerInv_left] using hy
  simp [he]

theorem map_filter_flatMap {α β : Type} (p : α → Bool) (g : α → β) (xs : List α) :
    xs.flatMap (fun x => if p x then [g x] else []) =
      (xs.filter p).map g := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases hx : p x <;> simp [List.flatMap_cons,List.filter_cons,hx,ih]

theorem marked_tickets_perm (f : Formula) :
    (markedCircuit f).tickets.Perm ((List.range (2^f.width)).map (fun z=>[evalMask f z])) := by
  have hp := (marked_support_perm f).map (markedCircuit f).outcome
  have he : (markedCircuit f).tickets =
      ((List.range (2^(markedCircuit f).width)).filter
        (fun z => decide (markerInv f z < 2^f.width))).map (markedCircuit f).outcome := by
    unfold Circuit.tickets
    rw [← map_filter_flatMap]
    apply congrArg (fun g => (List.range (2^(markedCircuit f).width)).flatMap g)
    funext z
    by_cases hz : markerInv f z < 2^f.width <;>
      simp [Circuit.weight,marked_amplitude,hz]
  rw [← he] at hp
  rw [List.map_map] at hp
  have hm : (List.range (2^f.width)).map ((markedCircuit f).outcome ∘ markerMask f) =
      (List.range (2^f.width)).map (fun z=>[evalMask f z]) := by
    apply List.map_inj_left.mpr
    intro z hz
    exact marked_outcome f z (List.mem_range.mp hz)
  rw [hm] at hp
  exact hp

theorem count_perm {α : Type} (p : α → Bool) {xs ys : List α} (h : xs.Perm ys) :
    count p xs=count p ys := by
  induction h with
  | nil => rfl
  | cons x h ih => simp [count,ih]
  | swap x y l => simp [count,Nat.add_assoc,Nat.add_comm,Nat.add_left_comm]
  | trans h1 h2 ih1 ih2 => exact ih1.trans ih2

theorem marked_probability (f : Formula) :
    (markedCircuit f).tickets.length=2^f.width ∧
    count (acceptBit true) (markedCircuit f).tickets =
      count (evalMask f) (List.range (2^f.width)) := by
  have h := marked_tickets_perm f
  refine ⟨by simpa using h.length_eq,?_⟩
  rw [count_perm _ h,count_map]
  apply congrArg (fun p => count p (List.range (2^f.width)))
  funext z
  cases evalMask f z <;> rfl

#print axioms marked_amplitude
#print axioms marked_tickets_perm
#print axioms marked_probability
#print axioms markedCircuit_size

theorem marked_hcount (f : Formula) : (markedCircuit f).hCount=f.width := by
  unfold markedCircuit Circuit.hCount
  change count _ ((List.range f.width).map Gate.h ++ formulaGates f)=_
  rw [count_append,count_map]
  have h := count_true (List.range f.width)
  simp only [List.length_range] at h
  have hz : count (fun g => match g with | Gate.h _ => true | _ => false)
      (formulaGates f)=0 := by
    unfold formulaGates nativeGates
    rw [count_map]
    apply validation_sound
    intro p
    cases p <;> rfl
  change count (fun _ : Nat => true) (List.range f.width) +
    count (fun g => match g with | Gate.h _ => true | _ => false) (formulaGates f) = f.width
  rw [h,hz,Nat.add_zero]

theorem marked_normalized (f : Formula) : (markedCircuit f).normalized := by
  unfold Circuit.normalized
  rw [marked_hcount]
  exact (marked_probability f).1

theorem marked_final (f : Formula) :
    (markedCircuit f).valid = true ∧
    (markedCircuit f).normalized ∧
    (markedCircuit f).readout.length=1 ∧
    (markedCircuit f).size ≤ 2*f.width+80*f.clauses.length+9 ∧
    (markedCircuit f).tickets.length=2^f.width ∧
    count (acceptBit true) (markedCircuit f).tickets =
      count (evalMask f) (List.range (2^f.width)) := by
  exact ⟨markedCircuit_valid f,marked_normalized f,rfl,markedCircuit_size f,marked_probability f⟩

#print axioms marked_hcount
#print axioms marked_normalized
#print axioms marked_final
end AXIOM.Hpoly.NativeOracle
