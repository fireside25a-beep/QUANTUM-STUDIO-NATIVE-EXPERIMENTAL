import BasisPreparation
namespace AXIOM.Hpoly
theorem basis_gate_bound (f : Formula) (a : Assignment f.width) :
    (basisCircuit f a).gates.length ≤ f.width := by
  unfold basisCircuit
  simp only [List.length_map]
  calc
    _ ≤ (List.range f.width).length := List.length_filter_le _ _
    _ = f.width := List.length_range

theorem basis_readout_width (f : Formula) (a : Assignment f.width) :
    (basisCircuit f a).readout.length = f.width := by simp [basisCircuit]

theorem basis_circuit_size (f : Formula) (a : Assignment f.width) :
    (basisCircuit f a).size ≤ 3*f.width := by
  have hg := basis_gate_bound f a
  have hw := basis_readout_width f a
  have ht : (basisCircuit f a).width=f.width := rfl
  unfold Circuit.size
  omega

theorem basis_circuit_valid (f : Formula) (a : Assignment f.width) :
    (basisCircuit f a).valid = true := by
  unfold basisCircuit Circuit.valid
  simp only [Bool.and_eq_true,List.all_eq_true,List.mem_map,List.mem_filter,List.mem_range]
  constructor
  · intro g hg
    obtain ⟨t,ht,rfl⟩ := hg
    simp [Gate.valid,ht.1]
  · intro t ht
    simpa using ht

theorem x_h_count_zero (ts : List Nat) :
    count (fun g : Gate => match g with | .h _ => true | _ => false) (ts.map Gate.x)=0 := by
  induction ts with
  | nil => rfl
  | cons t ts ih => simp [count,ih]

theorem basis_circuit_normalized (f : Formula) (a : Assignment f.width)
    (h : evalFormula f a=true) : (basisCircuit f a).normalized := by
  have hp := (basis_prepare_witness f a h).1
  unfold Circuit.normalized
  rw [hp]
  have hz : (basisCircuit f a).hCount=0 := x_h_count_zero _
  rw [hz]

/-- An unconditional, constructive generator theorem for all Horn 3-CNF.
    No condition on separator width. The solver is the formally proved
    bounded forward-chaining procedure. -/
theorem horn_generator_closure {n : Nat} (rs : List (Horn.Rule3 n)) :
    match Horn.solve (rs.map Subtype.val) with
    | .sat a =>
      let f := Horn.toFormula rs
      let c := basisCircuit f a
      c.valid=true ∧ c.normalized ∧ c.gates.length ≤ n ∧
        c.readout.length=n ∧ count (verifyBits f) c.tickets=1
    | .unsat => ¬ Satisfiable (Horn.toFormula rs)
    | .exhausted => False := by
  have h := Horn.horn_3cnf_closed rs
  cases hs : Horn.solve (rs.map Subtype.val) with
  | sat a =>
    rw [hs] at h
    exact ⟨basis_circuit_valid _ _,basis_circuit_normalized _ _ h,
      basis_gate_bound _ _,basis_readout_width _ _,(basis_prepare_witness _ _ h).2⟩
  | unsat => rw [hs] at h; exact h
  | exhausted => rw [hs] at h; exact h

theorem verified_protocol_two_thirds (g : UniformGenerator) (q : Polynomial)
    (h : VerifiedDecisionProtocol g q) (f : Formula) :
    let xs := (g.generate (encodeFormula f)).tickets
    let ys := trials xs (2*q.at (encodeFormula f).length)
    (Satisfiable f → 2*ys.length ≤ 3*count (acceptAny (verifyBits f)) ys) ∧
    (¬ Satisfiable f → 3*count (acceptAny (verifyBits f)) ys ≤ ys.length) := by
  dsimp
  have h' := h f
  dsimp at h'
  constructor
  · intro hs
    have hp := h'.2.1 hs
    omega
  · intro hf
    rw [h'.2.2 hf]
    simp

#print axioms basis_gate_bound
#print axioms basis_circuit_valid
#print axioms basis_circuit_normalized
#print axioms horn_generator_closure
#print axioms verified_protocol_two_thirds
end AXIOM.Hpoly
