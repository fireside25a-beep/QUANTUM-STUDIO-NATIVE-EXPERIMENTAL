# CAELUM × Quantum AXIOM — mathematical research on 3-SAT (21 Nov 2026)

## Honest result

**P versus NP is not settled.** The genuine new engineering deliverable here is a native,
source-checked, proof-producing, polynomial-time **XOR-encoded 3-CNF subclass solver**
with exact GF(2) certificates, plus a CAELUM native polynomial clause-evaluation kernel,
a native hardware-entropy/QVM journal chain, and an exact symmetry reduction for a
separate infinite family of 3-CNF formulas. No external SAT oracle supplies decisions.

### Original programs and source boundaries

- CAELUM 0.4.1 ABI 1.3: real `libcaelum_port.so.0.4.1`, `cp_law_predict`,
  `cp_law_discover`, `cp_random_init`. Original engine and published 0.4.1 binary unchanged.
  Original CAELUM 0.4.0 source and actual four-stage 0.4.1 hotfix archived separately.
- Quantum AXIOM original G11/R3: actual ANF64 `anf_stage3.x86_64`,
  `quantum_machine.x86_64`, `reverse_history.x86_64`, plus last-session
  `axiom_sat3.x86_64`. Original binaries not modified.
- New research adapters and exact GF(2) eliminator are written in C11, compiled into
  their own native ELF. **They are not rewritten ANF64 native source, nor a new physical
  2,048-qubit substrate**. This separation prevents false provenance.
- `QENTROPY` original ANF64 machine source checks `CPUID` leaf 7, gates RDSEED,
  retries up to 64 times, and records a word. Fresh QVM histories were reversed twice,
  compared byte-identically, and kept. The algebraic proof is deterministic and its
  validity does NOT depend on entropy. This is actual CPU instruction HIL,
  not external physical-qubit measurement.

## Proposition 1 — exact 3-SAT clause energy

For a clause `(l1 OR l2 OR l3)`, define false bits `u = 1-l1`, `v = 1-l2`,
`w = 1-l3`, where literals are evaluated as Boolean 0/1.
Then its violation indicator is the exact integer `e(u,v,w)=uvw`.
For a CNF `F`, define `E_F(x)=sum_C e_C(x)`.

**Proof.** Every factor is either zero or one, and the product equals one iff
all three literals are false. Consequently `E_F(x)` is the number of violated
clauses; `F` is SAT iff `min_x E_F(x)=0`. This energy evaluation requires `O(m)`
work for a *specified* assignment and does NOT solve the minimization. QED.

### Exact local quadratization, preserving satisfiability

Introduce a fresh auxiliary bit `y_C` for every 3-clause. Define

`P(u,v,y)=uv-2uy-2vy+3y` and `Q_C= y*w + 2*P(u,v,y)`.

For every `u,v,w in {0,1}`, the unique correct `y=uv` has `P=0` and
`Q_C=uvw`. Every incorrect y has `P>=1`, and if `uv=1` the incorrect y=0
has `Q_C=2`, exceeding the correct `Q_C <=1`; otherwise the wrong y=1
has `Q_C>=2`. Therefore `min_y Q_C=uvw` EXACTLY, without any approximation.
Thus `min_{x,y} sum_C Q_C(x,y)=min_x E_F(x)`; the QUBO uses `n+m`
binary variables and O(m) quadratic terms. This is a polynomial
*reduction/evaluation*, NOT a polynomial global optimization algorithm.

**Native acceptance:** CAELUM 0.4.1 evaluated all eight Boolean triples
with no error and the 16 auxiliary-bit cases passed. Then 64 supplied assignments
per native CNF, including n=2,048, were checked against the direct
clause-violation integer count and the exact QUBO minimum. All passed.
The assignments were sampled, never used as evidence for a global minimum.

## Proposition 2 — exact XOR3 polynomial

For bits a,b,c, define

`X(a,b,c)=a+b+c-2(ab+ac+bc)+4abc`.

The truth table on eight Boolean triples gives exactly `a XOR b XOR c`,
so the violation energy of equation `a XOR b XOR c = t` is

`e_t(a,b,c) = t + (1-2*t)*X(a,b,c)`,  t in {0,1}.

This is a degree-3 polynomial in **three** variables, within the real
CAELUM API's source-verified `CP_LAW_INPUT_LIMIT=3`, `CP_LAW_TERM_LIMIT=16`.
The new adapter submits its explicit, mathematically proven coefficients to
original `cp_law_predict`. It does **not** claim CAELUM *discovered* XOR by ML.
All 16 local b/assignment combinations passed exactly.

Each XOR equation on three distinct variables has exactly four falsifying
assignments. For each, emit the single 3-CNF clause false only on that
assignment. The conjunction of the four clauses is logically equivalent to
that XOR equation. The native recognizer checks **all four banned rows**,
exact distinct-variable identity and opposite-parity truth-table shape before
it ever accepts a block. Inputs outside the recognized promise are REJECTED
rather than misclassified.

## Theorem 3 — a complete polynomial SAT/UNSAT procedure for the XOR-block subclass

Input: a 3-CNF whose clauses form a sequence of 4-clause complete XOR gadgets
as checked above. Let `q=m/4` and n be the number of variables. Each gadget
is an equation over GF(2), yielding matrix `A in GF(2)^(q x n)` and b.

Perform Gaussian elimination, maintaining for each reduced equation a
provenance vector indicating which original equations XOR to it. There are
exactly two possible outcomes:

- **Inconsistent:** a reduced row `0=1`. The provenance list is a separately
  checkable certificate: summing the corresponding original equations must
  cancel all LHS variables and produce RHS 1. UNSAT is thus proved.
- **Consistent:** back-substitute to obtain x, check every original equation,
  then check every original 3-CNF clause. This is a SAT witness.

Both directions follow from equivalence of each gadget to its XOR equation,
and invertibility of elementary row additions over GF(2).

Implementation: word-packed rows, unit-pivot elimination, word-packed
provenance and explicit certificate. Worst-case upper bound (not tight) is
`O(q*n*(ceil(n/64)+ceil(q/64)) + n^2 + m)` on 64-bit word operations,
with `O(n*(ceil(n/64)+ceil(q/64))+m)` memory; it is polynomial in the
*explicit input length*. Input pattern recognition takes O(m).

**Actual tests:** 100 randomly generated, guaranteed-SAT XOR systems and
100 guaranteed-UNSAT XOR systems, independently checked; 200/200 PASS.
On connected cubic-graph parity contradictions, n in
`{30,75,150,300,750,2046}`, all six produced independently verified
0=1 certificates. At n=2046, m=5456, 1364 parity equations, rank 1363,
full proof uses 1364 rows; native execution around 1.5 ms in this run.
Corresponding SAT modifications at n=30,150,2046 returned independently
verified satisfying assignments. Legacy AXIOM SAT3 solved n=30 but reported
UNKNOWN for all five larger unsatisfiable parity cases with its saved budget.

**This theorem is for the recognized XOR encoding, not arbitrary 3-SAT.**
General 3-SAT with additional ordinary clauses is NP-complete and not handled
by this elimination alone; the hybrid explicitly falls back to bounded AXIOM.

## Theorem 4 — bypassing a quadratic barrier in a particular CAELUM energy

The previously studied symmetric model on n bits has energy

`E_n(x) = n * sum_i x_i - 3 * sum_{i<j} x_i*x_j`.

Put `k=sum_i x_i`, an integer between 0 and n. Then *exactly*

`E_n(k) = n*k - (3/2) k(k-1)`.

Its second finite difference is `-3`, so the function is strictly concave
in k. A concave function on [0,n] reaches its minimum at one of the two
endpoints. Hence `min E_n = min(0,n(3-n)/2)`, achieved for n>=4 by all ones.

Starting from all zeros and flipping a *single* bit at a time, zero is a
strict local minimum because E_n(1)=n>0; the peak near
`k=n/3+1/2` rises by `Theta(n^2)`. The global optimization nevertheless
has an exact constant-number-of-endpoints solution (plus O(n) to emit its
assignment). This bypasses the barrier without random jumps or enumeration,
**because of verified permutation symmetry**. The same shortcut is NOT
valid for arbitrary non-symmetric 3-CNF energies.

CAELUM discovered the one-variable normalized quadratic in 257-row datasets
for n={20,50,100,200,500,2048}. `cp_law_predict` was checked for **every
count k=0,...,n** (not every 2^n assignment). Maximum normalized errors
were below `8e-16` across all six fitted laws.

## Theorem 5 — a fully explicit infinite 3-CNF family decided by n+1 count classes

Let F_n contain every positive 3-literal clause on distinct i<j<k, AND
its all-negative analogue. It contains `2*C(n,3)` actual clauses (when
materialized). With exactly k true variables, the number of violations is

`V_n(k) = C(k,3)+C(n-k,3)
        = C(n,3) - (n-2)*k*(n-k)/2`.

This is a convex quadratic in k (for n>=3); it is minimized near n/2.
The formula is SAT for 3<=n<=4 and UNSAT for every n>=5:
SAT would require both k<=2 (no three ones) and n-k<=2 (no three zeros),
thus n<=4. This reasoning is valid for **all n**, not mere extrapolation.

There are only `n+1` distinct energy classes under full permutation
symmetry, regardless of 2^n assignments. CAELUM discovered and reproduced
the normalized polynomial at n={3,4,5,10,20,50,100,120,500,2048};
max error below `1e-15`. **For n=2048 the 2,859,118,592 clauses are
implicit in the symbolic formula; they were NOT generated or sent to the
native 3-CNF parser.** Explicit native comparisons were made for n=5,10,20.

## The unsolved general problem (no invented proof)

For arbitrary 3-SAT, nothing above proves a polynomial-time global minimizer
of `sum_C e_C` or a guaranteed polynomial construction of an UNSAT certificate.
The native solver's DPLL still has a search tree and a scan cap, and may return
UNKNOWN; entropic RDSEED changes a seed, not that logical boundary. The
parity decomposition applies only when structure is actually detected.
An arbitrary 3-CNF might lack both symmetry and XOR structure, and a
polynomial model-fitting/evaluation call cannot prove a global minimum.

A real P=NP result requires an **unconditional uniform worst-case bound** for
every 3-CNF and a sound decision on both SAT and UNSAT, or an independently
valid equivalent theorem. That proof has NOT been found here.

## Reproduce and falsify

- `src/caelum_3sat_math.c` / `bin/caelum_3sat_math`: local quadratization,
  symmetry theorem numerical runs, real CAELUM polynomial prediction/discovery.
- `src/caelum_xor3_solver.c` / `bin/caelum_xor3_solver`: native proof-producing
  subclass SAT solver, original CAELUM parity kernel.
- `src/independent_proof_checker.py`: independently checks each output
  proof against all original 3-CNF clauses.
- `src/validate_random_parity.py`: 100 SAT + 100 UNSAT random structural tests.
- `src/make_tseitin_3cnf.py`: independently specified connected cubic graph
  generator, all cases and SHA-256 records saved.
- `RUN_HIL_CAELUM_AXIOM_SAT.sh`: CPUID/RDSEED QVM history and reversible replay,
  algebraic fast path for complete XOR blocks, original AXIOM native fallback
  if not recognized. Does not call a Python solver at runtime.
- `logs/` includes initial failed C compiler attempt, all positive/negative
  results and untouched historical AXIOM comparison outputs.
- `cases/` includes exact formulas, with true SAT/UNSAT negative controls.
- `results/` contains all UNSAT clause-index certificates, SAT models, and HIL journals.

Source scope: explicitly audited original relevant math/entropy/ABI/solver files
and retained full source archives for further analysis. We do **not** claim
that every unrelated archived file was line-by-line reviewed in this iteration.
