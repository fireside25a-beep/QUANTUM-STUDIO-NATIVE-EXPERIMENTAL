import RecursiveSearch
namespace AXIOM.Hpoly
namespace RecursiveGenerator

theorem backdoor_width_bound (f : Formula) : (backdoor f).length ≤ f.width := by
  unfold backdoor
  calc
    _ ≤ (List.finRange f.width).length := List.length_filter_le _ _
    _ = f.width := by simp

theorem residual_length_bound (f : Formula) (b : Assignment f.width) :
    (residual f b).length ≤ (backdoor f).length + f.clauses.length := by
  unfold residual
  simp only [List.length_append,List.length_map]
  have h := List.length_filterMap_le (f:=residualClause f b) (l:=f.clauses)
  omega

/-- Logical work of one residual, including constructing the residual,
assignment+counter traversals, and measured Horn sweeps. The packed ABI
uses indexed arrays, so flag lookups are not repeated list searches. -/
def leafCharge (f : Formula) (b : Assignment f.width) : Nat :=
  (encodeFormula f).length + 16*(f.width+1) +
  16*(f.clauses.length+(backdoor f).length+1) +
  8*((Horn.costedSolve (residual f b)).2*(residual f b).length)

def L2 (f : Formula) : Nat := ((encodeFormula f).length+1)^2

theorem linear_le_L2 (l : Nat) : l+1 ≤ (l+1)^2 := by
  rw [Nat.pow_two]
  simpa using Nat.mul_le_mul_right (l+1) (show 1≤l+1 by omega)

theorem leaf_charge_bound (f : Formula) (b : Assignment f.width) :
    leafCharge f b ≤ 128*L2 f := by
  let L := (encodeFormula f).length
  have hn := encoding_width_bound f
  have hm := encoding_clause_bound f
  have hk := backdoor_width_bound f
  have hr := residual_length_bound f b
  have hs := (Horn.measured_sweep_budget (residual f b)).2.1
  have hsize : (residual f b).length ≤ 2*(L+1) := by
    change f.width ≤ L at hn
    change f.clauses.length ≤ L at hm
    omega
  have hstep : (Horn.costedSolve (residual f b)).2 ≤ L+1 := by
    change f.width ≤ L at hn
    omega
  have hprod := Nat.mul_le_mul hstep hsize
  have he : (L+1)*(2*(L+1)) = 2*L2 f := by
    unfold L2
    change (L+1)*(2*(L+1))=2*(L+1)^2
    rw [Nat.pow_two]
    ac_rfl
  rw [he] at hprod
  have hbase := linear_le_L2 L
  change L+1≤L2 f at hbase
  change f.width≤L at hn
  change f.clauses.length≤L at hm
  unfold leafCharge
  change L+16*(f.width+1)+16*(f.clauses.length+(backdoor f).length+1)+
    8*((Horn.costedSolve (residual f b)).2*(residual f b).length) ≤ 128*L2 f
  omega

/-- Per-leaf charge includes counter advance and residual construction.
The native implementation uses a binary counter equivalent to the
false-first recursion; it has no work outside this accounting other than
the initial scan/allocation and final output traversal. -/
def generationWork (f : Formula) : Nat :=
  16*L2 f + (generate f).leaves*(128*L2 f) + 8*(f.width+1)

def completeWork (f : Formula) : Nat :=
  generationWork f + 2*((generatedCircuit f).size+verifierWork f)

theorem arithmetic_generation_bound (l n v t : Nat)
    (hn : n≤l) (hv : v≤t) (ht : 0<t) :
    16*(l+1)^2+v*(128*(l+1)^2)+8*(n+1) ≤ 160*t*(l+1)^2 := by
  have hp := Nat.mul_le_mul_right (128*(l+1)^2) hv
  have hbase := linear_le_L2 l
  have hb := Nat.mul_le_mul_right ((l+1)^2) (show 1≤t by omega)
  rw [Nat.one_mul] at hb
  rw [show t*(128*(l+1)^2)=128*(t*(l+1)^2) by ac_rfl] at hp
  rw [show 160*t*(l+1)^2=160*(t*(l+1)^2) by ac_rfl]
  omega

theorem generation_work_bound (f : Formula) :
    generationWork f ≤ 160*2^(backdoor f).length*L2 f := by
  have hn := encoding_width_bound f
  have hl := (search_leaf_bound f (backdoor f) (fun _ => false)).2
  exact arithmetic_generation_bound _ _ _ _ hn hl (Nat.pow_pos (by decide))

theorem arithmetic_complete_bound (l g c v t : Nat)
    (hc : c≤3*l) (hv : v≤6*(l+1)^2)
    (hg : g≤160*t*(l+1)^2) (ht : 0<t) :
    g+2*(c+v) ≤ 192*t*(l+1)^2 := by
  have hl := linear_le_L2 l
  have hb := Nat.mul_le_mul_right ((l+1)^2) (show 1≤t by omega)
  rw [Nat.one_mul] at hb
  rw [show 160*t*(l+1)^2=160*(t*(l+1)^2) by ac_rfl] at hg
  rw [show 192*t*(l+1)^2=192*(t*(l+1)^2) by ac_rfl]
  omega

theorem complete_work_bound (f : Formula) :
    completeWork f ≤ 192*2^(backdoor f).length*L2 f := by
  have hsize := basis_circuit_size f ((generate f).witness.getD (fun _ => false))
  have hn := encoding_width_bound f
  have hc := Nat.le_trans hsize (Nat.mul_le_mul_left 3 hn)
  have hv := verifier_total_work f
  exact arithmetic_complete_bound _ _ _ _ _ hc hv (generation_work_bound f) (Nat.pow_pos (by decide))

/-- A genuine uniform polynomial bound on the class where the automatically
computed backdoor cardinality is logarithmic in the encoded input size.
No SAT oracle, postselection, or assumption about success probability. -/
theorem log_backdoor_polynomial (f : Formula) (d : Nat)
    (hb : 2^(backdoor f).length ≤ ((encodeFormula f).length+1)^d) :
    completeWork f ≤ 192*((encodeFormula f).length+1)^(d+2) := by
  have h := complete_work_bound f
  have hm := Nat.mul_le_mul_left 192 (Nat.mul_le_mul_right (L2 f) hb)
  unfold L2 at hm h
  rw [Nat.mul_assoc] at h
  rw [← Nat.pow_add] at hm
  exact Nat.le_trans h hm

/-- This is the actual remaining resource obligation in this construction.
A polynomial uniform generation bound needs a separate theorem; exact
SAT correctness and success one alone do not imply it. -/
def UniversalBackdoorBound : Prop :=
    ∃ d : Nat, ∀ f : Formula, 2^(backdoor f).length ≤ ((encodeFormula f).length+1)^d

#print axioms backdoor_width_bound
#print axioms residual_length_bound
#print axioms leaf_charge_bound
#print axioms generation_work_bound
#print axioms complete_work_bound
#print axioms log_backdoor_polynomial
end RecursiveGenerator
end AXIOM.Hpoly
