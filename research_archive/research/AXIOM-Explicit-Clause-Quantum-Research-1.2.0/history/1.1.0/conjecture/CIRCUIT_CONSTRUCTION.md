# Exact gate-level construction for a supplied schedule

This is the constructive algorithm used in Theorem 8. It is a mathematical circuit-emission specification, not an implemented new ANF64 runtime or a solution of OQ-1. The schedule remains an external mathematical input.

Input: explicit clauses F, dense variable map, sequence [(g_j,b_j)] with each integer in {0,...,15}. Use angles γ_j=g_jπ/8 and β_j=b_jπ/8. Allocate n data qubits and two reusable clean workspace bits: f (violation flag) and t (temporary).

Gate alphabet: H, X, CNOT, Toffoli, and P_k=diag(1, exp(i k π/8)), k=0,...,15. It is a single finite universal set because it includes H, T=P_2, CNOT. Index P modulo 16.

1. Apply H to every data qubit.
2. For each schedule pair (g,b), in order:
   - For each clause C, discard tautological clauses and collapse repeated identical signed literals.
   - For each positive literal, apply X to its data wire temporarily. Now each corresponding data wire is 1 exactly when its literal is false. Negative literals need no negation. There are r∈{1,2,3} distinct controls q1,...,qr.
   - For r=1, emit CNOT(q1,f).
   - For r=2, emit Toffoli(q1,q2,f).
   - For r=3, emit Toffoli(q1,q2,t); Toffoli(t,q3,f); Toffoli(q1,q2,t). The scratch t is returned to zero.
   - Emit P_(-g mod 16) on f.
   - Reverse the preceding violation-compute sequence (before phase); f,t return to zero.
   - Restore every temporarily negated data wire.
   - For each data qubit, emit H; P_(2b mod 16); H. This implements exp(-iβX) up to global phase.
3. Measure all data qubits in the computational basis. Verify the candidate directly against the explicit formula; accept only if every clause holds.

Each phase gadget uses O(1) gates and zeroes work after the clause. The two ancillas are shared between all clauses. A mixer costs 3n gates. State preparation costs n gates. The schedule generator is not provided by this construction; the missing universal satisfying-mass bound is exactly OQ-1.

For implementation, a new candidate compiler must emit these gates or a proved equivalent decomposition and demonstrate its supported gate alphabet. Do not rename or claim any archived Q30 or tableau execution lane implements this new family without source and evidence.
