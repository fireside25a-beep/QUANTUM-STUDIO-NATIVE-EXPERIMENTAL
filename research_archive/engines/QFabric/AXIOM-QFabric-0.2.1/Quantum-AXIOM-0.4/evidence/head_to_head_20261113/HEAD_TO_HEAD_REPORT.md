# Quantum AXIOM 0.4.0 — three-suite head-to-head evaluation

**Status:** PASS_WITH_EXPLICIT_UNAVAILABLE_BASELINES  
**Recorded date:** 2026-11-13T15:20:54.778464+00:00  
**Preservation:** All 1,331 original release files byte-identical; addendum only (`results/ORIGINAL_RELEASE_IDENTITY.json`).

## Executive findings

- The **original ANF64-generated 56-qubit, 364-gate AXQP03 packet** was verified byte-for-byte against the shipped source packet and executed in the native theorem-qualified engine. **Median spawn-to-complete-output = 0.385 ms (70 runs)**. Its output is an exact supported-family certificate, not a generic full state vector or gate-by-gate AXHST11 journal.
- A **C -O3 dense complex128 reference executes identical emitted gate packets** up to 24 qubits; at 24 qubits: **3,399.0 ms elapsed**, **3,370.2 ms compute**, **256 MiB** minimum vector. It exactly recovered the selected basis outcome within declared double-precision tolerances. The 56-qubit full-vector requirement is **1 EiB = 1,152,921,504,606,846,976 bytes**; this is a mathematical allocation lower bound, not an observed OOM.
- An **independent Python theorem-family reference** checked the actual 364-gate packet and computed the same exact 56-qubit answer. Its in-process family checker took **0.0897 ms** and its median interpreter spawn-to-output took **661.5 ms**, demonstrating that efficient classical mathematical representations are not unique to AXIOM.
- The independent C symplectic tableau executes **exactly the same 24,896 AXQS02 instructions** and reproduces all 512 measurement records, full tableau digest and the 1920×1080 PPM output **byte for byte**. Native tableau median **558.0 ms**, C -O0 **628.6 ms**, C -O3 -march=native **285.0 ms**. **Optimized C is faster in this controlled comparison.**
- AXQM05 native cyclotomic measurement/feedback outputs match independent **exact SymPy complex coefficients** for both H–T–H branches and one CCZ-plus-feedback case, while C double arithmetic agrees numerically within 1e-12. Zero binary floating-point roundoff in the native exact mode is a property of its integer cyclotomic ring for these bounded tests, **not** proof of zero error for arbitrary programs or universal performance superiority.

## Machine and measurement protocol

Architecture:                            x86_64
  CPU(s):                                  5
  Model name:                              AMD EPYC 9V74 80-Core Processor
  Flags:                                   fpu vme de pse tsc msr pae mce cx8 apic sep mtrr pge mca cmov pat pse36 clflush mmx fxsr sse sse2 ht syscall nx mmxext fxsr_opt pdpe1gb rdtscp lm constant_tsc rep_good nopl xtopology nonstop_tsc cpuid extd_apicid tsc_known_freq pni pclmulqdq ssse3 fma cx16 pcid sse4_1 sse4_2 x2apic movbe popcnt tsc_deadline_timer aes xsave avx f16c rdrand hypervisor lahf_lm cmp_legacy cr8_legacy abm sse4a misalignsse 3dnowprefetch osvw topoext cpuid_fault vmmcall fsgsbase tsc_adjust bmi1 avx2 smep bmi2 erms invpcid avx512f avx512dq rdseed adx smap avx512ifma clflushopt clwb avx512cd sha_ni avx512bw avx512vl xsaveopt xsavec xgetbv1 xsaves avx512_bf16 clzero xsaveerptr arat npt nrip_save tsc_scale vmcb_clean flushbyasid pausefilter pfthreshold v_vmsave_vmload avx512vbmi umip avx512_vbmi2 gfni vaes vpclmulqdq avx512_vnni avx512_bitalg avx512_vpopcntdq rdpid fsrm arch_capabilities

- Host: Linux x86-64, five visible CPUs; 5.8 GiB physical RAM, no swap. Compiler: GCC `-O0` and `-O3 -march=native` **comparison baselines only**. Python packages: NumPy 2.3.5; PyTorch 2.10.0+cpu CPU; SymPy 1.14.0.
- **Process-spawn latency** uses host monotonic `perf_counter_ns` around complete process creation, input transfer and output collection; each executable is a new process but OS page cache is not purged. Therefore this is **fresh-process** latency, not a cold-disk or cold-cache benchmark.
- **In-process execution** is reported only for references instrumented internally (C, NumPy, PyTorch, SymPy); AXIOM has no equivalent internal timer here. Do **not** directly compare native spawn time to C/SymPy in-process time as a pure compute-speed measurement.
- All comparisons check successful exits and correct results; source packets are fixed and saved. Benchmarks were not pinned to dedicated CPU cores, so treat short per-process timings as environment-specific.

## Suite 1 — full AXQP03 gate equivalence (native vs dense)

The original 56-qubit benchmark is **364 gates**. Smaller registered programs come from the same native emitter family, but gate counts differ with width; every compared backend at a given width consumes the same packet. Dense C C11 is solely an independent **reference implementation**, never part of AXIOM's native source.

| Qubits | AXIOM native spawn+output (ms) | Identical-packet dense C -O3 spawn+output (ms) | Required complex128 vector |
|---:|---:|---:|---:|
| 4 | 0.374 | 0.812 | 0 MiB |
| 8 | 0.360 | 0.968 | 0 MiB |
| 12 | 0.430 | 1.174 | 0 MiB |
| 16 | 0.473 | 5.430 | 1 MiB |
| 20 | 0.487 | 118.593 | 16 MiB |
| 24 | 0.340 | 3,398.966 | 256 MiB |
| 30 | 0.429 | — | 16,384 MiB |
| 56 | 0.385 | — | 1,099,511,627,776 MiB |

Python NumPy/PyTorch dense baselines also pass numerical equivalence at tested small widths. Their per-width execution times are in `results/HEAD_TO_HEAD_MEASUREMENTS.json`; NumPy/PyTorch run in a **single persistent batch per library** to avoid conflating repeated import overhead with scaling. The native-family backend uses symbolic structure; the dense baselines allocate the whole vector. For n=28, 30 and 56, dense allocation was deliberately **not attempted**, rather than triggering unsafe host-wide out-of-memory failures.

**A stronger apples-to-apples algorithm comparison** is the Python theorem reference: it independently checks canonical phase oracles and the complete gate stream without allocating 2^n amplitudes. It is eligible only for the verified hidden-shift family. Its successful 56-qubit result limits any claim that this workload demonstrates universal quantum advantage.

## Suite 2 — exact 2,048-site replay and native render

The C baseline is a **real separate Aaronson–Gottesman tableau** with exact H, S, Sdg and CX, complete pivot/row multiplication and native replay coins. It does not substitute a repeating CX loop or predetermined outcomes for the actual AXIOM instructions.

| Work | Native AXIOM median spawn+output | C -O0 median | C -O3 median |
|---|---:|---:|---:|
| 24,896 gates + 512 Z measurements | 558.00 ms | 628.60 ms | 284.97 ms |
| 1920×1080 PPM frame from exact measurement records | 21.32 ms | 9.29 ms | 7.62 ms |

**Identical outputs:** tableau SHA-256 `33c66b9fd60f6217d9de855cc0db3fd9ef8f8ac638f8c765198cd4252369532f`; full rendered frame SHA-256 `d54ee21ec6be104eebbc25a4907d7ae64d30d874c479821ac3ced782ff0bcb84`. The C implementation uses file I/O whereas AXIOM uses stdin/stdout streams, and this may affect full process timings; the verified numerical output is nevertheless identical.

Native `/usr/bin/time` reports about **2,816 KiB max RSS** for the tableau process; optimized C tableau was independently observed at **3,456 KiB** for the same packet. Reported 0 KiB RSS for the extremely short native 56-qubit process is a **measurement-resolution artifact**, not a claim of zero memory usage.

## Suite 3 — AXQM05 exact measurement and feedback

| Actual AXQM05 program | Native executor spawn+output | C float64 spawn+output | SymPy exact spawn+output | Exact branch probability |
|---|---:|---:|---:|---|
| H–T–H measure 0 | 0.231 ms | 0.819 ms | 1,084.4 ms | `sqrt(2)/4 + 1/2` |
| H–T–H measure 1 + IF1X | 0.170 ms | 0.788 ms | 1,201.4 ms | `1/2 - sqrt(2)/4` |
| 3-qubit CCZ, T, MEASURE + IF1X | 0.181 ms | 1.031 ms | 995.1 ms | `1/2` |

The independent SymPy oracle reconstructs **the full post-branch cyclotomic state** from the exact packet and matches each native `(a,b,c,d)/sqrt(2)^H` coefficient exactly, not merely the final probability. C float64 separately executes the same opcodes and conditional branch. Exact SymPy and native agree on branch probability `(2 ± sqrt(2))/4` for H–T–H.

A **supplementary** C float64 stress test computes 10,000 copies of H–T–H. Algebraically `(H T H)^10000 = I`. Its recorded roundoff drift is in `results/FLOAT_DRIFT_10K.json`. This test is **not** counted as an AXIOM/native-vs-C speed race because AXQM05 was not run for 10,000 rounds.

## Refusals and missing framework results

- Tampered 56q packet FNV checksum: native **exit 65, zero output bytes**.
- Checksum-valid noncanonical T→S mutation: native **exit 65, zero output bytes**.
- Tampered SpinLiquid packet: native **exit 74, zero output bytes**.
- Qiskit Aer and Stim are **not installed** in this environment; there are **no actual Aer/Stim execution measurements**, no manufactured Stim rejection screenshot and no invented OOM crashes. PyTorch tests use the available CPU build, not a GPU.
- `perf` counters are unavailable on this host; none were invented. The 56-qubit certificate is family-specific, and the SpinLiquid program is a fixed-angle stabilizer experiment, not a validated physical Kitaev ground-state solver.

## Reproduction and provenance

From the extracted release directory, execute:

```bash
./RUN_HEAD_TO_HEAD.sh
```

The benchmark harness builds its *comparison-only* GCC binaries and saves all inputs, results, logs and intermediate references in `evidence/head_to_head_20261113/`. It does not modify `native/`, `engine/`, `bin/`, `tests/` or the original release checksum pins. Before these additions, all **1,331** original files were independently compared byte-for-byte against the signed source release ZIP; **zero differences**.

**Release claim:** Verified software execution of supported circuit families and independent reference equivalence on this host. **Not claimed:** universal quantum speedup, physically coherent 56-qubit hardware, performance wins against unavailable frameworks, or unbounded exact simulation of arbitrary 56-qubit circuits.
