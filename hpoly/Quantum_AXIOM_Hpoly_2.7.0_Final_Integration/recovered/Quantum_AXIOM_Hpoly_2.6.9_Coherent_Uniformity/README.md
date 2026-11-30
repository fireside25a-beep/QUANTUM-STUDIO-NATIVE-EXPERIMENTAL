# Quantum AXIOM 2.6.9 — Coherent uniformity

The direct coherent route is implemented as a deterministic ANF64 streaming generator which consumes the original QRGEN3 CNF packet and emits the exact inherited Lean circuit encoding. It never calls a SAT solver or reads a satisfying assignment. The original Studio engines execute the emitted gates. The previous exact witness generator and its independent certificates remain intact.

## Exact theorem

For every explicit formula F with n variables, let C be the Hadamard preparation on all n positions, with full readout. Its exact integer amplitude in the inherited semantics is 1 on the 2^n basis states and zero elsewhere, with common normalization denominator sqrt(2^n). Thus the normalized circuit has n Hadamard gates, size 3n, and

$$
\Pr[V(F,Z)=1]=\frac{\#\operatorname{SAT}(F)}{2^n}.
$$

The output encoding length is bounded by 8(n+1)^2. The implemented streaming emitter admits every clause and performs a write-only traversal of the gate encoding. Its logical I/O charge satisfies

$$
T_{\mathrm{emit}}(F)\le64(L+1)^2
$$

for the inherited explicit unary-index input length L. The charge is a mathematical bounded-record I/O model; the native execution is independently tested rather than represented as a kernel-checked finite-tape refinement.

For any polynomial q the formal proof constructs a satisfiable unit-clause formula with one satisfying assignment for which the inverse-polynomial success inequality fails. This is an exact diagonal against the particular uniform-state generator, not against all formula-dependent quantum generators. A sufficiently dense class of formulas admits the previously verified amplification directly; the universal hypothesis requires a formula-dependent method that guarantees sufficient mass on satisfying assignments for all input formulas.

The central theorem **coherent_generation_final** combines exact amplitude semantics, the polynomial emission budget, the preceding exact witness route, the diagonal success failure of uniform preparation, and the existing conditional complexity-class implication. All original formal definitions remain unchanged.

No proof of universal H_poly, its negation, or general complexity-class equality or separation is claimed.

## Executed verification

- 21 new named Lean theorems.
- Clean Lean 4.19.0 recompilation, byte-identical; independent trust-zero check.
- ANF64 native executable byte-identical on compiler rebuild.
- 237 small formulas: exact Lean/native encoding and model-count evaluations; independent CaDiCaL outcomes and 88 independently checked UNSAT LRAT certificates.
- 18,078 exhaustive classical valuations for independent model-count checks.
- The original dense QVU executes H gates and returns equal fixed-point amplitudes up to width 12.
- The original tableau executes 2,048 logical positions; the two deterministic measurement replays return 2,048 readouts each (flag 2, explicitly replayed measurement choices). These are not independent random samples or physical qubits.
- At width 2,048, the exact native circuit encoding contains 4,206,595 bytes and is emitted in a five-run median of 8.348 ms.
- No malformed packet among the seven refusal cases emits output.

## Reproduce

Original runtime 2.6.3, resolution release 2.6.6, terminal proof 2.6.7 and block contraction 2.6.8 are required. They are not duplicated in this additive volume.

~~~sh
BASE=/path/to/Quantum_AXIOM_Hpoly_Publication_2.6.3
RES=/path/to/Quantum_AXIOM_Hpoly_2.6.6_Resolution_Closure
DIA=/path/to/Quantum_AXIOM_Hpoly_2.6.7_Diagonal_Final
BLO=/path/to/Quantum_AXIOM_Hpoly_2.6.8_Block_Contraction
LEAN=/path/to/lean ./tests/recheck.sh "$RES" "$DIA" "$BLO" "$BASE"
python3 tests/qualify.py --resolution "$RES" --block "$BLO" --base "$BASE" --output /tmp/axiom-coherent
python3 tests/lean_native_crosscheck.py --lean /path/to/lean --resolution "$RES" --diagonal "$DIA" --block "$BLO" --qualification /tmp/axiom-coherent --output /tmp/axiom-coherent-lean
~~~

Actual source, compiled executable, Lean source and object, circuit bytes, QVU and tableau execution traces, SAT records, and qualification results are included.
