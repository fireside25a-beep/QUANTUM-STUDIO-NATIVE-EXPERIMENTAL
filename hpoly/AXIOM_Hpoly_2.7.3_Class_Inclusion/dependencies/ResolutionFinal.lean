import TernaryBackdoor
namespace AXIOM.Hpoly
namespace BinaryProjection

theorem ternary_width_bound (f : Formula) : (ternaryBackdoor f).length≤f.width := by
  unfold ternaryBackdoor
  simpa using List.length_filter_le _ (List.finRange f.width)

theorem binary_residual_length (f : Formula) (b : Assignment f.width) :
    (binaryResidual f b).length≤f.clauses.length+f.width := by
  unfold binaryResidual
  simp only [List.length_append,List.length_map]
  have hm := List.length_filterMap_le (f:=residualBinaryClause f b) (l:=f.clauses)
  have hn := ternary_width_bound f
  omega

theorem binary_mark_empty (f : Formula) (h : isBinary f) :
    ternaryBackdoor f=[] := by
  unfold ternaryBackdoor
  apply List.filter_eq_nil_iff.mpr
  intro i hi
  cases he : (ternaryCandidates f).contains i
  · simp [he]
  · have hm : i∈ternaryCandidates f := by simpa using he
    obtain ⟨c,hc,hh⟩ := List.mem_filterMap.mp hm
    have hl := h c hc
    unfold ternaryCandidates at hm
    have hne : c.val.length≠3 := by omega
    simp [hne] at hh

theorem binary_free_empty (f : Formula) (h : isBinary f) : freeTernary f=[] := by
  simp [freeTernary,binary_mark_empty f h]

theorem every_binary_one_leaf (f : Formula) (h : isBinary f) : (generateT f).leaves=1 := by
  unfold generateT
  rw [binary_free_empty f h]
  rfl

/-- Packed symmetric matrix cost model. At each stage the complete
row/column scan, positive/negative pair scan and recovery storage are
dominated by a constant times the square of the slot count. -/
def packedMatrixCharge (n m : Nat) : Nat :=
  16*(m+1)+64*(n+1)*(2*n+1)^2

theorem packed_matrix_polynomial (n m L : Nat) (hn : n≤L) (hm : m≤2*L) :
    packedMatrixCharge n m ≤ 320*(L+1)^3 := by
  let N := L+1
  have hn1 : n+1≤N := by dsimp [N];omega
  have hs : 2*n+1≤2*N := by dsimp [N];omega
  have hq := Nat.pow_le_pow_left hs 2
  have he : (2*N)^2=4*N^2 := by rw [Nat.mul_pow]
  rw [he] at hq
  have hp := Nat.mul_le_mul hn1 hq
  have he1 : N*(4*N^2)=4*N^3 := by rw [Nat.pow_succ N 2];ac_rfl
  rw [he1] at hp
  have hN : 0<N := by dsimp [N];omega
  have hl : N≤N^3 := by simpa using Nat.pow_le_pow_right hN (by decide : 1≤3)
  unfold packedMatrixCharge
  change 16*(m+1)+64*(n+1)*(2*n+1)^2 ≤ 320*N^3
  rw [Nat.mul_assoc 64]
  dsimp [N] at hn1 hm
  change m≤2*L at hm
  have hml : m+1≤2*N := by dsimp [N];omega
  omega

def ternaryCircuit (f : Formula) : Circuit :=
  basisCircuit f ((generateT f).witness.getD (fun _ => false))

/-- Operation-accounting majorant for the packed resolver. The per-leaf
charge includes the input rebuild and fixed-unit insertion. The charge
does not depend on the number of satisfying assignments or on ticket
enumeration. -/
def ternaryCompleteWork (f : Formula) : Nat :=
  let L := (encodeFormula f).length
  32*(L+1)^2 +
    (generateT f).leaves*(packedMatrixCharge f.width (f.clauses.length+f.width)+32*(L+1)^2) +
    2*((ternaryCircuit f).size+verifierWork f)

theorem ternary_full_bound (f : Formula) :
    ternaryCompleteWork f ≤ 512*2^(freeTernary f).length*((encodeFormula f).length+1)^3 := by
  let L := (encodeFormula f).length
  let N := L+1
  let t := 2^(freeTernary f).length
  have hn : f.width≤L := encoding_width_bound f
  have hm : f.clauses.length≤L := encoding_clause_bound f
  have hleaf := (searchT_bound f (freeTernary f) (RecursiveGenerator.forcedUnit f)).2
  change (generateT f).leaves≤t at hleaf
  have hmatrix := packed_matrix_polynomial f.width (f.clauses.length+f.width) L hn (by omega)
  change packedMatrixCharge f.width (f.clauses.length+f.width)≤320*N^3 at hmatrix
  have hN : 0<N := by dsimp [N];omega
  have h2 : N^2≤N^3 := Nat.pow_le_pow_right hN (by decide)
  have h1 : N≤N^3 := by simpa using Nat.pow_le_pow_right hN (by decide : 1≤3)
  have ht : 0<t := Nat.pow_pos (by decide)
  have hper : packedMatrixCharge f.width (f.clauses.length+f.width)+32*N^2≤352*N^3 := by omega
  have hh := Nat.mul_le_mul hleaf hper
  rw [show t*(352*N^3)=352*(t*N^3) by ac_rfl] at hh
  have hb : N^3≤t*N^3 := by simpa using Nat.mul_le_mul_right (N^3) (show 1≤t by omega)
  have hsize := basis_circuit_size f ((generateT f).witness.getD (fun _ => false))
  change (ternaryCircuit f).size≤3*f.width at hsize
  have hv : verifierWork f≤6*N^2 := verifier_total_work f
  unfold ternaryCompleteWork
  change 32*N^2+(generateT f).leaves*
    (packedMatrixCharge f.width (f.clauses.length+f.width)+32*N^2)+
    2*((ternaryCircuit f).size+verifierWork f)≤512*t*N^3
  rw [show 512*t*N^3=512*(t*N^3) by ac_rfl]
  have hw : f.width≤N := by dsimp [N];omega
  omega

theorem ternary_log_polynomial (f : Formula) (d : Nat)
    (h : 2^(freeTernary f).length≤((encodeFormula f).length+1)^d) :
    ternaryCompleteWork f≤512*((encodeFormula f).length+1)^(d+3) := by
  have h1 := ternary_full_bound f
  have h2 := Nat.mul_le_mul_left 512 (Nat.mul_le_mul_right (((encodeFormula f).length+1)^3) h)
  rw [Nat.mul_assoc] at h1
  rw [←Nat.pow_add] at h2
  exact Nat.le_trans h1 h2

theorem ternary_total_contract (f : Formula) :
    let c := ternaryCircuit f
    c.valid=true ∧ c.normalized ∧ c.gates.length≤f.width ∧ c.readout.length=f.width ∧
    c.tickets.length=1 ∧
    (Satisfiable f → count (verifyBits f) c.tickets=1) ∧
    (¬Satisfiable f → count (verifyBits f) c.tickets=0) := by
  dsimp
  let a := (generateT f).witness.getD (fun _ => false)
  refine ⟨basis_circuit_valid f a,RecursiveGenerator.basis_normalized_any f a,
    basis_gate_bound f a,basis_readout_width f a,RecursiveGenerator.basis_single_ticket_any f a,?_,?_⟩
  · intro hs
    have hc := generateT_correct f
    cases he : (generateT f).witness with
    | none => rw [he] at hc; exact False.elim (hc hs)
    | some w =>
      rw [he] at hc
      simpa [ternaryCircuit,he] using (basis_prepare_witness f w hc).2
  · intro hn; exact validation_sound _ _ (reject_unsat f hn)

theorem resolution_generator_final (f : Formula) (d : Nat)
    (h : 2^(freeTernary f).length≤((encodeFormula f).length+1)^d) :
    let c := ternaryCircuit f
    let ys := trials c.tickets 2
    c.valid=true ∧ c.normalized ∧ c.gates.length≤f.width ∧ c.readout.length=f.width ∧
    (Satisfiable f → 3*ys.length≤4*count (acceptAny (verifyBits f)) ys) ∧
    (¬Satisfiable f → count (acceptAny (verifyBits f)) ys=0) ∧
    ternaryCompleteWork f≤512*((encodeFormula f).length+1)^(d+3) := by
  dsimp
  have hc := ternary_total_contract f
  dsimp at hc
  rcases hc with ⟨hv,hn,hg,hr,ht,hs,hu⟩
  refine ⟨hv,hn,hg,hr,?_,?_,ternary_log_polynomial f d h⟩
  · intro hf
    have hgood := hs hf
    have hq : 1*count (verifyBits f) (ternaryCircuit f).tickets≥(ternaryCircuit f).tickets.length := by
      rw [hgood,ht];decide
    exact amplified_cnf f _ 1 (by decide) hq
  · intro hf; exact cnf_unsat_amplification f _ 2 hf

theorem binary_resolved_polynomial (f : Formula) (h : isBinary f) :
    ternaryCompleteWork f≤512*((encodeFormula f).length+1)^3 := by
  have hh := ternary_full_bound f
  rw [binary_free_empty f h] at hh
  simpa using hh

theorem nonunit_family_binary (k : Nat) : isBinary (RecursiveGenerator.nonunitFamily k) := by
  intro c hc
  simp only [RecursiveGenerator.nonunitFamily,List.mem_append,List.mem_map] at hc
  rcases hc with ⟨j,_,rfl⟩ | ⟨j,_,rfl⟩ <;>
    simp [RecursiveGenerator.pairClause,RecursiveGenerator.implyClause]

theorem old_adversary_one_leaf (k : Nat) :
    (generateT (RecursiveGenerator.nonunitFamily k)).leaves=1 :=
  every_binary_one_leaf _ (nonunit_family_binary k)

theorem old_adversary_cubic (k : Nat) :
    ternaryCompleteWork (RecursiveGenerator.nonunitFamily k)≤
      512*((encodeFormula (RecursiveGenerator.nonunitFamily k)).length+1)^3 :=
  binary_resolved_polynomial _ (nonunit_family_binary k)

#print axioms packed_matrix_polynomial
#print axioms ternary_full_bound
#print axioms resolution_generator_final
#print axioms old_adversary_one_leaf
#print axioms old_adversary_cubic
end BinaryProjection
end AXIOM.Hpoly
