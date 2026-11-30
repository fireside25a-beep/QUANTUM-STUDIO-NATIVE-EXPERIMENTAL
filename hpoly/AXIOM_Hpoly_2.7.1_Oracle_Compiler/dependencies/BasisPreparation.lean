import AdditionalBounds
namespace AXIOM.Hpoly

def delta (k : Nat) : Amplitude := fun z => if z=k then 1 else 0
theorem toggle_twice (z t : Nat) : toggle (toggle z t) t=z := by
  simp [toggle,Nat.xor_assoc,Nat.xor_self]
theorem toggle_eq_iff (z k t : Nat) : toggle z t=k ↔ z=toggle k t := by
  constructor
  · intro h
    rw [← h,toggle_twice]
  · intro h
    rw [h,toggle_twice]
theorem x_delta (k t : Nat) : (Gate.x t).apply (delta k) = delta (toggle k t) := by
  funext z
  simp only [Gate.apply,delta,toggle_eq_iff]
def foldX (ts : List Nat) (k : Nat) : Nat := ts.foldl toggle k
theorem x_program_delta (ts : List Nat) (k : Nat) :
    (ts.map Gate.x).foldl (fun a g => g.apply a) (delta k) =
      delta (foldX ts k) := by
  induction ts generalizing k with
  | nil => rfl
  | cons t ts ih =>
    simp only [List.map_cons,List.foldl_cons,x_delta,foldX]
    exact ih (toggle k t)
theorem toggle_bit (z t j : Nat) :
    (toggle z t).testBit j = xor (z.testBit j) (decide (t=j)) := by
  rw [toggle,Nat.testBit_xor,Nat.shiftLeft_eq,Nat.one_mul,Nat.testBit_two_pow]
theorem foldX_disjoint (ts : List Nat) (k j : Nat)
    (h : j ∉ ts) : (foldX ts k).testBit j=k.testBit j := by
  induction ts generalizing k with
  | nil => rfl
  | cons t ts ih =>
    simp only [List.mem_cons,not_or] at h
    have he : t≠j := Ne.symm h.1
    change (foldX ts (toggle k t)).testBit j=k.testBit j
    rw [ih _ h.2,toggle_bit]
    simp [he]
theorem foldX_bits (ts : List Nat) (k j : Nat) (hn : ts.Nodup) :
    (foldX ts k).testBit j = xor (k.testBit j) (decide (j ∈ ts)) := by
  induction ts generalizing k with
  | nil => simp [foldX]
  | cons t ts ih =>
    rw [List.nodup_cons] at hn
    change (foldX ts (toggle k t)).testBit j = _
    by_cases h : j=t
    · subst j
      rw [foldX_disjoint ts _ _ hn.1,toggle_bit]
      simp
    · rw [ih _ hn.2,toggle_bit]
      have he : t≠j := Ne.symm h
      simp [he,h]
theorem foldX_width (ts : List Nat) (k n : Nat) (hk : k<2^n)
    (ht : ∀ t ∈ ts, t<n) : foldX ts k<2^n := by
  induction ts generalizing k with
  | nil => exact hk
  | cons t ts ih =>
    change foldX ts (toggle k t)<2^n
    apply ih
    · unfold toggle
      apply Nat.xor_lt_two_pow hk
      rw [Nat.shiftLeft_eq,Nat.one_mul]
      exact Nat.pow_lt_pow_of_lt (by decide) (ht t (by simp))
    · intro u hu
      exact ht u (by simp [hu])

theorem no_ticket_if_absent (xs : List Nat) (k : Nat) (v : BitString)
    (hn : k∉xs) :
    xs.flatMap (fun z => if z=k then [v] else []) = [] := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.mem_cons,not_or] at hn
    simp [Ne.symm hn.1,ih hn.2]
theorem one_ticket_if_present (xs : List Nat) (k : Nat) (v : BitString)
    (hn : xs.Nodup) (hm : k∈xs) :
    xs.flatMap (fun z => if z=k then [v] else []) = [v] := by
  induction xs with
  | nil => simp at hm
  | cons x xs ih =>
    rw [List.nodup_cons] at hn
    simp only [List.mem_cons] at hm
    rcases hm with h | h
    · subst x
      simp [no_ticket_if_absent xs k v hn.1]
    · have he : x≠k := by intro he; subst x;exact hn.1 h
      simp [he,ih hn.2 h]
theorem delta_circuit_tickets (c : Circuit) (k : Nat)
    (ha : c.amplitude = delta k) (hk : k<2^c.width) :
    c.tickets=[c.outcome k] := by
  unfold Circuit.tickets
  have he : (fun z => List.replicate (c.weight z) (c.outcome z)) =
      (fun z => if z=k then [c.outcome k] else []) := by
    funext z
    by_cases h : z=k
    · subst z
      simp [Circuit.weight,ha,delta]
    · simp [Circuit.weight,ha,delta,h]
  rw [he]
  exact one_ticket_if_present _ _ _ (List.nodup_range) (List.mem_range.mpr hk)

theorem filter_nodup {α : Type} (xs : List α) (p : α → Bool) (h : xs.Nodup) :
    (xs.filter p).Nodup := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    rw [List.nodup_cons] at h
    cases hp : p x
    · simpa [List.filter_cons,hp] using ih h.2
    · rw [List.filter_cons_of_pos hp,List.nodup_cons]
      exact ⟨fun hm => h.1 (List.mem_filter.mp hm).1,ih h.2⟩
def chosenBit (f : Formula) (a : Assignment f.width) (t : Nat) : Bool :=
  if h : t<f.width then a ⟨t,h⟩ else false
def basisCircuit (f : Formula) (a : Assignment f.width) : Circuit :=
  let ts := (List.range f.width).filter (chosenBit f a)
  ⟨f.width,ts.map Gate.x,List.range f.width⟩
theorem basis_prepare_witness (f : Formula) (a : Assignment f.width)
    (ha : evalFormula f a=true) :
    (basisCircuit f a).tickets.length=1 ∧
      count (verifyBits f) (basisCircuit f a).tickets=1 := by
  let ts := (List.range f.width).filter (chosenBit f a)
  let k := foldX ts 0
  let c := basisCircuit f a
  have ht : ∀ t∈ts, t<f.width := by
    intro t hm
    exact List.mem_range.mp (List.mem_filter.mp hm).1
  have hn : ts.Nodup := filter_nodup _ _ List.nodup_range
  have hk : k<2^c.width := foldX_width ts 0 f.width (Nat.pow_pos (by decide)) ht
  have ham : c.amplitude=delta k := by
    unfold c basisCircuit Circuit.amplitude
    exact x_program_delta ts 0
  have hticket := delta_circuit_tickets c k ham hk
  have hb : ∀ i : Fin f.width, k.testBit i.val = a i := by
    intro i
    unfold k
    rw [foldX_bits ts 0 i.val hn]
    simp only [Nat.zero_testBit,Bool.false_xor]
    have he : i.val ∈ ts ↔ a i=true := by
      simp [ts,chosenBit,i.isLt]
    cases hav : a i <;> simp [he,hav]
  have hverify : verifyBits f (c.outcome k)=true := by
    have hw : (c.outcome k).length=f.width := by simp [c,basisCircuit,Circuit.outcome]
    have eq : bitsAssignment f.width (c.outcome k)=a := by
      funext i
      have hi : i.val < (c.outcome k).length := by simpa [hw] using i.isLt
      unfold bitsAssignment
      rw [List.getElem?_eq_getElem hi]
      simp [c,basisCircuit,Circuit.outcome,hb i]
    simp [verifyBits,hw,eq,ha]
  change c.tickets.length=1 ∧ count (verifyBits f) c.tickets=1
  rw [hticket]
  simp [count,hverify]

#print axioms x_program_delta
#print axioms delta_circuit_tickets
#print axioms basis_prepare_witness
end AXIOM.Hpoly
