# Quantum AXIOM R4.4.1 — exact emitted-packet hidden-shift execution

**2026-11-13 | Native ANF64 ELF | Verified bounded mathematical family | NOT full R2/R3 completion**

## What actually executes

The separate R4.4 checkpoint already contained a native ANF64 emitter of full `AXQP03`
quantum gate packets and a distinct native symbolic phase-Walsh evaluator of compact `AXHS`
source. The two had **not** been connected at 56 qubits: the general exact PATH executor
refused the 168-Hadamard workload (its limit is 20 H). R4.4.1 introduces the
ANF64-authored `native/hidden_shift_bent/packet_executor*.anf` which reads the **actual
emitted gate bytes**, verifies the packet, reconstructs the entire restricted gate
pattern and computes an exact amplitude using the phase-Walsh theorem.

The native execution path is now:

`AXHS source -> ANF64 native axhs_emitter -> AXQP03 (64-byte header + 32-byte gate records + 8-byte target) -> ANF64 native packet_executor -> AXHC certificate`.

The 56-qubit input `AXHS 1 56 123456789 268435455 67108863` produces a packet
with **364 records**, including **168 H**, **56 CZ**, **56 T/TDG**, **52 CCZ** and
**32 X** operations. The structure is 3 complete Hadamard layers, and a phase
oracle with a paired CZ entanglement pattern, not the originally suggested
repeated brickwall CX construction. That originally suggested circuit was not
guaranteed to reveal an arbitrary key; this modified bent-function construction
has an exact success guarantee under its precisely checked eligibility rules.

## Exact mathematics and eligibility

Let N=2m (4<=N<=56), `omega=exp(i*pi/4)` and
`f(x,y)=(-1)^(x·y) omega^g(y)`, with
`g(y)=sum_{i in Tmask} y_i +4 sum_{i in CCZmask} y_i*y_(i+1)*y_(i+2)`.
The primal phase oracle is a product of `CZ(x_i,y_i)`, `T(y_i)` and
`CCZ(y_i,y_(i+1),y_(i+2))`. The shifted oracle uses `X^s D_f X^s`.
The dual has phase `(-1)^(u·v) omega^g(u)`, so its inverse is compiled
from `CZ(u_i,v_i)`, `TDG(u_i)` and matching `CCZ` operations. The circuit is

`H^N (X^s D_f X^s) H^N D_dual^dagger H^N |0^N>`.

By the finite Walsh transform of the bilinear bent pairing, the first two
Hadamard transformations yield `(-1)^(s·z) D_dual(z)` in the Fourier basis.
The independently checked inverse dual cancels this phase, leaving the
linear character `(-1)^(s·z)`. The last Hadamards map that character to
exactly `|s>`. Consequently the requested basis amplitude is exactly 1 if
the query equals s and 0 otherwise. No floating point, dense 2^N vector,
or random sampling is used in this specialized calculation.

The **packet** verifier checks the magic, version, bounds, exact length, target
padding and FNV-1a payload checksum; accepts only ordered H, X, CZ, T, CCZ,
X, H, CZ, TDG, CCZ, H phases with validated operands; independently
reconstructs shift bits from both X conjugations and all T/CCZ masks from
instruction records; requires matching dual masks and complete CZ pairing;
rejects extra, missing, illegal or rearranged gates. The original `AXHS`
text fields are *not passed* to the packet executor.

The family is intentionally bounded. It is not a generic 56-qubit executor,
a tensor network engine, a general amplitude-distribution output, a quantum
error-correction execution, an AXHST11 history trace or device hardware.
The secret is explicit in the generated X-conjugation gate list, so this is
**not a cryptographic secrecy or cryptographic speedup demonstration**.

## Packet output (128-byte little-endian AXHC v2)

| Word | Exact meaning |
|---|---|
| 0 | certificate magic = 3556808840547383361 |
| 1 | N qubits |
| 2 | algebraically recovered output basis shift |
| 3 | primal T mask from gate records |
| 4 | primal CCZ mask from gate records |
| 5 | exact native H record count = 3N |
| 6 | paired CZ count = 2m |
| 7 | T+TDG count = 2popcount(Tmask) |
| 8 | CCZ count = 2popcount(CCZmask) |
| 9 | residual phase terms = 0 (nonzero residual is refused, not reported) |
| 10 | exact amplitude at the **requested target** = 0 or 1 |
| 11 | denominator = 1 |
| 12 | family identifier = 2 (packet-validated lane) |
| 13 | queried target from AXQP03 |
| 14 | FNV-1a64 of words 1–13 (integrity only, not authentication) |
| 15 | reserved zero |

The earlier `AXHS`-input certificate uses family identifier 1 and a different
meaning for word 13; compare words 1..11 only when checking those paths.

## Real verification performed

Command: `sh scripts/r4_4/VERIFY_PACKET_EXECUTION.sh`.

- Rebuilt the native ANF64 emitter twice from the same checked source,
  obtaining byte-identical binaries. The previous checkpoint's older emitter
  binary **differs** from its latest combined source: preserved as historical,
  excluded from canonical runs. Split emitter source was repaired to match that
  original latest combined source byte-for-byte.
- Rebuilt the original symbolic evaluator byte-identically.
- Executed seven labeled emitter -> packet -> theorem runs (4,6,8,30,56 qubits)
  and **27 width-sweep runs**, covering each even N in [4,56].
- Executed the **same 4- and 6-qubit packets** in the separate native generic
  exact PATH engine, obtaining integer amplitude coefficients `(64,0,0,0)`
  and `(512,0,0,0)` with the respective 12/18 Hadamard denominators.
- Executed a native mode-3 different-target query, yielding exact zero.
- Verified matched explicitly supplied dual masks, refused a mismatched
  dual CCZ, and refused **10 checksum-correct corrupted gate packets**.
- Original R4.4 bounded generic native oracle and complete R4.3 regression
  commands passed independently; G11 signature/inventory verified by R4.3.

Supporting logs: `evidence/r4_4/packet_full_verification.log`,
`RECHECK_ORIGINAL_56Q.log`, `RECHECK_R4_3.log`. Timing files include direct
`/usr/bin/time -v` process measurements; 0.00 s precision and 0 KB RSS in
this environment are **not** credible numerical speed or memory claims.
A naive 56-qubit complex128 state vector would need 2^60 bytes (one EiB),
but no measured performance comparison with other structured methods exists.

## Reproduction

From the single `Quantum-AXIOM` root on compatible Linux x86-64:

```sh
sh scripts/r4_4/VERIFY_PACKET_EXECUTION.sh
sh scripts/r4_4/VERIFY_56Q.sh
sh scripts/r4_3/VERIFY_R4_3.sh
printf '%s\n' 'AXHS 1 56 123456789 268435455 67108863' | build/r4_4/axhs_emitter.rebuilt.x86_64 > build/r4_4/demo_56q.axqp
build/r4_4/packet_executor.rebuilt.x86_64 < build/r4_4/demo_56q.axqp > build/r4_4/demo_56q.axhc
od -An -tu8 -w8 -v build/r4_4/demo_56q.axhc
```

No new C, Rust or foreign quantum runtime. A test-only Python script mutates
packet bytes and recomputes FNV; it does **not** evaluate quantum algorithms.
Clifford/tableau remains a separately user-chosen opt-in path.

## Milestone ledger preservation

The prior R4.3 manifest pins `roadmap/MILESTONES.json`. To retain its exact
preexisting checksum and allow historical R4.3 verification to run unchanged,
this release records all additional verified partial slices in the **separate**
`roadmap/MILESTONES_R4_4_1.json` overlay. No older milestone file or signed
engine member has been silently modified.

## Still open (do not mark complete)

General 56-qubit non-Clifford instruction execution, measurements/feedback,
wide quantum-state retention, arbitrary secret-oracle hardness, dynamic
representation selection, tensor/near-Clifford algorithms, independent 56-qubit
arbitrary-circuit oracles, AXHST11 full-width reversible history, native
SDK and Developer Studio, comprehensive G11 extended historical campaign,
qualified cross-platform release and fair general-framework benchmarks.
