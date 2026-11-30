# Mathematical audit of the current native tests

## Native AXIOM R3 phase parity vs genuine Boolean OR
For a clause with three literals, an assignment violates it iff all three literals are false. Our generated native circuit maps that violation to CCZ on the three bits, synthesized from T, TDG, CX, and X using the exact bit identity:

    4abc = a+b+c-(a xor b)-(a xor c)-(b xor c)+(a xor b xor c).

The compiled per-clause phase is (-1) when the clause is violated. Repeating it across clauses gives (-1)^(number of violated clauses), i.e. parity, NOT Boolean OR. The intentional control with duplicated clauses and assignment 000 has two violations and positive parity phase (false negative if phase + is treated as SAT).

The second native test instead constructs a clean reversible Boolean predicate for two clauses: compute the two violation bits, store u OR v = u XOR v XOR (u AND v) in a result ancilla, and uncompute intermediate ancillae. A Toffoli CCX is synthesized as H(target) CCZ H(target). It was tested on all 8 three-input basis assignments for a disjoint and an overlapping pair of clauses, 16 distinct compiled native packets. The output bit is correct within the native Q30 arithmetic residuals. MAX numerical leakage probability is less than 1e-11 in these runs; inspect native_or_results.json for actual figures. This is a predicate, NOT a search or satisfiability algorithm.

## Real native width limits for available R3 executable
AXQIR R3 DENSE: 1..20 qubits, at most 4096 opcodes. R3 MACHINE: fixed 32 stabilizer sites. Acceptance probe: DENSE 20 accepted; DENSE 21, 2047, 2048 refused with exit 65. This is not a statement about unavailable newer QFabric PolyCell or HyperTP versions. Their history includes a documented 2048-site emitter and later self-hosting work, but we do not have those engine bytes in this package and did NOT test those widths.

## CAELUM native regression
CAELUM 0.4.1 ABI 1.3 successfully created a receipt, replayed, exported a model and produced 8 predictions for the 3-input frustrated-XOR quadratic energy from 125 five-level grid training rows. However, automatic forward BIC selected only one quadratic interaction (x1*x2), and the model did NOT reconstruct the exact known polynomial. It failed all eight exact-tolerance (1e-9) predictions, with max abs error 1.6231457613293514. Thus CLI success does not imply model accuracy. The prior CAELUM R4 receipt reported better results on a separate experiment; it has not been independently reproduced here with the same original evidence.

CAELUM 0.4.0 scientific-core header explicitly defines CP_LAW_INPUT_LIMIT 3, CP_LAW_TERM_LIMIT 16, and engine pool/action bounds 4096/256; this is a bounded polynomial discovery machine, not an implemented general 500-variable SAT engine.

## External comparison
The separate Z3 C-ABI baseline (no direct AXIOM/CAELUM SAT solver) generated 20 3-SAT instances at clause density approx. 4.26, with n = 20, 50, 100, 200, 500. All four at n=500 reached a 2500-ms solver timeout; all 16 below it were SAT or UNSAT. SAT witnesses were verified clause by clause. No explicit 2^n enumeration was used by the benchmark driver. Such data cannot prove polynomial worst-case time.

## Energy barrier: exact special-case observation
For the symmetric family E_n(x)=n * sum_i x_i -3 * sum_{i<j}x_i x_j, let k=sum_i x_i. Then

    E_n(k) = n*k - 3*k*(k-1)/2

is a concave quadratic in k, whose global minimum on k=0,...,n is at an endpoint. E_n(0)=0; E_n(n)=(-n*n+3*n)/2. Therefore, for all n>3, n all-ones is an explicit global minimizer. The barrier along single-bit flips out of all-zeros is Theta(n^2), but THIS highly symmetric example admits a closed-form choice without barrier crossing. It does not imply a universal strategy for arbitrary SAT energies or a P versus NP conclusion.
