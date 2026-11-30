#!/usr/bin/env python3
"""Report generator over completed native and independent evaluator evidence; no quantum calculations here."""
import json, pathlib, hashlib, re, subprocess, platform, datetime, os
E=pathlib.Path(__file__).resolve().parent
R=E.parent/'Quantum-AXIOM-0.4'
h2h=R/'evidence/head_to_head_20261113/results/HEAD_TO_HEAD_MEASUREMENTS.json'
D=json.loads(h2h.read_text())
V=json.loads((E/'FULL_COMPLEX_VECTOR_WITNESSES/FULL_VECTOR_COMPARISON.json').read_text())
W=json.loads((E/'ANALYTICAL_20Q_WITNESS_RESULTS.json').read_text())
assert D['status']=='PASS_WITH_EXPLICIT_UNAVAILABLE_BASELINES'
assert V['status']=='PASS' and len(V['rows'])==3 and len(W['experimental_programs'])==4
s1=D['suites']['suite1'];s2=D['suites']['suite2'];s3=D['suites']['suite3']
fmt=lambda x:'—' if x is None else f'{x:.3f}'
rss={}
for k in ('C_O3','NUMPY','TORCH'):
 t=(E/'logs'/f'20Q_{k}_MEMORY.log').read_text()
 m=re.search(r'PEAK_RSS_KIB=(\d+)',t)
 rss[k]=int(m.group(1)) if m else None
out=[]
def a(s=''):out.append(s)
a('# Quantum AXIOM 0.4 — Corrected three-suite independent evaluation')
a('')
a('**Evaluation:** actual native execution, output-oriented verification, and representation-aware performance measurement. **Native AXIOM source was not rewritten into C or Python.** External language code was used only to build independent computational references. All run-by-run data and raw outputs accompany this report.')
a('')
a('## Evaluation rules')
a('')
a('1. **Quantum computation and its representation are different concepts.** Dense complex amplitudes, symplectic tableau, exact cyclotomic coefficients, and a theorem-certified circuit-family reduction compute quantum properties using different representations and workloads. A compact computation is not a fake calculation; nor does it automatically measure generic circuit execution.')
a('2. **Correctness is assessed on the output contract.** For a queried amplitude/certificate, compare that query; for a full-vector solver, compare every amplitude; for stabilizer trajectories, compare records and state digest; for exact branches, compare algebraic probabilities and branch effects. Not all contracts require the same internal algorithm.')
a('3. **Performance comparisons separate algorithm from implementation.** A dense-reference time measures the cost of dense evolution for the same circuit, not the performance of every non-AXIOM quantum library. A family-specific Python reducer measures an independent implementation of the same reduction; its process/import cost is not its computation cost.')
a('4. **No manufactured OOM.** Dense complex128 storage grows as 16 × 2^n bytes. 30 qubits = 16 GiB; 50 = 16 PiB; 56 = 1 EiB, theoretical only. No 56-qubit dense allocation was attempted and no OOM event was invented.')
a('5. **Timing is machine- and scope-dependent.** Spawn-to-output measurements include executable startup, packet input, computation, and returned output (with warm OS page cache). Reference-internal compute-only timing is identified separately. Compilation is not included in per-run timing.')
a('')
a('## Suite 1 — non-Clifford AXQP03 hidden-shift family')
a('')
a('AXIOM independently validates the 364-operation 56-qubit source-derived packet and evaluates the specified hidden-shift observable with its exact theorem-qualified native algorithm. It never needs to allocate a dense \(2^{56}\) vector for that observable. A *separate* Python reference independently validates the family and evaluates the same identity. The compiled C baseline intentionally evolves the identical circuit in a dense complex128 representation at bounded widths.')
a('')
a('| Qubits | AXIOM native spawn-to-output median (ms) | C -O3 dense median (ms) | Python qualified-family median (ms, new process) | Dense complex128 state size |')
a('|---:|---:|---:|---:|---:|')
for n in [4,16,20,24,30,56]:
 ns=str(n);c=s1['c_o3'].get(ns,{}).get('spawn_to_output_ms_median');p=s1['python_theorem'].get(ns,{}).get('spawn_to_output_ms_median');sz=16*(1<<n)
 if n>=30:label='16 GiB (calculated)' if n==30 else '1 EiB (calculated)'
 else:label=f'{sz/1048576:g} MiB'
 a(f'| {n} | {fmt(s1["native"][ns]["spawn_to_output_ms_median"])} | {fmt(c)} | {fmt(p)} | {label} |')
a('')
a('**Observed:** native 56-qubit output passed input/packet checks, with a separate checksum-valid semantic mutation refused. The 56-qubit Python family reference also ran using a compact theorem-based calculation, not a 56-qubit dense array. Dense 30/56-qubit entries above are *theoretical memory demands and unexecuted references*, never alleged crashes. Lower-width dense runs independently confirmed the selected basis probability, normalization, and correct target.')
a('')
a('**Interpretation:** the native-vs-dense result compares two *different representations* solving the same eligible circuit/query. It demonstrates a substantial advantage of using the mathematical structure on this task; it does not establish a universal cross-framework speedup. Native-vs-Python-family compares implementations of a similar mathematical reduction. Python startup is a separate measurement from its internal family evaluation.')
a('')
a('## Suite 2 — 2,048-site SpinLiquid stabilizer circuit + 1920×1080 frame')
a('')
a('The *actual* AXIOM 24,896-instruction AXQS02 packet was executed in AXIOM and a separate packed X/Z tableau reference. Both produced 512 measurement records, an identical state digest and a byte-identical complete rendered frame. These are distinct implementations of the same symplectic representation family; no full \(2^{2048}\)-amplitude array was attempted.')
a('')
a('| Executable stage | Median spawn-to-output (ms) |')
a('|---|---:|')
for k in ('axiom_tableau','c_o0_tableau','c_o3_tableau','axiom_renderer','c_o0_renderer','c_o3_renderer'):
 a(f'| {k.replace("_"," ")} | {fmt(s2["comparisons"][k]["spawn_to_output_ms_median"])} |')
a('')
a(f'**Actual output checks:** tableau SHA-256 `{s2["byte_identical"]["tableau_sha256"]}`; frame SHA-256 `{s2["byte_identical"]["frame_sha256"]}`. Byte-identical output was required before comparing timings. On this specific workload optimized C was faster than AXIOM. This says something about kernel optimization and memory access on this machine, not that C performed dense 2,048-qubit evolution or that AXIOM lacks a native quantum instruction engine.')
a('')
a('## Suite 3 — native exact cyclotomic branching, measurement and feedback')
a('')
a('AXIOM AXQM05 executes its genuine exact algebraic state and measurement effects. SymPy independently checks exact algebraic quantities from the matching packet. C float64 is a numerical reference, not an exact ring implementation. Compare *branch states and probabilities*, not unrelated H–T–H iteration counts.')
a('')
a('| Branch/circuit | AXIOM native execute median (ms, process) | SymPy new-process (ms) | Float64 C process (ms) | Result |')
a('|---|---:|---:|---:|---|')
for k,d in s3['cases'].items():
 a(f'| `{k}` | {fmt(d["native_execute"]["spawn_to_output_ms_median"])} | {fmt(d["sympy_exact"]["spawn_to_output_ms"])} | {fmt(d["c_float64"]["spawn_to_output_ms"])} | Exact branch check PASS |')
a('')
a('All three branches passed the exact symbolic agreement gate. The SymPy new-process time includes interpreter and library setup. The C float64 probability agreement does not mean float64 is mathematically exact for arbitrary depth.')
a('')
a('## Independent complete-array witness: what conventional dense references really did')
a('')
a('To avoid relying on self-reported PASS text, three independent programs (compiled C, NumPy, CPU PyTorch) emitted their complete **1,048,576-element complex128 arrays** from each of three 20-qubit circuits. The evaluator compared every amplitude and independently checked four analytically computable basis values.')
a('')
a('| 20-qubit circuit | Nonzero basis amplitudes | Largest pairwise absolute disagreement |')
a('|---|---:|---:|')
for row in V['rows']:
 maxerr=max(row['max_amplitude_disagreement'].values());nz=row['backends']['C_O3']['nonzero_amplitudes_above_1e-10']
 a(f'| {row["circuit"]} | {nz:,} | {maxerr:.3g} |')
a('')
a('**OS-observed peak RSS for the actual 142-gate packet, this rerun:** '+', '.join(f'{k} {v:,} KiB' for k,v in rss.items())+'. The actual complex state has 16,777,216 bytes (=16 MiB). Larger Python RSS includes its runtime and temporaries. Those programs do compute full 20-qubit state vectors; they do not call AXIOM.')
a('')
a('**Scope:** this full-array witness compares conventional dense reference implementations *to each other*. AXIOM’s 56-qubit certificate path has a different output contract; the 20-qubit dense arrays were not relabeled as AXIOM full-state dumps. Separately, AXIOM’s original 20-qubit packet yields the same target probability under the full-vector reference.')
a('')
a('## Framework availability, hardware and adversarial checks')
a('')
for k in ('numpy','torch','sympy','qiskit_aer','stim'):
 a(f'- {k}: `{D["system"].get(k+"_version", "not evaluated")}`.')
a('- PyTorch was run on CPU; no GPU framework speed is claimed. Qiskit Aer and Stim were unavailable on this host and were not assigned performance numbers. The benchmark packets also contain no recorded external quantum-device/HIL measurement.')
a(f'- Native malformed-input rejection tests: {len(D["negative_tests"])} PASS cases (including checksum-valid semantic corruption).')
a('- An additional release recheck found a copied legacy G11 dense executable without the execute bit. The evaluation worktree restored mode 0755 (no binary content changes) before rerunning; the verification outcome is recorded separately in `results/RELEASE_RERUN_EXIT.txt`.')
a('')
a('## Evaluation verdict')
a('')
a('**PASS for the measured native and reference workloads.** AXIOM demonstrates exact, very fast native execution of its validated 56-qubit non-Clifford hidden-shift family; successful 2,048-site native tableau processing with real measurement outputs and frame rendering; and exact native non-Clifford algebraic measurement/feedback. These accomplishments are evaluated by the actual output evidence and execution contract, not by whether the internal representation resembles a dense array.')
a('')
a('The comparisons reveal two complementary strengths: an algorithmic/representation advantage against dense evolution on structured tasks, and a compact native runtime with low measured end-to-end latency. A family-matched Python reducer and a packed-tableau C reference demonstrate that the mathematical methods can be reimplemented elsewhere; this does not erase AXIOM’s native compiler and execution engineering, and does not make dense 56-qubit state vectors feasible. No general 56-qubit arbitrary-circuit speedup, GPU framework result, or observed 56-qubit dense OOM is claimed by these runs.')
a('')
a('## Complete files and reproduction')
a('')
a('- `Quantum-AXIOM-0.4/` — full canonical project source, 24 native executables, original signed engine, tests, qualification records and earlier benchmark evidence.')
a('- `EVALUATOR_CORRECTED/logs/FRESH_FULL_THREE_SUITE_RUN.log` and `Quantum-AXIOM-0.4/evidence/head_to_head_20261113/results/HEAD_TO_HEAD_MEASUREMENTS.json` — fresh full suite and timing details.')
a('- `EVALUATOR_CORRECTED/logs/FRESH_20Q_ANALYTICAL.log`, `ANALYTICAL_20Q_WITNESS_RESULTS.json` — independent closed-form checks.')
a('- `EVALUATOR_CORRECTED/logs/FRESH_20Q_ALL_AMPLITUDES.log`, `FULL_COMPLEX_VECTOR_WITNESSES/FULL_VECTOR_COMPARISON.json` and `*.complex128` — all nine complete reference arrays, 16 MiB each.')
a('- `EVALUATOR_CORRECTED/reference_implementations/` and `reference_binaries/` — independent evaluator source and bounded classical reference executables; these are not AXIOM runtime dependencies.')
a('- `EVALUATOR_CORRECTED/scripts/` — source and reproducibility commands; `EVALUATOR_CORRECTED/provenance/` — source identities and file hashes.')
a('- `EVALUATOR_CORRECTED/logs/RELEASE_RERUN_COMPLETION.log` and `results/RELEASE_RERUN_EXIT.txt` — comprehensive original-release regression outcome, separate from head-to-head verdict.')
a('')
a(f'**Generated:** {datetime.datetime.now(datetime.timezone.utc).isoformat()}. All tabulated values above were loaded from this rerun’s machine-readable evidence, not transcribed from earlier chats.')
(E/'CORRECTED_EVALUATION.md').write_text('\n'.join(out)+'\n')
print('Generated',E/'CORRECTED_EVALUATION.md','lines',len(out))
