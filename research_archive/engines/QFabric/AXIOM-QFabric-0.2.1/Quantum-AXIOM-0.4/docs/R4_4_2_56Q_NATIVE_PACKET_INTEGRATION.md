# Quantum AXIOM — R4.4.2: 56-qubit native source-to-packet-to-exact result

**Date:** 13 November 2026. **Scope:** exact, theorem-qualified *Maiorana–McFarland phase-Walsh hidden-shift family*, not an arbitrary quantum circuit executor. Entire quantum emitter/executor is AXIOM ANF64 native ELF. Shell test scripts generate source text and inspect outputs; a pre-existing Python script only mutates packet bytes for negative tests and is never a quantum runtime or a circuit simulator.

## Controlling architecture

Read `CONTROLLING_PLANS/00_LATEST_USER_OVERRIDES.md` and all pinned R2/R3/R3.1 planners. Non-Clifford is a central project objective; Clifford/tableau is explicit user opt-in. No C, Rust or other new compiler foundation. Do not change the original G11.1 signed release or represent this bounded result as full R2/R3 release completion. The R4.3 exact PATH engine has a 20-H limit; R4.4.2 does NOT bypass that limit or relabel generic execution as 56-qubit-capable.

## Exact mathematics executed

For n=2m with 4≤n≤56, write the computational basis as (x,y), each m bits. Let ω = exp(iπ/4). The primal diagonal phase oracle is

    F(x,y) = (-1)^(x·y) ω^g(y)
    g(y) = Σ_j t_j*y_j + 4*Σ_j c_j*y_j*y_(j+1)*y_(j+2) (mod 8)

where t is the T mask and c selects adjacent CCZ triples (both independently variable). Each x_i·y_i term corresponds to CZ(x_i,y_i); each t_j corresponds to T(y_j); each c_j to CCZ(y_j,y_(j+1),y_(j+2)). The exact n-bit Walsh transform of F is

    (H^n F H^n)|0^n> = 2^(-m) Σ_(u,v) [(-1)^(u·v) ω^g(u)] |u,v>.

Its unit-modulus dual is F*(u,v)=(-1)^(u·v)ω^g(u). The compiler emits the REAL version-3 AXQP03 instruction stream for

    H^n · X^s · D_F · X^s · H^n · (D_F*)^-1 · H^n |0^n> = |s>.

The operator order above is the physical left-to-right execution order, not conventional rightmost-first matrix multiplication. X^s D_F X^s is the shifted phase oracle, so Fourier translation introduces (-1)^(s·(u,v)). The matching dual removes only F* and the last H^n recovers the single basis outcome s. Every canonical emitted gate is decoded and structurally checked from the AXQP03 packet before this exact finite Fourier/Walsh reduction is applied. Inconsistent inverse T/CCZ/CZ, noncanonical gate stream, invalid operand, width, checksum, trailing instruction or query range is rejected. The algorithm is not enumerating 2^56 amplitudes and does not claim to.

This is a family-specific exact circuit execution proof using compact structure. Because the phase function is specifically restricted, its speed does not establish universal quantum speed superiority. The shift s also appears through X gates in the packet, so **this benchmark does not demonstrate cryptographic secrecy or cryptographic hardness**. The AXHC certificate is not a gate-by-gate AXHST11 reversible journal, and it must never be described as one.

## Native implementation/source connection

- Source emitter: `native/hidden_shift_bent/emitter_input.anf`, `emitter_gates.anf`, `parse_helpers.anf`, `error_message.anf`, `emitter_storage.anf` → `build/r4_4/axhs_emitter.x86_64`.
- Source packet executor: `native/hidden_shift_bent/packet_executor.anf`, `packet_executor_helpers.anf`, `parse_helpers.anf`, `error_message.anf`, `packet_executor_storage.anf` → `build/r4_4/packet_executor.x86_64`.
- Independent original family executor: `bent_engine.anf`, `parse_helpers.anf`, `error_message.anf`, `storage.anf` → `build/r4_4/phase_walsh.x86_64`.
- ANF64 immutable bootstrap used: `engine/native/selfhost/anf_stage3.x86_64`.
- Small-width independent actual generic non-Clifford runner: `build/r4/exact_paths.x86_64`.
- Binary request/response: `AXHS` source; output AXQP03 v3 (64-byte header + 32-byte gate records + 8-byte target; FNV-1a over gate records and target); exact AXHC v2 certificate (128 bytes, queried basis amplitude = integer 0 or 1 over denominator 1).

Old stale canonical R4.4 binaries were moved to `preserved/r4_4_precanonical_binaries/` and replaced in the separate R4.4.2 workspace with the source-rebuilt binaries. The original inputs and prior worktrees are unchanged. `VERIFY_PACKET_EXECUTION.sh` now refuses any canonical binaries that do not byte-match the rebuilt source images.

## Tests actually run

Run from `Quantum-AXIOM`:

    sh scripts/r4_4/VERIFY_FULL_56Q.sh
    sh scripts/r4_3/VERIFY_R4_3.sh

Results recorded in `evidence/r4_4/R4_4_2_FULL_QUALIFICATION.log`, `R4_4_2_MATRIX.log` and `R4_4_2_R4_3_REGRESSION.log`:

1. Source-rebuilt native ANF64 emitter and symbolic packet engine, native source identity and duplicate compiler-image determinism: PASS.
2. Seven previously documented widths/secrets including 56-bit top-order key, plus 27-width sweep from 4..56: PASS.
3. Exact packet read and certificate for **378 independently emitted valid packet queries** from seven varied secrets/masks per even width, two basis targets (correct and different): PASS. These are test inputs, not 378 independent mathematical oracle implementations.
4. **28 comparisons against the separate general exact native amplitude executor** at n=4 and n=6: PASS. These bounded cases independently execute the same gate stream, unlike a redundant symbolic certificate comparison.
5. Checksum-valid malformed packet rejections (10), explicit incorrect dual-phase cancellation, and distinct off-target basis output=0: PASS.
6. R4.3 signed G11 original inventory, R3/R4 compatibility regressions, four ANF64 compiler-generation identity, and 1,787-case three-qubit oracle campaign: PASS on the R4.4.2 copy.

The 30/56-qubit `/usr/bin/time -v` single-execution measurements recorded in `evidence/r4_4/r4_4_2_bench/` reported 0:00.00 elapsed and 0 KiB maximum RSS. Both numbers are below the measurement/reporting resolution in this environment and are **not valid precise timing or memory benchmarks**. No comparative simulator speed test was run here. For reference only, an uncompressed full double-complex-precision 56-qubit state vector would need 2^56×16 bytes = 1,152,921,504,606,846,976 bytes (1 EiB / ~1.15 decimal exabytes); real quantum toolchains can use specialized representations too.

## Next executable milestone (not implemented or claimed)

General non-Clifford multi-output state, measurement, dynamic feedback and reversible history over an AXIOM-native typed/effect-checked IR. A single compact exact family cannot stand in for the multi-representation engine, full language, SDK or Studio. Preserve all 38 R2/R3 milestone gates; the present work is a Q09/P14 partial special-engine slice only.
