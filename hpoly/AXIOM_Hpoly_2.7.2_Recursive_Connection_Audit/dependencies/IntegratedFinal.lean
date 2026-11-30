import MarkedCircuit
namespace AXIOM.Hpoly.NativeOracle

theorem gate_encoding_bound (w : Nat) (g : Gate) (h : g.valid w=true) :
    g.encode.length ≤ 3*(w+1)+2 := by
  cases g with
  | x t =>
    simp [Gate.valid] at h
    simp [Gate.encode,unary_length]
    omega
  | h t =>
    simp [Gate.valid] at h
    simp [Gate.encode,unary_length]
    omega
  | cx a t =>
    simp [Gate.valid,Bool.and_eq_true] at h
    simp [Gate.encode,unary_length]
    omega
  | ccx a b t =>
    simp [Gate.valid,Bool.and_eq_true] at h
    simp [Gate.encode,unary_length]
    omega

theorem circuit_encoding_bound (c : Circuit) (h : c.valid=true) :
    c.encode.length ≤ 9*(c.size+1)^2 := by
  let s := c.size+1
  have hw : c.width+1≤s := by simp [s,Circuit.size]; omega
  have hg : c.gates.length≤s := by simp [s,Circuit.size]; omega
  have hr : c.readout.length≤s := by simp [s,Circuit.size]; omega
  have hs : 0<s := by simp [s]
  have hv := h
  simp only [Circuit.valid,Bool.and_eq_true,List.all_eq_true] at hv
  have hgate := Tseitin.encoding_flatmap_bound c.gates Gate.encode (3*(c.width+1)+2)
    (fun g hm => gate_encoding_bound _ _ (hv.1 g hm))
  have hread := Tseitin.encoding_flatmap_bound c.readout unary (c.width+1) (by
    intro i hi
    have hlt : i<c.width := by simpa using hv.2 i hi
    simp [unary_length]; omega)
  have h1 : 3*(c.width+1)+2≤5*s := by omega
  have h2 := Nat.mul_le_mul hg h1
  have h3 := Nat.mul_le_mul hr hw
  rw [show s*(5*s)=5*s^2 by rw [Nat.pow_two]; ac_rfl] at h2
  rw [show s*s=s^2 by rw [Nat.pow_two]] at h3
  have hlin := RecursiveGenerator.linear_le_L2 c.size
  change s≤s^2 at hlin
  simp only [Circuit.encode,List.length_append,unary_length]
  change c.width+1+(c.gates.length+1)+(c.gates.flatMap Gate.encode).length+
    (c.readout.length+1)+(c.readout.flatMap unary).length ≤ 9*s^2
  have hheader : c.width+1+(c.gates.length+1)+(c.readout.length+1)≤3*s := by
    simp [s,Circuit.size]
    omega
  omega

theorem marked_encoding_polynomial (f : Formula) :
    (markedCircuit f).encode.length ≤ 74529*((encodeFormula f).length+1)^2 := by
  let L := (encodeFormula f).length
  have hn := encoding_width_bound f
  have hm := encoding_clause_bound f
  have hs := markedCircuit_size f
  have hbound : (markedCircuit f).size+1≤91*(L+1) := by omega
  have hp := Nat.pow_le_pow_left hbound 2
  have h := circuit_encoding_bound (markedCircuit f) (markedCircuit_valid f)
  have hmul := Nat.mul_le_mul_left 9 hp
  rw [Nat.mul_pow] at hmul
  have he : 9*(91^2*(L+1)^2)=74529*(L+1)^2 := by
    rw [← Nat.mul_assoc]
  rw [he] at hmul
  exact Nat.le_trans h hmul

/-- Constructive one-round compiler and the central theorem, retaining
    exactly the inherited assumptions in the complexity-class implication. -/
theorem integrated_quantum_axiom (cook : UniformCookLevin)
    (compile : UniformMeasuredCompilation) :
    (∀ f : Formula,
      (markedCircuit f).valid=true ∧ (markedCircuit f).normalized ∧
      (markedCircuit f).readout.length=1 ∧
      (markedCircuit f).encode.length≤74529*((encodeFormula f).length+1)^2 ∧
      (markedCircuit f).tickets.length=2^f.width ∧
      count (acceptBit true) (markedCircuit f).tickets =
        count (evalMask f) (List.range (2^f.width))) ∧
    (Hpoly → ∀ L : Language, NP L ∨ coNP L → BQP L) := by
  refine ⟨?_,Hpoly_implies_NP_union_coNP_subset_BQP cook compile⟩
  intro f
  have h := marked_final f
  exact ⟨h.1,h.2.1,h.2.2.1,marked_encoding_polynomial f,h.2.2.2.2⟩

/-- Exact unique-model probability for this concrete quantum circuit,
    derived from the original gate semantics, not a simulated observation. -/
theorem marked_unique_probability (n : Nat) :
    (markedCircuit (zeroFormula n)).tickets.length=2^n ∧
    count (acceptBit true) (markedCircuit (zeroFormula n)).tickets=1 := by
  have h := marked_probability (zeroFormula n)
  change (markedCircuit (zeroFormula n)).tickets.length=2^n ∧
    count (acceptBit true) (markedCircuit (zeroFormula n)).tickets=
      count (evalMask (zeroFormula n)) (List.range (2^n)) at h
  rw [zero_formula_count] at h
  exact h

#print axioms marked_encoding_polynomial
#print axioms integrated_quantum_axiom
#print axioms marked_unique_probability
end AXIOM.Hpoly.NativeOracle
