# Quantum AXIOM 0.4 — Corrected three-suite independent evaluation

**Evaluation:** actual native execution, output-oriented verification, and representation-aware performance measurement. **Native AXIOM source was not rewritten into C or Python.** External language code was used only to build independent computational references. All run-by-run data and raw outputs accompany this report.

## Evaluation rules

1. **Quantum computation and its representation are different concepts.** Dense complex amplitudes, symplectic tableau, exact cyclotomic coefficients, and a theorem-certified circuit-family reduction compute quantum properties using different representations and workloads. A compact computation is not a fake calculation; nor does it automatically measure generic circuit execution.
2. **Correctness is assessed on the output contract.** For a queried amplitude/certificate, compare that query; for a full-vector solver, compare every amplitude; for stabilizer trajectories, compare records and state digest; for exact branches, compare algebraic probabilities and branch effects. Not all contracts require the same internal algorithm.
3. **Performance comparisons separate algorithm from implementation.** A dense-reference time measures the cost of dense evolution for the same circuit, not the performance of every non-AXIOM quantum library. A family-specific Python reducer measures an independent implementation of the same reduction; its process/import cost is not its computation cost.
4. **No manufactured OOM.** Dense complex128 storage grows as 16 × 2^n bytes. 30 qubits = 16 GiB; 50 = 16 PiB; 56 = 1 EiB, theoretical only. No 56-qubit dense allocation was attempted and no OOM event was invented.
5. **Timing is machine- and scope-dependent.** Spawn-to-output measurements include executable startup, packet input, computation, and returned output (with warm OS page cache). Reference-internal compute-only timing is identified separately. Compilation is not included in per-run timing.

## Suite 1 — non-Clifford AXQP03 hidden-shift family

AXIOM independently validates the 364-operation 56-qubit source-derived packet and evaluates the specified hidden-shift observable with its exact theorem-qualified native algorithm. It never needs to allocate a dense \(2^{56}\) vector for that observable. A *separate* Python reference independently validates the family and evaluates the same identity. The compiled C baseline intentionally evolves the identical circuit in a dense complex128 representation at bounded widths.

| Qubits | AXIOM native spawn-to-output median (ms) | C -O3 dense median (ms) | Python qualified-family median (ms, new process) | Dense complex128 state size |
|---:|---:|---:|---:|---:|
| 4 | 0.406 | 0.915 | 691.656 | 0.000244141 MiB |
| 16 | 0.371 | 6.991 | 666.953 | 1 MiB |
| 20 | 0.402 | 96.216 | — | 16 MiB |
| 24 | 0.466 | 3082.860 | — | 256 MiB |
| 30 | 0.465 | — | — | 16 GiB (calculated) |
| 56 | 0.375 | — | 689.769 | 1 EiB (calculated) |

**Observed:** native 56-qubit output passed input/packet checks, with a separate checksum-valid semantic mutation refused. The 56-qubit Python family reference also ran using a compact theorem-based calculation, not a 56-qubit dense array. Dense 30/56-qubit entries above are *theoretical memory demands and unexecuted references*, never alleged crashes. Lower-width dense runs independently confirmed the selected basis probability, normalization, and correct target.

**Interpretation:** the native-vs-dense result compares two *different representations* solving the same eligible circuit/query. It demonstrates a substantial advantage of using the mathematical structure on this task; it does not establish a universal cross-framework speedup. Native-vs-Python-family compares implementations of a similar mathematical reduction. Python startup is a separate measurement from its internal family evaluation.

## Suite 2 — 2,048-site SpinLiquid stabilizer circuit + 1920×1080 frame

The *actual* AXIOM 24,896-instruction AXQS02 packet was executed in AXIOM and a separate packed X/Z tableau reference. Both produced 512 measurement records, an identical state digest and a byte-identical complete rendered frame. These are distinct implementations of the same symplectic representation family; no full \(2^{2048}\)-amplitude array was attempted.

| Executable stage | Median spawn-to-output (ms) |
|---|---:|
| axiom tableau | 557.281 |
| c o0 tableau | 622.567 |
| c o3 tableau | 267.262 |
| axiom renderer | 25.388 |
| c o0 renderer | 9.947 |
| c o3 renderer | 7.068 |

**Actual output checks:** tableau SHA-256 `33c66b9fd60f6217d9de855cc0db3fd9ef8f8ac638f8c765198cd4252369532f`; frame SHA-256 `d54ee21ec6be104eebbc25a4907d7ae64d30d874c479821ac3ced782ff0bcb84`. Byte-identical output was required before comparing timings. On this specific workload optimized C was faster than AXIOM. This says something about kernel optimization and memory access on this machine, not that C performed dense 2,048-qubit evolution or that AXIOM lacks a native quantum instruction engine.

## Suite 3 — native exact cyclotomic branching, measurement and feedback

AXIOM AXQM05 executes its genuine exact algebraic state and measurement effects. SymPy independently checks exact algebraic quantities from the matching packet. C float64 is a numerical reference, not an exact ring implementation. Compare *branch states and probabilities*, not unrelated H–T–H iteration counts.

| Branch/circuit | AXIOM native execute median (ms, process) | SymPy new-process (ms) | Float64 C process (ms) | Result |
|---|---:|---:|---:|---|
| `state_ccz_feedback` | 0.210 | 1047.078 | 0.929 | Exact branch check PASS |
| `state_ht_h_branch0` | 0.160 | 1224.194 | 1.219 | Exact branch check PASS |
| `state_ht_h_branch1` | 0.307 | 1136.726 | 1.013 | Exact branch check PASS |

All three branches passed the exact symbolic agreement gate. The SymPy new-process time includes interpreter and library setup. The C float64 probability agreement does not mean float64 is mathematically exact for arbitrary depth.

## Independent complete-array witness: what conventional dense references really did

To avoid relying on self-reported PASS text, three independent programs (compiled C, NumPy, CPU PyTorch) emitted their complete **1,048,576-element complex128 arrays** from each of three 20-qubit circuits. The evaluator compared every amplitude and independently checked four analytically computable basis values.

| 20-qubit circuit | Nonzero basis amplitudes | Largest pairwise absolute disagreement |
|---|---:|---:|
| analytic_H20_T_CCZ | 1,048,576 | 0 |
| actual_142_gate_AXQP03_20q | 1 | 1.11e-15 |
| general_nonclifford_20q_interference | 196,608 | 4.38e-19 |

**OS-observed peak RSS for the actual 142-gate packet, this rerun:** C_O3 16,896 KiB, NUMPY 148,208 KiB, TORCH 382,340 KiB. The actual complex state has 16,777,216 bytes (=16 MiB). Larger Python RSS includes its runtime and temporaries. Those programs do compute full 20-qubit state vectors; they do not call AXIOM.

**Scope:** this full-array witness compares conventional dense reference implementations *to each other*. AXIOM’s 56-qubit certificate path has a different output contract; the 20-qubit dense arrays were not relabeled as AXIOM full-state dumps. Separately, AXIOM’s original 20-qubit packet yields the same target probability under the full-vector reference.

## Framework availability, hardware and adversarial checks

- numpy: `2.3.5`.
- torch: `2.10.0+cpu`.
- sympy: `1.14.0`.
- qiskit_aer: `UNAVAILABLE`.
- stim: `UNAVAILABLE`.
- PyTorch was run on CPU; no GPU framework speed is claimed. Qiskit Aer and Stim were unavailable on this host and were not assigned performance numbers. The benchmark packets also contain no recorded external quantum-device/HIL measurement.
- Native malformed-input rejection tests: 3 PASS cases (including checksum-valid semantic corruption).
- An additional release recheck found a copied legacy G11 dense executable without the execute bit. The evaluation worktree restored mode 0755 (no binary content changes) before rerunning; the verification outcome is recorded separately in `results/RELEASE_RERUN_EXIT.txt`.

## Evaluation verdict

**PASS for the measured native and reference workloads.** AXIOM demonstrates exact, very fast native execution of its validated 56-qubit non-Clifford hidden-shift family; successful 2,048-site native tableau processing with real measurement outputs and frame rendering; and exact native non-Clifford algebraic measurement/feedback. These accomplishments are evaluated by the actual output evidence and execution contract, not by whether the internal representation resembles a dense array.

The comparisons reveal two complementary strengths: an algorithmic/representation advantage against dense evolution on structured tasks, and a compact native runtime with low measured end-to-end latency. A family-matched Python reducer and a packed-tableau C reference demonstrate that the mathematical methods can be reimplemented elsewhere; this does not erase AXIOM’s native compiler and execution engineering, and does not make dense 56-qubit state vectors feasible. No general 56-qubit arbitrary-circuit speedup, GPU framework result, or observed 56-qubit dense OOM is claimed by these runs.

## Complete files and reproduction

- `Quantum-AXIOM-0.4/` — full canonical project source, 24 native executables, original signed engine, tests, qualification records and earlier benchmark evidence.
- `EVALUATOR_CORRECTED/logs/FRESH_FULL_THREE_SUITE_RUN.log` and `Quantum-AXIOM-0.4/evidence/head_to_head_20261113/results/HEAD_TO_HEAD_MEASUREMENTS.json` — fresh full suite and timing details.
- `EVALUATOR_CORRECTED/logs/FRESH_20Q_ANALYTICAL.log`, `ANALYTICAL_20Q_WITNESS_RESULTS.json` — independent closed-form checks.
- `EVALUATOR_CORRECTED/logs/FRESH_20Q_ALL_AMPLITUDES.log`, `FULL_COMPLEX_VECTOR_WITNESSES/FULL_VECTOR_COMPARISON.json` and `*.complex128` — all nine complete reference arrays, 16 MiB each.
- `EVALUATOR_CORRECTED/reference_implementations/` and `reference_binaries/` — independent evaluator source and bounded classical reference executables; these are not AXIOM runtime dependencies.
- `EVALUATOR_CORRECTED/scripts/` — source and reproducibility commands; `EVALUATOR_CORRECTED/provenance/` — source identities and file hashes.
- `EVALUATOR_CORRECTED/logs/RELEASE_RERUN_COMPLETION.log` and `results/RELEASE_RERUN_EXIT.txt` — comprehensive original-release regression outcome, separate from head-to-head verdict.

**Generated:** 2026-11-13T16:55:59.205875+00:00. All tabulated values above were loaded from this rerun’s machine-readable evidence, not transcribed from earlier chats.
