# OQ-2 gate-level emission specification
The circuit family uses the fixed alphabet H, X, CNOT, Toffoli and P_r=diag(1,exp(i rπ/8)), r mod 16. This contains H, T=P_2 and CNOT. The classical generator is an open obligation; the following only emits actual gates for a supplied schedule.

Canonicalize clauses by normalizing literal order, dropping tautologies and duplicates, and collapsing repeated literals. Retain a mapping from the n dense variables to the original input. Each layer consists of k clause indices g and n mixer indices b, each encoded with four bits.

Initialize the data register by H on each bit, with two clean reusable ancillas f,t.
For each clause in each layer:
- Apply X temporarily to data wires corresponding to positive literals. Violation is now AND of the distinct literal wires.
- With one control use CNOT to f. With two use Toffoli to f. With three controls q1,q2,q3 use Toffoli(q1,q2,t); Toffoli(t,q3,f); Toffoli(q1,q2,t).
- Apply P_{-g mod 16} to f. Reverse the flag computation. Restore the temporary literal inversions. The work register is zero.
- After all clauses, on variable i emit H, P_{2b_i mod 16}, H.

Measure the data register and evaluate the ORIGINAL formula exactly. The total elementary gate bound is O(n+p(n+k)); work register uses two bits. The last operation is verification of the sampled candidate, not a SAT oracle.

The reference evaluator in reference_circuit/source implements this sequence exactly in the cyclotomic ring on finite small cases. It also implements the old uncanonicalized global-phase family for regression of the counterexample. No general solver or native implementation of the new family is claimed.
