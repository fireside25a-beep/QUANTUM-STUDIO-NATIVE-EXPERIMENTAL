import ResolutionFinal
import UnitSubsumption
import ConditionalClosure

namespace AXIOM.Hpoly
namespace BinaryProjection
open RecursiveGenerator (writeBit forcedUnit)

-- The recursive search cannot change already fixed marked bits.
theorem searchT_agrees_outside (f : Formula) (xs : List (Fin f.width))
    (b a : Assignment f.width) (h : (searchT f xs b).witness=some a) :
    compatibleT f a b xs := by
  induction xs generalizing b with
  | nil =>
    have hs : solveLeaf f b=some a := h
    have hl := solveLeaf_correct f b
    rw [hs] at hl
    exact fun i hi _ => hl.1 i hi
  | cons j xs ih =>
    intro i hi hn
    have hne : i≠j := by
      intro he
      subst i
      exact hn (by simp)
    have hnot : i∉xs := fun hm => hn (by simp [hm])
    cases hl : (searchT f xs (writeBit b j false)).witness
    · have hr : (searchT f xs (writeBit b j true)).witness=some a := by simpa [searchT,hl] using h
      have hh := ih (writeBit b j true) hr i hi hnot
      simpa [writeBit,hne] using hh
    · have hr : (searchT f xs (writeBit b j false)).witness=some a := by simpa [searchT,hl] using h
      have hh := ih (writeBit b j false) hr i hi hnot
      simpa [writeBit,hne] using hh

theorem rejected_ternary_subtree (f : Formula) (xs : List (Fin f.width))
    (b : Assignment f.width) (h : (searchT f xs b).witness=none) :
    (searchT f xs b).leaves=2^xs.length := by
  induction xs generalizing b with
  | nil => rfl
  | cons i xs ih =>
    have hl : (searchT f xs (writeBit b i false)).witness=none := by
      cases he : (searchT f xs (writeBit b i false)).witness
      · rfl
      · simp [searchT,he] at h
    have hr : (searchT f xs (writeBit b i true)).witness=none := by
      simpa [searchT,hl] using h
    simp [searchT,hl,ih _ hl,ih _ hr,Nat.pow_succ,Nat.mul_two]

theorem forced_ternary_visits_all (f : Formula) (xs : List (Fin f.width))
    (b : Assignment f.width) (hn : xs.Nodup)
    (hm : ∀ i∈xs,i∈ternaryBackdoor f)
    (hf : ∀ a, evalFormula f a=true → ∀ i∈xs,a i=true) :
    (searchT f xs b).leaves=2^xs.length := by
  induction xs generalizing b with
  | nil => rfl
  | cons i xs ih =>
    have hnd := List.nodup_cons.mp hn
    have hmark : i∈ternaryBackdoor f := hm i (by simp)
    have hl : (searchT f xs (writeBit b i false)).witness=none := by
      cases he : (searchT f xs (writeBit b i false)).witness
      · rfl
      · rename_i a
        have ha := searchT_sound f xs _ a he
        have hc := searchT_agrees_outside f xs _ a he i hmark hnd.1
        have ht := hf a ha i (by simp)
        simp [writeBit,ht] at hc
    have hlcount := rejected_ternary_subtree f xs _ hl
    have hr := ih (writeBit b i true) hnd.2
      (fun j hj => hm j (by simp [hj]))
      (fun a ha j hj => hf a ha j (by simp [hj]))
    simp [searchT,hl,hlcount,hr,Nat.pow_succ,Nat.mul_two]

/-- Four clauses for each marked variable, with two distinct anchors.
Every clause has three distinct variable indices; no padding, duplicate
literal, tautology or explicit unit is used. -/
def markId {k : Nat} (i : Fin k) : Fin (k+2) := i.succ.succ
def anchor1 (k : Nat) : Fin (k+2) := ⟨1,by omega⟩
def blockClause (k : Nat) (s t : Bool) (i : Fin k) : Clause (k+2) :=
  ⟨[⟨markId i,true⟩,⟨0,s⟩,⟨anchor1 k,t⟩],by simp⟩
def family3 (k : Nat) : Formula :=
  ⟨k+2, (List.finRange k).map (blockClause k false false) ++
    (List.finRange k).map (blockClause k false true) ++
    (List.finRange k).map (blockClause k true false) ++
    (List.finRange k).map (blockClause k true true)⟩

theorem block_three_distinct (k : Nat) (s t : Bool) (i : Fin k) :
    (blockClause k s t i).val.length=3 ∧
      ((blockClause k s t i).val.map Literal.idx).Nodup := by
  have h0 : markId i ≠ (0 : Fin (k+2)) := by
    intro h
    have hval := congrArg Fin.val h
    simp [markId] at hval
  have h1 : markId i ≠ anchor1 k := by
    intro h
    have hval := congrArg Fin.val h
    simp [markId,anchor1] at hval
  have h2 : (0 : Fin (k+2)) ≠ anchor1 k := by
    intro h
    have hval := congrArg Fin.val h
    simp [anchor1] at hval
  simp [blockClause,h0,h1,h2]

theorem family3_clause_mem (k : Nat) (s t : Bool) (i : Fin k) :
    blockClause k s t i ∈ (family3 k).clauses := by
  cases s <;> cases t <;> simp [family3, Horn.mem_finRange]

theorem family3_candidates_iff (k : Nat) (i : Fin (k+2)) :
    i∈ternaryCandidates (family3 k) ↔ i∈(List.finRange k).map markId := by
  unfold ternaryCandidates
  constructor
  · intro h
    obtain ⟨c,hc,he⟩ := List.mem_filterMap.mp h
    simp only [family3,List.mem_append,List.mem_map] at hc
    rcases hc with ((⟨j,hj,rfl⟩ | ⟨j,hj,rfl⟩) | ⟨j,hj,rfl⟩) | ⟨j,hj,rfl⟩ <;>
      (simp [blockClause] at he; exact List.mem_map.mpr ⟨j,hj,he⟩)
  · intro h
    obtain ⟨j,_,rfl⟩ := List.mem_map.mp h
    apply List.mem_filterMap.mpr
    exact ⟨blockClause k false false j,family3_clause_mem k false false j,by simp [blockClause]⟩

theorem family3_backdoor (k : Nat) :
    ternaryBackdoor (family3 k)=(List.finRange k).map markId := by
  unfold ternaryBackdoor
  change (List.finRange (k+2)).filter _ = _
  have hf : List.finRange (k+2) = (0 : Fin (k+2))::(anchor1 k)::(List.finRange k).map markId := by
    rw [List.finRange_succ,List.finRange_succ,List.map_cons,List.map_map]
    rfl
  rw [hf,List.filter_cons,List.filter_cons]
  have h0 : (0 : Fin (k+2)) ∉ (List.finRange k).map markId := by
    intro h
    obtain ⟨j,_,he⟩ := List.mem_map.mp h
    have hv := congrArg Fin.val he
    simp [markId] at hv
  have h1 : anchor1 k ∉ (List.finRange k).map markId := by
    intro h
    obtain ⟨j,_,he⟩ := List.mem_map.mp h
    have hv := congrArg Fin.val he
    simp [markId,anchor1] at hv
  have h0b : (ternaryCandidates (family3 k)).contains (0 : Fin (k+2))=false := by
    simpa using fun h => h0 ((family3_candidates_iff k (0 : Fin (k+2))).mp h)
  have h1b : (ternaryCandidates (family3 k)).contains (anchor1 k)=false := by
    simpa using fun h => h1 ((family3_candidates_iff k (anchor1 k)).mp h)
  rw [h0b,h1b]
  apply List.filter_eq_self.mpr
  intro i hi
  simpa using (family3_candidates_iff k i).mpr hi

theorem family3_no_units (k : Nat) (i : Fin (k+2)) :
    forcedUnit (family3 k) i=false := by
  apply List.any_eq_false.mpr
  intro c hc
  simp only [family3,List.mem_append,List.mem_map] at hc
  rcases hc with ((⟨j,hj,rfl⟩ | ⟨j,hj,rfl⟩) | ⟨j,hj,rfl⟩) | ⟨j,hj,rfl⟩ <;> simp [blockClause]

theorem family3_free (k : Nat) :
    freeTernary (family3 k)=ternaryBackdoor (family3 k) := by
  apply List.filter_eq_self.mpr
  intro i hi
  simp [family3_no_units]

theorem family3_sat (k : Nat) : Satisfiable (family3 k) := by
  refine ⟨fun _ => true,?_⟩
  unfold evalFormula family3
  simp [List.all_append,List.all_map,Function.comp_def,evalClause,evalLiteral,blockClause]

theorem family3_forces (k : Nat) : ∀ a, evalFormula (family3 k) a=true →
    ∀ i∈ternaryBackdoor (family3 k), a i=true := by
  intro a ha i hi
  rw [family3_backdoor] at hi
  obtain ⟨j,hj,rfl⟩ := List.mem_map.mp hi
  let s := !(a (0 : Fin (k+2)))
  let t := !(a (anchor1 k))
  have h := List.all_eq_true.mp ha (blockClause k s t j) (family3_clause_mem k s t j)
  cases h0 : a (0 : Fin (k+2)) <;> cases h1 : a (anchor1 k) <;>
    simpa [blockClause,evalClause,evalLiteral,s,t,h0,h1] using h

theorem family3_exact_leaves (k : Nat) : (generateT (family3 k)).leaves=2^k := by
  unfold generateT
  rw [family3_free]
  have hn : (ternaryBackdoor (family3 k)).Nodup := by
    unfold ternaryBackdoor
    exact filter_nodup _ _ (RecursiveGenerator.finRange_nodup _)
  rw [forced_ternary_visits_all _ _ _ hn (fun _ hi=>hi) (family3_forces k)]
  rw [family3_backdoor,List.length_map,List.length_finRange]

theorem family3_encoding (k : Nat) :
    (encodeFormula (family3 k)).length ≤ 32*(k+3)^2 := by
  have h := Tseitin.formula_encoding_length (family3 k)
  have hm : (family3 k).clauses.length=4*k := by simp [family3,Nat.mul_comm 4 k]; omega
  have hn : (family3 k).width+1=k+3 := rfl
  rw [hm,hn] at h
  have ha : 4*k≤4*(k+3) := by omega
  have hb : 4+3*(k+3)≤5*(k+3) := by omega
  have hp := Nat.mul_le_mul ha hb
  have he : 4*(k+3)*(5*(k+3))=20*(k+3)^2 := by
    rw [Nat.pow_two]
    calc
      _ = (4*5)*((k+3)*(k+3)) := by ac_rfl
      _ = _ := rfl
  rw [he] at hp
  have hl : k+3≤(k+3)^2 := RecursiveGenerator.linear_le_L2 (k+2)
  omega

/-- The diagonal index is explicit and depends only on the proposed
polynomial's degree and positive coefficient, not on a hidden oracle. -/
def diagonalIndex (p : Polynomial) : Nat := 2^(4*(p.exponent+p.coefficient)+10)

theorem family3_power_gap (d : Nat) :
    let k := 2^(4*d+10)
    ((encodeFormula (family3 k)).length+1)^d < 2^k := by
  dsimp
  let r := 4*d+10
  let k := 2^r
  change ((encodeFormula (family3 k)).length+1)^d < 2^k
  have hk : 3≤k := by
    have h := Nat.pow_le_pow_right (show 0<2 by decide) (show 2≤r by dsimp [r]; omega)
    change 4≤k at h
    omega
  have hle := family3_encoding k
  have hsize : 32*(k+3)^2+1≤256*k^2 := by
    have h1 : k+3≤2*k := by omega
    have hp := Nat.pow_le_pow_left h1 2
    have he : (2*k)^2 = 4*k^2 := by rw [Nat.mul_pow]
    rw [he] at hp
    have hz : 0<k^2 := Nat.pow_pos (by omega)
    omega
  have hL : (encodeFormula (family3 k)).length+1≤256*k^2 := by omega
  have hpow := Nat.pow_le_pow_left hL d
  have hp : 256*k^2=2^(8+2*r) := by
    dsimp [k]
    rw [←Nat.pow_mul,Nat.mul_comm r 2,Nat.pow_add]
  rw [hp,←Nat.pow_mul] at hpow
  have hgap : (8+2*r)*d<k := RecursiveGenerator.exponent_gap d
  exact Nat.lt_of_le_of_lt hpow (Nat.pow_lt_pow_of_lt (by decide : 1<2) hgap)

theorem diagonal_leaf_gap (p : Polynomial) :
    let f := family3 (diagonalIndex p)
    p.at (encodeFormula f).length < (generateT f).leaves := by
  dsimp
  let d := p.exponent+p.coefficient
  let k := diagonalIndex p
  let L := (encodeFormula (family3 k)).length
  have hk : (L+1)^d<2^k := family3_power_gap d
  have hL : 1≤L := by
    have h := encoding_width_bound (family3 k)
    change k+2≤L at h
    omega
  have hcoef : p.coefficient≤(L+1)^p.coefficient := by
    have hnat : ∀ a : Nat,a≤2^a := by
      intro a
      induction a with
      | zero => decide
      | succ a ih =>
        rw [Nat.pow_succ]
        have hpos : 0<2^a := Nat.pow_pos (by decide)
        omega
    exact Nat.le_trans (hnat _) (Nat.pow_le_pow_left (by omega : 2≤L+1) _)
  have hmajor := Nat.mul_le_mul_right ((L+1)^p.exponent) hcoef
  rw [←Nat.pow_add,Nat.add_comm p.coefficient p.exponent] at hmajor
  rw [family3_exact_leaves]
  change p.coefficient*(L+1)^p.exponent<2^k
  exact Nat.lt_of_le_of_lt hmajor hk

theorem visits_le_total_work (f : Formula) :
    (generateT f).leaves≤ternaryCompleteWork f := by
  simp only [ternaryCompleteWork]
  have h : 1≤packedMatrixCharge f.width (f.clauses.length+f.width) +
      32*((encodeFormula f).length+1)^2 := by
    unfold packedMatrixCharge
    omega
  have hh := Nat.mul_le_mul_left (generateT f).leaves h
  rw [Nat.mul_one] at hh
  omega

theorem diagonal_work_gap (p : Polynomial) :
    let f := family3 (diagonalIndex p)
    Satisfiable f ∧ p.at (encodeFormula f).length < ternaryCompleteWork f := by
  dsimp
  exact ⟨family3_sat _,Nat.lt_of_lt_of_le (diagonal_leaf_gap p) (visits_le_total_work _)⟩

theorem no_ternary_work_polynomial :
    ¬∃ p : Polynomial, ∀ f : Formula, Satisfiable f →
      ternaryCompleteWork f≤p.at (encodeFormula f).length := by
  rintro ⟨p,hp⟩
  have h := diagonal_work_gap p
  dsimp at h
  exact (Nat.not_lt_of_ge (hp _ h.1)) h.2

/-- The generation-time field of a uniform generator is itself a fixed
polynomial. It cannot certify the full cost of this concrete recursion
on every SAT input. Other generators are not excluded. -/
theorem no_resolution_uniform_certificate :
    ¬∃ g : UniformGenerator, ∀ f : Formula, Satisfiable f →
      ternaryCompleteWork f≤g.generationTime.at (encodeFormula f).length := by
  rintro ⟨g,h⟩
  exact no_ternary_work_polynomial ⟨g.generationTime,h⟩

/-- Even these diagonal instances admit direct small, normalized
witness circuits. The lower bound concerns the recursive generator,
not the existence of small circuits. -/
def family3Direct (k : Nat) : Circuit := basisCircuit (family3 k) (fun _ => true)

theorem diagonal_direct_witness (k : Nat) :
    let c := family3Direct k
    c.valid=true ∧ c.normalized ∧ c.gates.length≤k+2 ∧
    c.readout.length=k+2 ∧ c.tickets.length=1 ∧
    count (verifyBits (family3 k)) c.tickets=1 := by
  have h : evalFormula (family3 k) (fun _ => true)=true := by
    unfold evalFormula family3
    simp [List.all_append,List.all_map,Function.comp_def,evalClause,evalLiteral,blockClause]
  dsimp
  exact ⟨basis_circuit_valid _ _,RecursiveGenerator.basis_normalized_any _ _,
    basis_gate_bound _ _,basis_readout_width _ _,
    RecursiveGenerator.basis_single_ticket_any _ _,(basis_prepare_witness _ _ h).2⟩

end BinaryProjection

/-- Single terminal theorem over the inherited formalization. All
claims are independent of search benchmarking. The final implication
retains the original bridge hypotheses; no assumption of Hpoly is
introduced into the global environment. -/
theorem central_diagonal_final :
    (∀ f : Formula,
      let c := BinaryProjection.ternaryCircuit f
      c.valid=true ∧ c.normalized ∧ c.gates.length≤f.width ∧
      c.readout.length=f.width ∧ c.tickets.length=1 ∧
      (Satisfiable f → count (verifyBits f) c.tickets=1) ∧
      (¬Satisfiable f → count (verifyBits f) c.tickets=0)) ∧
    (∀ f : Formula, BinaryProjection.isBinary f →
      BinaryProjection.ternaryCompleteWork f≤512*((encodeFormula f).length+1)^3) ∧
    (∀ p : Polynomial, ∃ f : Formula,
      Satisfiable f ∧ p.at (encodeFormula f).length<BinaryProjection.ternaryCompleteWork f ∧
      let c := BinaryProjection.ternaryCircuit f
      c.valid=true ∧ c.normalized ∧ c.gates.length≤f.width ∧
      c.readout.length=f.width ∧ count (verifyBits f) c.tickets=1) ∧
    (Hpoly → ∀ L : Language, NPvia3CNF L ∨ coNPvia3CNF L → BQPviaMeasuredProtocol L) ∧
    (UniformCookLevin → UniformMeasuredCompilation → Hpoly →
      ∀ L : Language, NP L ∨ coNP L → BQP L) := by
  refine ⟨BinaryProjection.ternary_total_contract,
    BinaryProjection.binary_resolved_polynomial,?_,
    Hpoly_implies_NPvia3CNF_union_coNPvia3CNF_subset_BQPviaMeasuredProtocol,
    Hpoly_implies_NP_union_coNP_subset_BQP⟩
  intro p
  let f := BinaryProjection.family3 (BinaryProjection.diagonalIndex p)
  have h : Satisfiable f ∧ p.at (encodeFormula f).length<BinaryProjection.ternaryCompleteWork f :=
    BinaryProjection.diagonal_work_gap p
  have hc := BinaryProjection.ternary_total_contract f
  dsimp at hc
  rcases hc with ⟨hv,hn,hg,hr,_,hs,_⟩
  exact ⟨f,h.1,h.2,hv,hn,hg,hr,hs h.1⟩

#print axioms BinaryProjection.family3_exact_leaves
#print axioms BinaryProjection.diagonal_work_gap
#print axioms BinaryProjection.no_ternary_work_polynomial
#print axioms BinaryProjection.no_resolution_uniform_certificate
#print axioms BinaryProjection.diagonal_direct_witness
#print axioms central_diagonal_final
end AXIOM.Hpoly
