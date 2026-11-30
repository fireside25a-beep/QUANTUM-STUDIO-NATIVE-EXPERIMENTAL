import ProtocolResource
namespace AXIOM.Hpoly

theorem same_literal_set {n : Nat} (a : Assignment n) (c d : Clause n)
    (h : ∀ l, l ∈ c.val ↔ l ∈ d.val) : evalClause a c = evalClause a d := by
  apply Bool.eq_iff_iff.mpr
  rw [clause_semantics,clause_semantics]
  constructor
  · intro ⟨l,hl,ha⟩
    exact ⟨l,(h l).1 hl,ha⟩
  · intro ⟨l,hl,ha⟩
    exact ⟨l,(h l).2 hl,ha⟩

theorem tautological_clause {n : Nat} (a : Assignment n) (c : Clause n)
    (i : Fin n)
    (hp : (⟨i,true⟩ : Literal n) ∈ c.val)
    (hn : (⟨i,false⟩ : Literal n) ∈ c.val) :
    evalClause a c = true := by
  apply (clause_semantics a c).2
  cases ha : a i
  · exact ⟨⟨i,false⟩,hn,ha⟩
  · exact ⟨⟨i,true⟩,hp,ha⟩

theorem same_clause_set {n : Nat} (a : Assignment n) (cs ds : List (Clause n))
    (h : ∀ c, c ∈ cs ↔ c ∈ ds) :
    cs.all (evalClause a) = ds.all (evalClause a) := by
  apply Bool.eq_iff_iff.mpr
  simp only [List.all_eq_true]
  constructor
  · intro hp c hc
    exact hp c ((h c).2 hc)
  · intro hp c hc
    exact hp c ((h c).1 hc)

theorem delete_tautologies {n : Nat} (a : Assignment n) (cs : List (Clause n))
    (drop : Clause n → Bool)
    (h : ∀ c ∈ cs, drop c=true → evalClause a c=true) :
    (cs.filter (fun c => !drop c)).all (evalClause a) =
      cs.all (evalClause a) := by
  apply Bool.eq_iff_iff.mpr
  simp only [List.all_eq_true,List.mem_filter]
  constructor
  · intro hp c hc
    cases hd : drop c
    · exact hp c ⟨hc,by simp [hd]⟩
    · exact h c hc hd
  · intro hp c hc
    exact hp c hc.1
#print axioms same_literal_set
#print axioms tautological_clause
#print axioms same_clause_set
#print axioms delete_tautologies
end AXIOM.Hpoly
