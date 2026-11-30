# AXIOM SAT3 native/HIL: proved interface properties and limits

## Actual implementation

The new SAT3 executable is compiled by the original G11.1 ANF64 self-hosted x86-64 compiler from first-party ANF64 source, with native ELF BSS, native syscalls, and native CPUID/RDSEED when used in standalone mode. It is not a C/Python SAT implementation and no external solver is consulted for the native decision. Source units are under 600 lines each; `BUILD_NATIVE.sh` concatenates and recompiles them to a byte-identical ELF.

DIMACS reader: exactly three signed literals per clause; 1..2048 variables, 1..25000 clauses, <=2097152 input bytes, with 1-based variables. Duplicated literals are accepted. Malformed input must return code 65 without claiming SAT/UNSAT.

Main search: randomized clause-guided WalkSAT over a sparse incident-clause graph. On flipping variable x, the engine updates only incident clauses and an O(1) swap-delete bag of unsatisfied clauses. Candidate moves consider the number of previously satisfied clauses made false; the random-walk probability is 7/16. There is no loop enumerating all 2^n assignments. Each randomized run has a bounded flip budget and eight restarts. A SAT answer requires a second native scan of every clause and an explicit full DIMACS witness.

Exact fallback: DPLL with repeated unit propagation, conflict backtracking, a two-phase decision frame, and rollback of a variable trail. For small instances it can finish all search branches and returns UNSAT; a finite scan budget returns UNKNOWN for unclosed searches. `--exact` skips randomized search and executes the same bounded DPLL only. DPLL may require exponential work on adversarial formulas; neither the tests nor this implementation establish a worst-case polynomial bound.

## Real entropic HIL chain

`RUN_HIL_SAT.sh` performs native self-hosted compilation of a G11.1 quantum seed, executes the unchanged `quantum_machine.x86_64` with QENTROPY and entropy-conditioned phase, reverses its *complete history* twice using unchanged `reverse_history.x86_64`, checks byte identity, and passes the original canonical history to the first-party SAT3 native executable. SAT3 verifies the journal header, all field bounds, payload size, FNV1a64, and the retained hardware entropy word. The machine QENTROPY uses genuine CPU CPUID-gated RDSEED with carry-flag retry; no fabricated physical readout.

This verifies CPU instruction entropy entering a 32-site **digital stabilizer** quantum machine and subsequently influencing the branch choices of a 2048-**variable** classical SAT solver. It is not physical-qubit entanglement, an external FPGA/QPU HIL measurement, or PolyCell/HyperTP's later 2048-site engine. That newest archive was not available as bytes and was not substituted or claimed to have run. The original QVU1 dense executor remains separately qualified for its 20-qubit profile and the 16/16 native reversible OR predicate cases (numerically approximate Q30).

The original `native_q_seed` produces 64-byte unkeyed seeds with real getrandom and CF-confirmed RDSEED on this host. Its *header* can be validated, but a raw QSEED payload has no authenticated checksum. A deliberate entropy-byte mutation was therefore ACCEPTED; it is a documented format limitation. For the canonical HIL path use the QVM history + reverser. FNV is not a cryptographic signature, so protect artifacts with external SHA-256 and a trusted workflow.

## Why this does not settle P versus NP

These are correctness and performance tests on finite samples, not a proof that all 3-CNF formulas are solved in O(n^k) time. Planted instances are known satisfiable by construction, but the witness is **not** supplied to the native solver. Uniform random formulas at clause density ~4.26 can be SAT or UNSAT; the native solver returns UNKNOWN when its bounded search does not finish. The optimizer is heuristic; the DPLL fallback's worst-case decision tree remains exponential. A general polynomial bound or a novel physical mechanism that removes it has not been demonstrated.

Lean formalization was not claimed: no general polynomial theorem is currently available to formalize. The Python independent oracle enumerates only very small formulas for test verification; it is never linked into native execution and is never used to decide the 20..2048 scale runs.
