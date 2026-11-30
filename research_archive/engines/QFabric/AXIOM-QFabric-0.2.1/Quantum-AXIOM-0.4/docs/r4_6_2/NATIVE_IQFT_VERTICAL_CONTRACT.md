# Quantum AXIOM R4.6.2 — native 20-qubit general-state IQFT

**Scope:** extensions to the existing ANF64 native machines. The original signed G11/QVU1 executables and source are unchanged. The R2/R3 plan remains controlling; Clifford remains user-opt-in only. No C, Rust, or third-party quantum runtime was introduced into the implemented product.

## Two independently authored ANF64-native IQFT implementations

1. `native/apps/resonance/fine_iqft/iqft_binary_main.anf`: accepts a **supplied complex Q30 state vector** using a canonical binary input. Runs an actual native SWAP/H/controlled-fine-phase IQFT gate decomposition. `iqft_math.anf`, `iqft_gates.anf`, and `iqft_storage.anf` are reused unmodified.
2. `native/apps/resonance/iqft_fft/iqft_core.anf`: separately recovered ANF64 radix-2 Cooley–Tukey/butterfly IQFT. `iqft_emitter.anf` is a native packet emitter. Its original independently rebuilt binary is SHA256-identical to the preserved alternate R4.6.1 development checkpoint.

Both are native Linux x86-64 ELF executables built by the signed-engine ANF64 compiler. They allocate their amplitude arrays with Linux `mmap` and perform the complex operations in native code. All rotations are approximated with Q30 numbers; neither claims exact transcendental arithmetic.

## Gate IQFT binary packet (`AXIBIN1` v1)

- Input: 32-byte little-endian header as four `u64` words: magic `0x00314e4942495841` (ASCII `AXIBIN1\0`), version 1, width 1..20, FNV-1a64 of payload; exactly `16*2^width` further bytes; each amplitude is signed little-endian `i64 real_Q30, i64 imag_Q30`.
- Input checks: complete header/payload; reject trailing bytes; correct checksum; dimension bounds; each amplitude component within ±2^30; complete squared norm within ±1/1024 of Q60 unity. FNV is an accidental-corruption checksum, not an authentication mechanism.
- Output: 48-byte header: ASCII `AXIOUT1\0` magic, version, width, input payload hash, output payload hash, final Q60 norm; followed by the **entire evolved state**, `16*2^width` bytes. No source-program-specified answer is written into the output header.
- Input can be entangled/complex, not just a Fourier eigenphase basis or period fixture. The pre-existing `IQFT width y` and `IQFTS width y` source modes remain available and unchanged.

## FFT IQFT packet (`AXIQFT06` v1)

The preserved parallel ANF64 module accepts its own 64-byte sealed header and supports basis, comb, Fourier-phase and externally supplied arbitrary complex state modes, with optional full 16-byte-per-amplitude output. It emits a 96-byte `AXIQO06` result header before any requested full state. This is a distinct, documented ABI, **not** silently substituted for AXIBIN1.

## Independent empirical acceptance

- Gate-level arbitrary input: 62 small complex-state DFT oracles, 3 explicit 20q complex-state oracles, 12 invalid-input refusals = 77 acceptance cases; plus 11 intermediate-width (9..19) checks. The earlier 169 fixed-source IQFT and seven native CF/period bridge tests remain separate.
- Gate-vs-butterfly native output: 13 complete complex-state comparisons (including 20q), 7 source-emitter/FFT runs, 4 malformed packet refusals. At 20q the full state differed by at most 7 Q30 units (measured, not stipulated); full width 2^20 = 1,048,576 complex amplitudes.
- Original SpinLiquid two-round 3,072-site ancilla/2048-data, 1024-plaquette protocol: 8 native runs, 16,384 actual measurement events, exact two-defect syndrome agreement with an independent Pauli incidence checker. This is an exact tableau stabilizer experiment, not proof of a Kitaev ground state or non-Abelian anyon braiding.
- The original R4.5.1/G11/R4.3/R4.4 inherited qualification passes again from this merged copy; original signed G11 inventory remains verified.

## What is not claimed

This specific native IQFT is a finite-precision dense transform, **not** a 2,048-qubit dense IQFT, a physical quantum device, or a universal speedup claim. The peak-bin and native continued-fraction bridge describe a computed period candidate, not automatic period success for arbitrary signals. The broader 38-milestone R2/R3 full language/SDK/Studio/physical science scope remains open.

## Reproduction

`cd WORK/Quantum-AXIOM && sh scripts/r4_6_2/BUILD_NATIVE_IQFT.sh`

`sh WORK/Quantum-AXIOM/scripts/r4_6_2/VERIFY_ALL.sh`

The Python qualification programs are independent **test orchestration/analytical oracles only**. They are not compiled into, linked to, or invoked by any quantum-native executable.
