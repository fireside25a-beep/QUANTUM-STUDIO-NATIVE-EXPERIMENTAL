# Quantum AXIOM 2.6.8 — Certified ternary block contraction

This release replaces redundant enumeration of a structurally certified set of marked variables in the existing ANF64 projection route. It uses the existing binary projection, witness reconstruction, and original Studio execution. No prior mathematical theorem or native component is overwritten.

## Construction

For ordered anchors $a,b$, the four clauses
$$
(x\lor a\lor b)\land(x\lor a\lor\neg b)\land
(x\lor\neg a\lor b)\land(x\lor\neg a\lor\neg b)
$$
imply the unit $x$. The detector checks literal identity and all four signed combinations in the original input. It does not infer a unit from an incomplete block. The ordered anchor positions in the native detector match the formal detector exactly.

Positive units and certified positive block consequences are fixed before branch enumeration. The existing exact binary residual solver constructs and verifies the witness. In particular, for the complete diagonal family of the preceding release (every $k$), the old recursion visits $2^k$ leaves and the new recursion visits one.

The formal theorem **diagonal_family_closed** combines the exact old and new leaf counts, the complete resource majorant and the normalized circuit's exact success. For arbitrary explicit 3-CNF, **block_generate_correct** and **block_circuit_contract** establish exact SAT/UNSAT correctness.

The resource accounting includes detector work, matrix projection, construction, witness recovery and the complete validated two-copy protocol. Let $L$ denote the explicit unary-index formula encoding length and $r$ the number of uncertified marked bits remaining:
$$
T(F)\le640\,2^r(L+1)^3.
$$
The detector's conservative bounded-record comparison charge is at most $64(L+1)^3$. For all inputs whose marks are certified, **all_marked_certified_final** proves a one-leaf execution with cubic logical resource bound, and correct circuit acceptance or rejection. These work charges describe the indexed-memory model, not a kernel-checked instruction-level refinement or elapsed CPU time.

For unrestricted 3-CNF, the remaining marked set need not be empty or logarithmic. The result resolves the preceding adverse family, not the universal polynomial witness-generator existence hypothesis. The inherited conditional mathematical implication is unchanged and retains its explicit uniform machine-model translation premises. No unconditional equality or separation of general complexity classes is asserted.

## Executed verification

| Check | Result |
| --- | ---: |
| New named Lean theorems | **18** |
| Clean Lean object recompilation | **identical** |
| Independent trust-zero kernel recheck | **PASS** |
| Small CNF cases | **237** |
| SAT / UNSAT | **149 / 88** |
| Independent CaDiCaL / CakeLPR UNSAT certificates | **237 / 88** |
| Exhaustive valuations | **18,078** |
| Native reversible valuations | **18,076** |
| Lean / native exact evaluations | **237/237** |
| Malformed input refusals | **7/7** |
| Original ANF64 compiler rebuild | **byte-identical** |
| Diagonal family scaling | **10 cases, 1 leaf each** |
| Wide original Studio execution | **2,047 / 2,048 logical positions** |

At 2,048 variables and 8,184 clauses, five native runs have a median of 227.093 ms. The original native tableau emits 2,048 digital readouts and the reversible path recovers the initial state exactly. The small-input original AXQIR/QVU path is also exercised. The wide logical positions are digital tableau positions, not physical qubits or an arbitrary dense state vector.

## Reproduction

The additive volume depends on the original Studio runtime (2.6.3), resolution engine (2.6.6) and terminal Lean proof (2.6.7). It includes the new complete ANF64 source, executable, formal source and object, actual input/output packets, independent SAT certificates, and native execution evidence.

Use Lean 4.19.0.

~~~sh
BASE=/path/to/Quantum_AXIOM_Hpoly_Publication_2.6.3
RES=/path/to/Quantum_AXIOM_Hpoly_2.6.6_Resolution_Closure
DIA=/path/to/Quantum_AXIOM_Hpoly_2.6.7_Diagonal_Final
LEAN=/path/to/lean ./tests/recheck.sh "$RES" "$DIA" "$BASE"
python3 tests/qualify.py --resolution "$RES" --base "$BASE" --output /tmp/axiom-block
python3 tests/lean_native_crosscheck.py --lean /path/to/lean --resolution "$RES" --diagonal "$DIA" --qualification /tmp/axiom-block --output /tmp/axiom-block-lean
python3 source/studio_block.py --resolution "$RES" --base "$BASE" --cnf evidence/qualification/family/10/independent_sat/formula.cnf --output /tmp/axiom-studio
~~~

ANF64 is the default route. The inherited optional LLVM affine path remains selectable via --backend llvm.
