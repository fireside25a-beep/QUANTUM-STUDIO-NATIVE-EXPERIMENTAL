import BlockClosure
namespace AXIOM.Hpoly

/- Exact distribution produced by a deterministic circuit constructor,
without calling the SAT search. The amplitude proof is over the
inherited gate semantics, not a probability field inserted by hand. -/
def uniformCircuit (n : Nat) : Circuit :=
  ⟨n,(List.range n).map Gate.h,List.range n⟩

theorem low_bit_iff (z n : Nat) (h : z < 2^(n+1)) :
    z<2^n ↔ z.testBit n=false := by
  constructor
  · exact Nat.testBit_lt_two_pow
  · intro hb
    apply Nat.lt_pow_two_of_testBit
    intro i hi
    by_cases he : i=n
    · simpa [he] using hb
    · apply Nat.testBit_lt_two_pow
      exact Nat.lt_of_lt_of_le h (Nat.pow_le_pow_right (by decide : 0<2) (by omega))

theorem toggle_upper_iff (z n : Nat) :
    toggle z n<2^(n+1) ↔ z<2^(n+1) := by
  have he : 2^n<2^(n+1) := Nat.pow_lt_pow_of_lt (by decide : 1<2) (by omega)
  have forward (x : Nat) (hx : x<2^(n+1)) : toggle x n<2^(n+1) := by
    unfold toggle
    rw [Nat.shiftLeft_eq,Nat.one_mul]
    exact Nat.xor_lt_two_pow hx he
  constructor
  · intro h
    have h2 := forward (toggle z n) h
    simpa [toggle_twice] using h2
  · exact forward z

theorem h_uniform_step (n : Nat) :
    (Gate.h n).apply (fun z=>if z<2^n then 1 else 0) =
      fun z=>if z<2^(n+1) then 1 else 0 := by
  funext z
  by_cases h : z<2^(n+1)
  · have ht := (toggle_upper_iff z n).2 h
    have hb := low_bit_iff z n h
    have htb := low_bit_iff (toggle z n) n ht
    rw [toggle_bit] at htb
    cases he : z.testBit n
    · have hl : z<2^n := hb.2 he
      have hnl : ¬toggle z n<2^n := by simp [he] at htb; omega
      simp [Gate.apply,he,hl,hnl,h]
    · have hnl : ¬z<2^n := by simp [he] at hb; omega
      have hl : toggle z n<2^n := by simp [he] at htb; omega
      simp [Gate.apply,he,hl,hnl,h]
  · have ht : ¬toggle z n<2^(n+1) := fun x=>h ((toggle_upper_iff z n).1 x)
    have hle : 2^n≤2^(n+1) := Nat.pow_le_pow_right (by decide : 0<2) (by omega)
    have h0 : ¬z<2^n := fun x=>h (Nat.lt_of_lt_of_le x hle)
    have h1 : ¬toggle z n<2^n := fun x=>ht (Nat.lt_of_lt_of_le x hle)
    simp [Gate.apply,h0,h1,h]

theorem uniform_amplitude (n : Nat) :
    (uniformCircuit n).amplitude = fun z=>if z<2^n then 1 else 0 := by
  induction n with
  | zero =>
    funext z
    simp only [uniformCircuit,Circuit.amplitude,List.range_zero,List.map_nil,List.foldl_nil,initialAmplitude,Nat.pow_zero]
    have he : z<1 ↔ z=0 := by omega
    simp [he]
  | succ n ih =>
    change ((List.range (n+1)).map Gate.h).foldl (fun a g=>g.apply a) initialAmplitude = _
    rw [List.range_succ,List.map_append,List.foldl_append]
    change (Gate.h n).apply (uniformCircuit n).amplitude = _
    rw [ih,h_uniform_step]

theorem uniform_tickets (n : Nat) :
    (uniformCircuit n).tickets=(List.range (2^n)).map (uniformCircuit n).outcome := by
  unfold Circuit.tickets
  change (List.range (2^n)).flatMap _ = _
  have h : ∀ z∈List.range (2^n), List.replicate ((uniformCircuit n).weight z) ((uniformCircuit n).outcome z) =
      [(uniformCircuit n).outcome z] := by
    intro z hz
    have hl := List.mem_range.mp hz
    simp [Circuit.weight,uniform_amplitude,hl]
  generalize hx : List.range (2^n) = xs at h ⊢
  clear hx
  induction xs with
  | nil => rfl
  | cons z zs ih =>
    simp only [List.flatMap_cons,List.map_cons]
    rw [h z (by simp)]
    rw [ih (fun w hw=>h w (by simp [hw]))]
    rfl

theorem uniform_hcount (n : Nat) : (uniformCircuit n).hCount=n := by
  unfold Circuit.hCount uniformCircuit
  rw [count_map]
  simpa using count_true (List.range n)

theorem uniform_circuit_contract (n : Nat) :
    (uniformCircuit n).valid=true ∧ (uniformCircuit n).normalized ∧
      (uniformCircuit n).size=3*n ∧ (uniformCircuit n).readout.length=n := by
  refine ⟨?_,?_,?_,?_⟩
  · simp [uniformCircuit,Circuit.valid,Gate.valid,List.all_eq_true,List.mem_range]
  · rw [Circuit.normalized,uniform_tickets,List.length_map,List.length_range,uniform_hcount]
  · simp [uniformCircuit,Circuit.size]; omega
  · simp [uniformCircuit]

theorem uniform_verify (f : Formula) (z : Nat) :
    verifyBits f ((uniformCircuit f.width).outcome z)=evalMask f z := by
  have hw : ((uniformCircuit f.width).outcome z).length=f.width := by simp [uniformCircuit,Circuit.outcome]
  have he : bitsAssignment f.width ((uniformCircuit f.width).outcome z)=maskAssignment f.width z := by
    funext i
    have hi : i.val<((uniformCircuit f.width).outcome z).length := by simpa [hw] using i.isLt
    unfold bitsAssignment
    rw [List.getElem?_eq_getElem hi]
    simp [uniformCircuit,Circuit.outcome,maskAssignment]
  simp [verifyBits,hw,he,evalMask]

theorem exact_uniform_probability (f : Formula) :
    (uniformCircuit f.width).tickets.length=2^f.width ∧
    count (verifyBits f) (uniformCircuit f.width).tickets=count (evalMask f) (List.range (2^f.width)) := by
  rw [uniform_tickets,List.length_map,List.length_range,count_map]
  simp only [uniform_verify,and_true]

#print axioms uniform_amplitude
#print axioms uniform_circuit_contract
#print axioms exact_uniform_probability

theorem uniform_encoding_bound (n : Nat) :
    (uniformCircuit n).encode.length≤8*(n+1)^2 := by
  have hg := Tseitin.encoding_flatmap_bound ((List.range n).map Gate.h) Gate.encode (n+3) (by
    intro g hg
    obtain ⟨i,hi,rfl⟩ := List.mem_map.mp hg
    have h := List.mem_range.mp hi
    simp [Gate.encode,unary_length]
    omega)
  have hr := Tseitin.encoding_flatmap_bound (List.range n) unary (n+1) (by
    intro i hi
    have h := List.mem_range.mp hi
    simp [unary_length]
    omega)
  simp only [List.length_map,List.length_range] at hg hr
  simp only [uniformCircuit,Circuit.encode,List.length_append,List.length_range,List.length_map,unary_length]
  have h1 : n*(n+3)≤3*(n+1)^2 := by
    have hm := Nat.mul_le_mul (show n≤n+1 by omega) (show n+3≤3*(n+1) by omega)
    rw [show (n+1)*(3*(n+1))=3*(n+1)^2 by rw [Nat.pow_two];ac_rfl] at hm
    exact hm
  have h2 : n*(n+1)≤(n+1)^2 := by
    rw [Nat.pow_two]; exact Nat.mul_le_mul_right _ (by omega)
  have h3 := RecursiveGenerator.linear_le_L2 n
  omega

def zeroClause (n : Nat) (i : Fin n) : Clause n := ⟨[⟨i,false⟩],by simp⟩
def zeroFormula (n : Nat) : Formula :=
  ⟨n,(List.finRange n).map (zeroClause n)⟩

theorem zero_formula_sat (n : Nat) : Satisfiable (zeroFormula n) := by
  refine ⟨fun _=>false,?_⟩
  simp [evalFormula,zeroFormula,evalClause,evalLiteral,zeroClause,List.all_map,Function.comp_def]

theorem zero_formula_mask (n z : Nat) (hz : z<2^n) :
    evalMask (zeroFormula n) z=true ↔ z=0 := by
  constructor
  · intro h
    apply Nat.eq_of_testBit_eq
    intro j
    by_cases hj : j<n
    · have hi : (⟨j,hj⟩ : Fin n) ∈ List.finRange n := Horn.mem_finRange _
      have hc : zeroClause n ⟨j,hj⟩ ∈ (zeroFormula n).clauses :=
        List.mem_map.mpr ⟨⟨j,hj⟩,hi,rfl⟩
      have hv := List.all_eq_true.mp h _ hc
      simpa [zeroClause,evalClause,evalLiteral,maskAssignment] using hv
    · have hlt : z<2^j := Nat.lt_of_lt_of_le hz (Nat.pow_le_pow_right (by decide : 0<2) (by omega))
      simp [Nat.testBit_lt_two_pow hlt]
  · intro h
    subst z
    simp [evalMask,evalFormula,zeroFormula,evalClause,evalLiteral,zeroClause,maskAssignment,List.all_map,Function.comp_def]

theorem zero_formula_count (n : Nat) : count (evalMask (zeroFormula n)) (List.range (2^n))=1 := by
  have h : ∀ z∈List.range (2^n), evalMask (zeroFormula n) z=decide (z=0) := by
    intro z hz
    have he := zero_formula_mask n z (List.mem_range.mp hz)
    cases hb : evalMask (zeroFormula n) z <;> simp_all
  have hmem : 0∈List.range (2^n) := List.mem_range.mpr (Nat.pow_pos (by decide))
  have hnd : (List.range (2^n)).Nodup := List.nodup_range
  generalize hx : List.range (2^n)=xs at h hmem hnd ⊢
  clear hx
  induction xs with
  | nil => simp at hmem
  | cons z zs ih =>
    rw [List.nodup_cons] at hnd
    by_cases hz : z=0
    · subst z
      have hall : ∀ y, y∈zs → evalMask (zeroFormula n) y=false := by
        intro y hy
        rw [h y (by simp [hy])]
        simp only [decide_eq_false_iff_not]
        intro he; subst y; exact hnd.1 hy
      have hh : count (evalMask (zeroFormula n)) zs=0 := by
        clear hmem hnd ih h
        induction zs with
        | nil => rfl
        | cons y ys ih =>
          simp [count,hall y (by simp),ih (fun w hw=>hall w (by simp [hw]))]
      simp [count,h 0 (by simp),hh]
    · have hm : 0∈zs := by simpa [hz,Ne.symm hz] using hmem
      simp [count,h z (by simp),hz,ih (fun y hy=>h y (by simp [hy])) hm hnd.2]

theorem uniform_unique_success (n : Nat) :
    count (verifyBits (zeroFormula n)) (uniformCircuit n).tickets=1 ∧
    (uniformCircuit n).tickets.length=2^n := by
  have h := exact_uniform_probability (zeroFormula n)
  change (uniformCircuit n).tickets.length=2^n ∧ _ at h
  exact ⟨h.2.trans (zero_formula_count n),h.1⟩

theorem zero_formula_encoding (n : Nat) :
    (encodeFormula (zeroFormula n)).length≤32*(n+3)^2 := by
  have h := Tseitin.formula_encoding_length (zeroFormula n)
  have hm : (zeroFormula n).clauses.length=n := by simp [zeroFormula]
  have hn : (zeroFormula n).width+1=n+1 := rfl
  rw [hm,hn] at h
  change (encodeFormula (zeroFormula n)).length≤(n+1)+(n+1)+n*(4+3*(n+1)) at h
  have hp := Nat.mul_le_mul (show n≤4*(n+3) by omega) (show 4+3*(n+1)≤5*(n+3) by omega)
  have he : 4*(n+3)*(5*(n+3))=20*(n+3)^2 := by
    rw [Nat.pow_two]
    calc
      _ = (4*5)*((n+3)*(n+3)) := by ac_rfl
      _ = _ := rfl
  rw [he] at hp
  have hl : n+3≤(n+3)^2 := RecursiveGenerator.linear_le_L2 (n+2)
  omega

-- Reuse the same explicit diagonal index as the earlier resource proof,
-- rather than infer asymptotic failure from benchmarks.
theorem zero_formula_power_gap (d : Nat) :
    let n := 2^(4*d+10)
    ((encodeFormula (zeroFormula n)).length+1)^d<2^n := by
  dsimp
  let r := 4*d+10
  let n := 2^r
  change ((encodeFormula (zeroFormula n)).length+1)^d<2^n
  have hn : 3≤n := by
    have h := Nat.pow_le_pow_right (show 0<2 by decide) (show 2≤r by dsimp [r];omega)
    change 4≤n at h
    omega
  have hle := zero_formula_encoding n
  have hsize : 32*(n+3)^2+1≤256*n^2 := by
    have h1 : n+3≤2*n := by omega
    have hp := Nat.pow_le_pow_left h1 2
    have he : (2*n)^2=4*n^2 := by rw [Nat.mul_pow]
    rw [he] at hp
    have hz : 0<n^2 := Nat.pow_pos (by omega)
    omega
  have hL : (encodeFormula (zeroFormula n)).length+1≤256*n^2 := by omega
  have hpow := Nat.pow_le_pow_left hL d
  have hp : 256*n^2=2^(8+2*r) := by
    dsimp [n];rw [←Nat.pow_mul,Nat.mul_comm r 2,Nat.pow_add]
  rw [hp,←Nat.pow_mul] at hpow
  exact Nat.lt_of_le_of_lt hpow (Nat.pow_lt_pow_of_lt (by decide) (RecursiveGenerator.exponent_gap d))

theorem coherent_uniform_success_gap (q : Polynomial) :
    ∃ f : Formula, Satisfiable f ∧
    q.at (encodeFormula f).length * count (verifyBits f) (uniformCircuit f.width).tickets <
      (uniformCircuit f.width).tickets.length := by
  let d := q.exponent+q.coefficient
  let n := BinaryProjection.diagonalIndex q
  let L := (encodeFormula (zeroFormula n)).length
  have hk : (L+1)^d<2^n := zero_formula_power_gap d
  have hL : 1≤L := by
    have h := encoding_width_bound (zeroFormula n)
    change n≤L at h
    have hn : 0<n := Nat.pow_pos (by decide)
    omega
  have hcoef : q.coefficient≤(L+1)^q.coefficient := by
    have hnat : ∀ a : Nat,a≤2^a := by
      intro a
      induction a with
      | zero => decide
      | succ a ih =>
        rw [Nat.pow_succ]
        have hpos : 0<2^a := Nat.pow_pos (by decide)
        omega
    exact Nat.le_trans (hnat _) (Nat.pow_le_pow_left (by omega : 2≤L+1) _)
  have hmajor := Nat.mul_le_mul_right ((L+1)^q.exponent) hcoef
  rw [←Nat.pow_add,Nat.add_comm q.coefficient q.exponent] at hmajor
  refine ⟨zeroFormula n,zero_formula_sat n,?_⟩
  change q.at L * count (verifyBits (zeroFormula n)) (uniformCircuit n).tickets <
    (uniformCircuit n).tickets.length
  rw [(uniform_unique_success n).1,(uniform_unique_success n).2,Nat.mul_one]
  exact Nat.lt_of_le_of_lt hmajor hk

theorem no_uniform_state_Hpoly_success :
    ¬∃ q : Polynomial, ∀ f : Formula, Satisfiable f →
      q.at (encodeFormula f).length * count (verifyBits f) (uniformCircuit f.width).tickets ≥
        (uniformCircuit f.width).tickets.length := by
  rintro ⟨q,hq⟩
  obtain ⟨f,hs,hgap⟩ := coherent_uniform_success_gap q
  exact Nat.not_lt_of_ge (hq f hs) hgap

#print axioms uniform_encoding_bound
#print axioms uniform_unique_success
#print axioms coherent_uniform_success_gap
#print axioms no_uniform_state_Hpoly_success
/-- Bounded-record streaming charge: admission of all clauses plus
the explicitly emitted bit string. This is a logical I/O charge,
not an instruction-level or finite-tape refinement certificate. -/
def coherentEmitWork (f : Formula) : Nat :=
  32*(f.clauses.length+1)+4*(uniformCircuit f.width).encode.length

theorem coherent_emit_polynomial (f : Formula) :
    coherentEmitWork f≤64*((encodeFormula f).length+1)^2 := by
  let L := (encodeFormula f).length
  have hn : f.width≤L := encoding_width_bound f
  have hm : f.clauses.length≤L := encoding_clause_bound f
  have h := uniform_encoding_bound f.width
  have hp := Nat.pow_le_pow_left (show f.width+1≤L+1 by omega) 2
  have hl := RecursiveGenerator.linear_le_L2 L
  unfold coherentEmitWork
  change 32*(f.clauses.length+1)+4*(uniformCircuit f.width).encode.length≤64*(L+1)^2
  omega

/-- On any class for which the exact satisfying mass is inversely
polynomial, the direct coherent route has the required amplification
without solving SAT before preparation. -/
theorem coherent_dense_amplification (f : Formula) (q : Nat) (hq : 0<q)
    (hd : q*count (evalMask f) (List.range (2^f.width)) ≥ 2^f.width) :
    let c := uniformCircuit f.width
    let ys := trials c.tickets (2*q)
    3*ys.length≤4*count (acceptAny (verifyBits f)) ys := by
  dsimp
  have h := exact_uniform_probability f
  apply amplified_cnf f _ q hq
  rw [h.1,h.2]
  exact hd

/-- Distinguish the two real constructive routes without replacing
the original Hpoly proposition. The polynomial-emission route and
exact-witness route do not, separately, witness that proposition. -/
theorem coherent_generation_final :
    (∀ f : Formula,
      let c := uniformCircuit f.width
      c.valid=true ∧ c.normalized ∧ c.size=3*f.width ∧
      c.readout.length=f.width ∧ coherentEmitWork f≤64*((encodeFormula f).length+1)^2 ∧
      c.tickets.length=2^f.width ∧
      count (verifyBits f) c.tickets=count (evalMask f) (List.range (2^f.width))) ∧
    (∀ f : Formula, Satisfiable f →
      count (verifyBits f) (BinaryProjection.blockCircuit f).tickets=1) ∧
    (∀ q : Polynomial, ∃ f : Formula, Satisfiable f ∧
      q.at (encodeFormula f).length * count (verifyBits f) (uniformCircuit f.width).tickets<
        (uniformCircuit f.width).tickets.length) ∧
    (UniformCookLevin → UniformMeasuredCompilation → Hpoly →
      ∀ L : Language, NP L ∨ coNP L → BQP L) := by
  refine ⟨?_,?_,coherent_uniform_success_gap,Hpoly_implies_NP_union_coNP_subset_BQP⟩
  · intro f
    have h := uniform_circuit_contract f.width
    have h2 := exact_uniform_probability f
    exact ⟨h.1,h.2.1,h.2.2.1,h.2.2.2,coherent_emit_polynomial f,h2.1,h2.2⟩
  · intro f h
    exact (BinaryProjection.block_circuit_contract f).2.2.2.2.2.1 h

#print axioms coherent_emit_polynomial
#print axioms coherent_dense_amplification
#print axioms coherent_generation_final
end AXIOM.Hpoly
