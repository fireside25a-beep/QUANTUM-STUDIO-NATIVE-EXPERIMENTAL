# Quantum AXIOM Separator Closure 2.6.0

**Research supplement: Separator Contraction for Coherent Non-Affine Preparation.**

This additive release continues Affine Closure 2.4.0 and Non-Affine Closure 2.5.0. It contains newly implemented native exact contraction kernels, independently checked factor certificates, complete coherent programs, count recovery, new formal source and compiled objects, an English research manuscript, figures, deterministic input generators, and replay tooling. Earlier sources and binaries are intentionally not copied or replaced.

## Scientific result

For arbitrary finite explicit 3-CNF, reverse elimination computes exact local conditional amplitudes. A supplied order of induced separator width $w$ gives a polynomial-overhead $O((m+n)2^{w+1})$ table-work bound and $n+O(w)$ logical wires. One connected star family needs exponentially many explicit residual-frontier states in the same forward order for which separator width is two. The exact preparation construction requires no retained history, oracle postselection, or measurement. Exact rational conditional access also permits recovery of the entire model count. This is a closed mathematical implication about the conditional protocol, not a solution to the unrestricted 3-SAT or complexity-class questions.

The 2,047-variable connected star, overlapping XOR/OR, tree, forced star and contradictory star all run through the same native contraction kernel. A width-two satisfiable case uses 2,048 logical wires. These are classical machine executions and ideal circuit descriptors, not physical realizations of thousands of quantum bits. The new AArch64/RISC-V native objects and freestanding ELFs are compiled but not physically qualified; x86-64 is executed.

## Reproduce

Requirements: the extracted prior releases (2.4.0 and 2.5.0), Linux x86-64, Python 3.10+ (assertions enabled), GNU ld, LLVM 19 shared library, the matching linker, Lean 4.19.0 with the full matching standard library. Matplotlib is only needed to regenerate figures. No network download is necessary if these dependencies are already installed.

```sh
sha256sum -c SHA256SUMS.txt
python3 run_pipeline.py \
  --previous /path/to/Quantum_AXIOM_NonAffine_Closure_2.5.0 \
  --affine /path/to/Quantum_AXIOM_Affine_Closure_2.4.0 \
  --lean /path/to/lean-4.19.0/bin/lean \
  --lld /path/to/ld.lld \
  --workdir /path/to/new-replay
```

The runner verifies the supplied supplement manifest, rebuilds all ten new native artifacts, reruns the 58-case study, rechecks the predecessor's 299 original CNFs and count certificates, runs arithmetic and refusal controls, reconstructs counts from emitted conditional schedules, tests a new external formula, regenerates the Lean arithmetic statements, and compiles/audits them. It compares all canonical data bytes, excluding measured timings. It never writes into the earlier releases.

To evaluate a new explicit DIMACS 3-CNF:

```sh
python3 verify_formula.py example.cnf --previous /path/to/2.5.0 --affine /path/to/2.4.0 --out /path/to/new-result
```

You may add `--order order.json` for a one-based variable permutation. Otherwise deterministic minimum-degree elimination with fill is used. This is a heuristic, not a uniform width guarantee. The native table interface uses addressable materialized rows; large separators can require exponential storage. Wide cases are handled through small local separators, not dense statevector allocation or arbitrary truncation.

## Native ABI

The new portable LLVM IR is the implementation of the arithmetic and contraction kernels. Python implements deterministic bucket routing, independent arbitrary precision checking, serialization and orchestration. The previous actual native X/CNOT/Toffoli, ANF64 and SSE2 branching engines execute the gate and amplitude operations. The native symbols are:

| Symbol | Contract |
|---|---|
| qax_add(out,a,b,limbs) | Exact unsigned little-endian multiword addition. |
| qax_mul(out,a,b,limbs) | Exact unsigned little-endian multiword multiplication. |
| qax_project(assignment,mask) | Packed projection onto selected scope bits, in order. |
| qax_contract(limbs,rows,nf,masks,offsets,data,out,tmp) | For each union assignment, multiply corresponding entries of every incident factor. Offsets count factor rows. |
| qax_marginal(limbs,half,product,out) | Add corresponding low/high table halves after eliminating the top union bit. |

Buffers are caller-owned, correctly sized, and disjoint. Arithmetic returns 0 for success, 65 for invalid zero size, 66 for overflow; no result may be consumed after nonzero status. Native indices and masks use unsigned 64-bit words. Every count has at most n+1 bits, and the driver allocates that capacity rounded up to limbs. The native machine arrays use host-addressable storage, not an arbitrary problem-size limit. The standalone linked ELFs are arithmetic kernels and are not BIOS boot images.

## Reproducibility and formal boundary

58 new formulas: 50 SAT, 8 UNSAT. Thirty-three small SAT register replays check all satisfying strings and clean work; seventeen larger ones use exact symbolic support and native template checks. CaDiCaL 2.1.2 plus CakeLPR from 2.4 qualify decision results. An independent exact factor certificate checks all factor products, original clause tables, marginal sums and routing. The predecessor recheck uses each original CNF and original order. The separate count recovery reads only the generated rational schedule before comparing the resulting count.

Lean verifies 14 generic algebraic/reversible statements and 190 distinct arithmetic blocks covering all new certificate multiplication and addition relations. Ordinary kernel reduction, not externally trusted native_decide, is used. The full ideal-circuit proof is in the manuscript; the formal arithmetic audit does not claim to formalize all quantum mechanics or the external solver. The 477 canonical files replay identically, excluding wall-clock timing. Nine adversarial refusals and 22,645 arithmetic/projection checks are retained. All ten compiled/assembly artifacts rebuild byte-identically on the recorded toolchain.

The evidence includes actual CNFs, factor certificates, rotation schedules with reversible gate records, independent proofs, run timings, register replays and count-recovery traces, not only summaries. The predecessor recheck references prior input hashes instead of duplicating those inputs. Each delivered file other than the SHA manifest is hashed.

Two additional zero-variable boundary tests are retained under the edge-case evidence: the empty conjunction yields one solution, while a single empty clause yields a checked UNSAT refusal. Both use the same external-formula entry point. The external seven-variable evaluation yields exactly 24 satisfying assignments.
