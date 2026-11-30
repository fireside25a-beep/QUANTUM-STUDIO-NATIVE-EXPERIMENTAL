import DiagonalFinal
namespace AXIOM.Hpoly
namespace BinaryProjection
open RecursiveGenerator (forcedUnit SearchResult)

/-- The four sign combinations of a fixed ordered pair are checked
against the original input. A positive first literal is certified true,
with no assumption about the assignment or SAT answers. -/
def hasTriple (f : Formula) (i j k : Fin f.width) (s t : Bool) : Bool :=
  f.clauses.any (fun c => decide (c.val=[⟨i,true⟩,⟨j,s⟩,⟨k,t⟩]))
def blockDetected (f : Formula) (i : Fin f.width) : Bool :=
  f.clauses.any (fun c =>
    match c.val with
    | [l,u,v] => decide (l.idx=i) && l.positive && !u.positive && !v.positive &&
        hasTriple f i u.idx v.idx false true &&
        hasTriple f i u.idx v.idx true false &&
        hasTriple f i u.idx v.idx true true
    | _ => false)
def forcedBlock (f : Formula) (i : Fin f.width) : Bool :=
  forcedUnit f i || blockDetected f i

theorem triple_eval (f : Formula) (a : Assignment f.width) (i j k : Fin f.width) (s t : Bool)
    (ha : evalFormula f a=true) (h : hasTriple f i j k s t=true) :
    a i=true ∨ a j=s ∨ a k=t := by
  obtain ⟨c,hc,he⟩ := List.any_eq_true.mp h
  have hc' : c.val=[⟨i,true⟩,⟨j,s⟩,⟨k,t⟩] := of_decide_eq_true he
  have hv := List.all_eq_true.mp ha c hc
  simpa [evalClause,evalLiteral,hc'] using hv

theorem detected_block_sound (f : Formula) (a : Assignment f.width)
    (ha : evalFormula f a=true) (i : Fin f.width) (h : blockDetected f i=true) :
    a i=true := by
  obtain ⟨c,hc,he⟩ := List.any_eq_true.mp h
  cases hls : c.val with
  | nil => simp [hls] at he
  | cons l ls =>
    cases ls with
    | nil => simp [hls] at he
    | cons u us =>
      cases us with
      | nil => simp [hls] at he
      | cons v vs =>
        cases vs with
        | cons z zs => simp [hls] at he
        | nil =>
          simp only [hls,Bool.and_eq_true,decide_eq_true_eq,Bool.not_eq_true] at he
          rcases he with ⟨⟨⟨⟨⟨⟨hi,hl⟩,hu⟩,hv⟩,h01⟩,h10⟩,h11⟩
          have h00 : hasTriple f i u.idx v.idx false false=true := by
            apply List.any_eq_true.mpr
            refine ⟨c,hc,?_⟩
            rw [hls]
            apply decide_eq_true
            cases l; cases u; cases v
            simp_all
          have h0 := triple_eval f a i u.idx v.idx false false ha h00
          have h1 := triple_eval f a i u.idx v.idx false true ha h01
          have h2 := triple_eval f a i u.idx v.idx true false ha h10
          have h3 := triple_eval f a i u.idx v.idx true true ha h11
          cases hj : a u.idx <;> cases hk : a v.idx <;> simp_all

theorem forced_block_sound (f : Formula) (a : Assignment f.width) (ha : evalFormula f a=true)
    (i : Fin f.width) (hi : forcedBlock f i=true) : a i=true := by
  unfold forcedBlock at hi
  simp only [Bool.or_eq_true] at hi
  rcases hi with h|h
  · exact RecursiveGenerator.forcedUnit_sound f a ha i h
  · exact detected_block_sound f a ha i h

def freeBlock (f : Formula) : List (Fin f.width) :=
  (ternaryBackdoor f).filter (fun i => !forcedBlock f i)
def generateBlock (f : Formula) : SearchResult f.width :=
  searchT f (freeBlock f) (forcedBlock f)

theorem block_compatible (f : Formula) (a : Assignment f.width) (ha : evalFormula f a=true) :
    compatibleT f a (forcedBlock f) (freeBlock f) := by
  intro i hi hn
  cases hf : forcedBlock f i
  · have hm : i∈freeBlock f := by simp [freeBlock,hi,hf]
    exact False.elim (hn hm)
  · exact forced_block_sound f a ha i hf

theorem block_generate_correct (f : Formula) :
    match (generateBlock f).witness with
    | some a => evalFormula f a=true
    | none => ¬Satisfiable f := by
  cases he : (generateBlock f).witness with
  | some a => exact searchT_sound f _ _ a he
  | none =>
    intro hs
    obtain ⟨a,ha⟩ := hs
    have h := searchT_complete f _ _ a ha (block_compatible f a ha)
    change (generateBlock f).witness.isSome=true at h
    simp [he] at h

theorem block_search_bound (f : Formula) :
    0<(generateBlock f).leaves ∧ (generateBlock f).leaves≤2^(freeBlock f).length :=
  searchT_bound f _ _

theorem family3_hasTriple (k : Nat) (i : Fin k) (s t : Bool) :
    hasTriple (family3 k) (markId i) (0 : Fin (k+2)) (anchor1 k) s t=true := by
  apply List.any_eq_true.mpr
  exact ⟨blockClause k s t i,family3_clause_mem k s t i,by simp [blockClause]⟩

theorem family3_forced_block (k : Nat) (i : Fin k) :
    forcedBlock (family3 k) (markId i)=true := by
  unfold forcedBlock
  simp only [Bool.or_eq_true]
  right
  apply List.any_eq_true.mpr
  refine ⟨blockClause k false false i,family3_clause_mem k false false i,?_⟩
  simp [blockClause,family3_hasTriple]

theorem family3_free_block_empty (k : Nat) : freeBlock (family3 k)=[] := by
  unfold freeBlock
  apply List.filter_eq_nil_iff.mpr
  intro i hi
  rw [family3_backdoor] at hi
  obtain ⟨j,_,rfl⟩ := List.mem_map.mp hi
  simp [family3_forced_block]

theorem family3_block_one_leaf (k : Nat) : (generateBlock (family3 k)).leaves=1 := by
  unfold generateBlock
  rw [family3_free_block_empty]
  rfl

def blockCircuit (f : Formula) : Circuit :=
  basisCircuit f ((generateBlock f).witness.getD (fun _ => false))
theorem block_circuit_contract (f : Formula) :
    let c := blockCircuit f
    c.valid=true ∧ c.normalized ∧ c.gates.length≤f.width ∧ c.readout.length=f.width ∧
    c.tickets.length=1 ∧ (Satisfiable f → count (verifyBits f) c.tickets=1) ∧
    (¬Satisfiable f → count (verifyBits f) c.tickets=0) := by
  dsimp
  let a := (generateBlock f).witness.getD (fun _ => false)
  refine ⟨basis_circuit_valid f a,RecursiveGenerator.basis_normalized_any f a,
    basis_gate_bound f a,basis_readout_width f a,RecursiveGenerator.basis_single_ticket_any f a,?_,?_⟩
  · intro hs
    have hc := block_generate_correct f
    cases he : (generateBlock f).witness with
    | none => rw [he] at hc; exact False.elim (hc hs)
    | some w =>
      rw [he] at hc
      simpa [blockCircuit,he] using (basis_prepare_witness f w hc).2
  · intro hn; exact validation_sound _ _ (reject_unsat f hn)

/-- Conservative detector charge, counting bounded-record comparisons.
The formal detector may scan every clause for each variable and three
additional scans for a candidate. The native path scans seeds directly. -/
def detectorCharge (n m : Nat) : Nat := 64*(n+1)*(m+1)^2

theorem detector_bound (f : Formula) :
    detectorCharge f.width f.clauses.length≤64*((encodeFormula f).length+1)^3 := by
  let L := (encodeFormula f).length
  have hn : f.width+1≤L+1 := by have h := encoding_width_bound f;omega
  have hm : f.clauses.length+1≤L+1 := by have h := encoding_clause_bound f;omega
  have h := Nat.mul_le_mul hn (Nat.pow_le_pow_left hm 2)
  unfold detectorCharge
  rw [Nat.mul_assoc]
  apply Nat.mul_le_mul_left
  rw [Nat.pow_succ (L+1) 2,Nat.mul_comm ((L+1)^2) (L+1)]
  exact h

def blockCompleteWork (f : Formula) : Nat :=
  let L := (encodeFormula f).length
  32*(L+1)^2 + 64*(L+1)^3 +
    (generateBlock f).leaves*(packedMatrixCharge f.width (f.clauses.length+f.width)+32*(L+1)^2) +
    2*((blockCircuit f).size+verifierWork f)

theorem block_full_bound (f : Formula) :
    blockCompleteWork f ≤ 640*2^(freeBlock f).length*((encodeFormula f).length+1)^3 := by
  let L := (encodeFormula f).length
  let N := L+1
  let t := 2^(freeBlock f).length
  have hn : f.width≤L := encoding_width_bound f
  have hm : f.clauses.length≤L := encoding_clause_bound f
  have hleaf := (searchT_bound f (freeBlock f) (forcedBlock f)).2
  change (generateBlock f).leaves≤t at hleaf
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
  have hsize := basis_circuit_size f ((generateBlock f).witness.getD (fun _ => false))
  change (blockCircuit f).size≤3*f.width at hsize
  have hv : verifierWork f≤6*N^2 := verifier_total_work f
  unfold blockCompleteWork
  change 32*N^2+64*N^3+(generateBlock f).leaves*
    (packedMatrixCharge f.width (f.clauses.length+f.width)+32*N^2)+
    2*((blockCircuit f).size+verifierWork f)≤640*t*N^3
  rw [show 640*t*N^3=640*(t*N^3) by ac_rfl]
  have hw : f.width≤N := by dsimp [N];omega
  omega

theorem block_log_polynomial (f : Formula) (d : Nat)
    (h : 2^(freeBlock f).length≤((encodeFormula f).length+1)^d) :
    blockCompleteWork f≤640*((encodeFormula f).length+1)^(d+3) := by
  have h1 := block_full_bound f
  have h2 := Nat.mul_le_mul_left 640 (Nat.mul_le_mul_right (((encodeFormula f).length+1)^3) h)
  rw [Nat.mul_assoc] at h1
  rw [←Nat.pow_add] at h2
  exact Nat.le_trans h1 h2

theorem block_generator_final (f : Formula) (d : Nat)
    (h : 2^(freeBlock f).length≤((encodeFormula f).length+1)^d) :
    let c := blockCircuit f
    let ys := trials c.tickets 2
    c.valid=true ∧ c.normalized ∧ c.gates.length≤f.width ∧ c.readout.length=f.width ∧
    (Satisfiable f → 3*ys.length≤4*count (acceptAny (verifyBits f)) ys) ∧
    (¬Satisfiable f → count (acceptAny (verifyBits f)) ys=0) ∧
    blockCompleteWork f≤640*((encodeFormula f).length+1)^(d+3) := by
  dsimp
  have hc := block_circuit_contract f
  dsimp at hc
  rcases hc with ⟨hv,hn,hg,hr,ht,hs,hu⟩
  refine ⟨hv,hn,hg,hr,?_,?_,block_log_polynomial f d h⟩
  · intro hf
    have hgood := hs hf
    have hq : 1*count (verifyBits f) (blockCircuit f).tickets≥(blockCircuit f).tickets.length := by
      rw [hgood,ht];decide
    exact amplified_cnf f _ 1 (by decide) hq
  · intro hf; exact cnf_unsat_amplification f _ 2 hf

theorem family3_block_cubic (k : Nat) :
    blockCompleteWork (family3 k)≤640*((encodeFormula (family3 k)).length+1)^3 := by
  have h := block_full_bound (family3 k)
  rw [family3_free_block_empty] at h
  simpa using h

theorem diagonal_family_closed (k : Nat) :
    let f := family3 k
    (generateT f).leaves=2^k ∧ (generateBlock f).leaves=1 ∧
    blockCompleteWork f≤640*((encodeFormula f).length+1)^3 ∧
    count (verifyBits f) (blockCircuit f).tickets=1 := by
  dsimp
  exact ⟨family3_exact_leaves k,family3_block_one_leaf k,family3_block_cubic k,
    (block_circuit_contract (family3 k)).2.2.2.2.2.1 (family3_sat k)⟩

/-- A decidable structural condition suffices for a polynomial complete
protocol on arbitrary explicit 3-CNF, not just the example family. -/
theorem all_marked_certified_final (f : Formula)
    (h : ∀ i∈ternaryBackdoor f,forcedBlock f i=true) :
    let c := blockCircuit f
    (generateBlock f).leaves=1 ∧ blockCompleteWork f≤640*((encodeFormula f).length+1)^3 ∧
    c.valid=true ∧ c.normalized ∧ c.gates.length≤f.width ∧ c.readout.length=f.width ∧
    (Satisfiable f → count (verifyBits f) c.tickets=1) ∧
    (¬Satisfiable f → count (verifyBits f) c.tickets=0) := by
  have hn : freeBlock f=[] := by
    unfold freeBlock
    apply List.filter_eq_nil_iff.mpr
    intro i hi
    simp [h i hi]
  have hl : (generateBlock f).leaves=1 := by
    unfold generateBlock
    rw [hn]
    rfl
  have hw := block_full_bound f
  rw [hn] at hw
  simp only [List.length_nil,Nat.pow_zero,Nat.mul_one] at hw
  have hc := block_circuit_contract f
  dsimp at hc ⊢
  exact ⟨hl,hw,hc.1,hc.2.1,hc.2.2.1,hc.2.2.2.1,hc.2.2.2.2.2.1,hc.2.2.2.2.2.2⟩

#print axioms all_marked_certified_final
#print axioms detector_bound
#print axioms block_generator_final
#print axioms diagonal_family_closed
#print axioms detected_block_sound
#print axioms block_generate_correct
#print axioms family3_block_one_leaf
#print axioms block_circuit_contract
end BinaryProjection
end AXIOM.Hpoly
