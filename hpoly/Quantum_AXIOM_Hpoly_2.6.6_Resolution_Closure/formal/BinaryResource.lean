import BinaryCanonical
namespace AXIOM.Hpoly
namespace BinaryProjection

def isBinary (f : Formula) : Prop := ∀ c∈f.clauses,c.val.length≤2
def ofClause {n : Nat} (c : Clause n) : BClause n := (c.val[0]?,c.val[1]?)
def ofFormula (f : Formula) : BinaryCNF f.width := f.clauses.map ofClause

theorem clause_binary_equiv {n : Nat} (a : Assignment n) (c : Clause n)
    (h : c.val.length≤2) : evalB a (ofClause c)=evalClause a c := by
  obtain ⟨ls,hl⟩ := c
  cases ls with
  | nil => rfl
  | cons x xs =>
    cases xs with
    | nil => cases evalLiteral a x <;> simp [ofClause,evalB,evalSlot,evalClause, *]
    | cons y ys =>
      cases ys with
      | nil => simp [ofClause,evalB,evalSlot,evalClause]
      | cons z zs => simp at h

theorem formula_binary_equiv (f : Formula) (h : isBinary f) (a : Assignment f.width) :
    models a (ofFormula f) ↔ evalFormula f a=true := by
  unfold models ofFormula
  constructor
  · intro hs
    apply List.all_eq_true.mpr
    intro c hc
    have he := hs (ofClause c) (List.mem_map.mpr ⟨c,hc,rfl⟩)
    rw [clause_binary_equiv a c (h c hc)] at he
    exact he
  · intro hs c hc
    obtain ⟨d,hd,rfl⟩ := List.mem_map.mp hc
    rw [clause_binary_equiv a d (h d hd)]
    exact List.all_eq_true.mp hs d hd

def binaryGenerate (f : Formula) : Option (Assignment f.width) :=
  solve (ofFormula f)

theorem binary_generate_correct (f : Formula) (h : isBinary f) :
    match binaryGenerate f with
    | some a => evalFormula f a=true
    | none => ¬Satisfiable f := by
  have hp := solve_correct (ofFormula f)
  cases he : binaryGenerate f with
  | some a =>
    change solve (ofFormula f)=some a at he
    rw [he] at hp
    exact (formula_binary_equiv f h a).1 hp
  | none =>
    change solve (ofFormula f)=none at he
    rw [he] at hp
    rintro ⟨a,ha⟩
    exact hp ⟨a,(formula_binary_equiv f h a).2 ha⟩

def binaryCircuit (f : Formula) : Circuit :=
  basisCircuit f ((binaryGenerate f).getD (fun _ => false))

/-- The projection never duplicates branches. At most n projections,
with a canonical clause space of (2n+1)^2. A deliberately conservative
list-model charge (more expensive than the packed native bit matrix)
includes raw resolution enumeration and all membership scans. -/
def projectedCharge (n : Nat) : Nat :=
  let u := (2*n+1)^2
  32*(u+1)^3

def projectBudget (n m : Nat) : Nat :=
  let u := (2*n+1)^2
  16*(m+1)*(u+1) + (n+1)*projectedCharge n + 16*(n+1)

theorem raw_project_length {n : Nat} (x : Fin n) (cs : BinaryCNF n) :
    (rawProject x cs).length ≤ cs.length + cs.length^2 := by
  have hp : (posRemainders x cs).length≤cs.length := by
    unfold posRemainders
    simpa using List.length_filter_le (positive x) cs
  have hn : (negRemainders x cs).length≤cs.length := by
    unfold negRemainders
    simpa using List.length_filter_le (negative x) cs
  unfold rawProject
  rw [List.length_append,length_flatMap_constant _ _ (negRemainders x cs).length (by intro; simp)]
  have h := Nat.add_le_add (List.length_filter_le (untouched x) cs) (Nat.mul_le_mul hp hn)
  simpa [Nat.pow_two] using h

theorem projection_canonical_bound {n : Nat} (x : Fin n) (cs : BinaryCNF n) :
    (project x cs).length≤(2*n+1)^2 := canonical_length _

theorem projection_raw_candidate_bound {n : Nat} (x : Fin n) (cs : BinaryCNF n)
    (h : cs.length≤(2*n+1)^2) :
    (rawProject x cs).length≤(2*n+1)^2+((2*n+1)^2)^2 := by
  have hp := Nat.add_le_add h (Nat.pow_le_pow_left h 2)
  exact Nat.le_trans (raw_project_length x cs) hp

/-- Abstract work counter for the explicit finite-set list implementation.
Each stage scans <= U+U^2 resolution candidates against U slots;
the declared charge dominates construction, duplicate checks and recovery.
One recursive call per variable, never 2^n subproblems. -/
def chargedSolve {n : Nat} : List (Fin n) → BinaryCNF n → Nat
  | [],cs => cs.length+1
  | x::xs,cs => projectedCharge n + chargedSolve xs (project x cs)

theorem chargedSolve_bound {n : Nat} (xs : List (Fin n)) (cs : BinaryCNF n)
    (hc : cs.length≤(2*n+1)^2) :
    chargedSolve xs cs ≤ (xs.length+1)*projectedCharge n := by
  induction xs generalizing cs with
  | nil =>
    simp only [chargedSolve,List.length_nil,Nat.zero_add,Nat.one_mul]
    unfold projectedCharge
    let u := (2*n+1)^2
    have h : u+1 ≤ (u+1)^3 := by
      have hp := Nat.pow_le_pow_right (by omega : 0<u+1) (by decide : 1≤3)
      simpa using hp
    change cs.length+1≤32*(u+1)^3
    change cs.length≤u at hc
    omega
  | cons x xs ih =>
    have h := ih (project x cs) (projection_canonical_bound x cs)
    simp only [chargedSolve,List.length_cons]
    rw [Nat.add_mul,Nat.one_mul]
    omega

theorem stage_budget_covers_candidates (n : Nat) :
    let u := (2*n+1)^2
    (u+1)*(u+u^2+1)+4*(u+1) ≤ projectedCharge n := by
  dsimp
  let u := (2*n+1)^2
  have hu : 0<u+1 := by omega
  have h1 : u+u^2+1≤(u+1)^2 := by
    simp only [Nat.pow_two,Nat.add_mul,Nat.mul_add,Nat.one_mul,Nat.mul_one]
    omega
  have h2 := Nat.mul_le_mul_left (u+1) h1
  have he : (u+1)*(u+1)^2=(u+1)^3 := by rw [Nat.pow_succ (u+1) 2]; ac_rfl
  rw [he] at h2
  have h3 : u+1≤(u+1)^3 := by
    simpa using Nat.pow_le_pow_right hu (by decide : 1≤3)
  change (u+1)*(u+u^2+1)+4*(u+1)≤32*(u+1)^3
  omega

def binaryCompleteWork (f : Formula) : Nat :=
  projectBudget f.width f.clauses.length + 2*((binaryCircuit f).size+verifierWork f)

theorem binary_polynomial_work (f : Formula) :
    binaryCompleteWork f ≤ 8192*((encodeFormula f).length+1)^7 := by
  let L := (encodeFormula f).length
  let N := L+1
  have hn : f.width≤L := encoding_width_bound f
  have hm : f.clauses.length≤L := encoding_clause_bound f
  have hs := basis_circuit_size f ((binaryGenerate f).getD (fun _ => false))
  have hv : verifierWork f≤6*N^2 := verifier_total_work f
  have hp : 2*f.width+1 ≤ 2*N := by dsimp [N];omega
  have hq := Nat.pow_le_pow_left hp 2
  have he : (2*N)^2=4*N^2 := by rw [Nat.mul_pow]
  rw [he] at hq
  have hN : 1≤N := by dsimp [N];omega
  have hN2 : 1≤N^2 := Nat.pow_pos (by omega)
  have hu : (2*f.width+1)^2+1 ≤ 5*N^2 := by omega
  have hcube := Nat.pow_le_pow_left hu 3
  have hpow : (5*N^2)^3=125*N^6 := by rw [Nat.mul_pow,← Nat.pow_mul]
  rw [hpow] at hcube
  have hmul := Nat.mul_le_mul (show f.width+1≤N by dsimp [N];omega) (Nat.mul_le_mul_left 32 hcube)
  have he1 : N*(32*(125*N^6))=4000*N^7 := by
    rw [Nat.pow_succ N 6]
    calc
      _ = (32*125)*(N^6*N) := by ac_rfl
      _ = _ := rfl
  rw [he1] at hmul
  have hinit := Nat.mul_le_mul (show f.clauses.length+1≤N by dsimp [N];omega) hu
  have he2 : N*(5*N^2)=5*N^3 := by rw [Nat.pow_succ N 2]; ac_rfl
  rw [he2] at hinit
  have hlow3 : N^3≤N^7 := Nat.pow_le_pow_right (by omega) (by decide)
  have hlow2 : N^2≤N^7 := Nat.pow_le_pow_right (by omega) (by decide)
  have hlow1 : N≤N^7 := by simpa using (Nat.pow_le_pow_right (by omega : 0<N) (by decide : 1≤7))
  unfold binaryCompleteWork projectBudget projectedCharge
  change 16*(f.clauses.length+1)*((2*f.width+1)^2+1)+
    (f.width+1)*(32*((2*f.width+1)^2+1)^3)+16*(f.width+1)+
    2*((binaryCircuit f).size+verifierWork f) ≤ 8192*N^7
  rw [Nat.mul_assoc 16]
  change (binaryCircuit f).size≤3*f.width at hs
  omega

theorem binary_final (f : Formula) (h : isBinary f) :
    let c := binaryCircuit f
    c.valid=true ∧ c.normalized ∧ c.gates.length≤f.width ∧ c.tickets.length=1 ∧
    (Satisfiable f → count (verifyBits f) c.tickets=1) ∧
    (¬Satisfiable f → count (verifyBits f) c.tickets=0) ∧
    binaryCompleteWork f ≤ 8192*((encodeFormula f).length+1)^7 := by
  dsimp
  let a := (binaryGenerate f).getD (fun _ => false)
  refine ⟨basis_circuit_valid f a,RecursiveGenerator.basis_normalized_any f a,
    basis_gate_bound f a,RecursiveGenerator.basis_single_ticket_any f a,?_,?_,
    binary_polynomial_work f⟩
  · intro hs
    have hc := binary_generate_correct f h
    cases he : binaryGenerate f with
    | none => rw [he] at hc; exact False.elim (hc hs)
    | some w =>
      rw [he] at hc
      simpa [binaryCircuit,he] using (basis_prepare_witness f w hc).2
  · intro hn
    exact validation_sound _ _ (reject_unsat f hn)

#print axioms binary_generate_correct
#print axioms raw_project_length
#print axioms chargedSolve_bound
#print axioms stage_budget_covers_candidates
#print axioms binary_polynomial_work
#print axioms binary_final
end BinaryProjection
end AXIOM.Hpoly
