# Quantum AXIOM R4.5.1 — Native vertical execution, reproducibility and honest scope

**13 Nov 2026. Based on the preserved R2/R3/R4.4.3 sources.** All original G11 engine contents, controlling plans, signatures and older source trees are preserved in the handoff. The overlay does not close the 38-milestone roadmap.

## 1. New native source→general non-Clifford state execution

ANF64 implementation only. `native/apps/state/source_compiler.anf` and `source_data.anf` compile human-authored `AXQIR 2 STATE <nqubits> <ncbits>` with 32-byte records into a 64-byte-header AXQM05 packet. Program lines are `<OP> <q0> <q1_or_cbit> <q2_or_replay_outcome>` and must finish with `END`; zero is mandatory in unused slots. The internal semantic validator rejects unsupported opcodes, invalid aliases and operands, invalid cbit indices, and more than 12 unconditional H operations. The native `exact_state.anf` engine independently validates/checksums the packet before execution.

The exact multi-output state uses `Z[omega]`, `omega = exp(i pi/4)`, with a common denominator `(sqrt(2))^H`, stored as four signed 64-bit coefficients per basis state. `H, S, SDG, CX, X, Y, Z, T, TDG, CZ, SWAP, CCZ, CCX` are implemented. `MEASURE, RESET` choose an explicit replay outcome 0 or 1. `IF1X, IF0X, IF1T, IF0T, IF1TDG, IF0TDG, IF1H, IF0H, IF1Z, IF0Z` execute real conditional gates based on the actual selected measurement path. Event records preserve unnormalized exact Born-weight numerators `(A+B*sqrt(2))/2^H`, both before and after each projection. A zero-probability selected branch is refused. The output payload and packet each include FNV-1a integrity checks (not cryptographic authentication).

**Boundaries:** 1–8 qubits, up to 12 executed H operations, up to 1024 instructions, up to 8 classical bits, 64-bit signed coefficients with no formal all-input overflow proof, explicit deterministic branch selection, *unnormalized* postselected final state. This is a genuine bounded full-state non-Clifford executor, not the earlier 56q symbolic hidden-shift engine, not automatic Born-sampled multi-shot execution, and not arbitrary 2048q multi-output execution. No external-language runtime or C11 engine introduced. Static native executables are built from ANF64.

## 2. SpinLiquid — two connected native readout modes

`SPIN 1 0` emits 24,896 gate records and yields 512 native tableau measurement events; `SPIN 2 0` emits 26,432 records and yields 2,048 events on a 2048-site, 64x32 register. Both flows are: ANF64 spin emitter → explicit **opt-in** ANF64 tableau executor → real measurement events → ANF64 native P6 RGB renderer (1920x1080). Mode 1 and Mode 2 now both work. Event-step sequence, site mapping, mode-specific lengths, outcomes, denominators and native output metadata are validated before plotting; malformed and truncated events are refused. PPM frames are the native output; PNG copies were made only for preview. This tests a bounded Clifford-angle tri-axis spin-bond circuit, **not** a solved Kitaev Hamiltonian, validated anyon statistics or a ground-state spin-liquid phase. Gold is a fixed 7x8 query selection border, not proof of localized topological anyons. No verified `/dev/fb0` is available; no native framebuffer interactive mode, WASD, physical entropy injection, ancilla decoder/healing, dynamically moving patch or 56q impurity-to-tableau state handoff has been completed. The depicted sites are actual measured or unmeasured **tableau records**, not a physically observed crystal.

Measured cold-run figures from this container (not industry comparison): mode 1 tableau ~0.53s wall / 2816KiB max RSS; mode 2 ~0.70s / 2816KiB. Separate native emitter and renderer timings in `QUALIFICATION/SPIN*_TIME.log`.

## 3. Resonance — native integer arithmetic + real QVU trace handoff

`RESONANCE 1 n y max_den` returns the last continued-fraction convergent within `max_den` for supplied `y/2^n` (a **period candidate**, not an inferred exact physical or cryptographic period). `RESONANCE 2 n k 0` returns exact order `2^n / gcd(k mod 2^n,2^n)` for a classical cyclic shift; it does not run a 2048q QFT. `1<=n<=52`, `1<=max_den<=2^32` for mode 1. Native 64-bit restoring division and continued fractions, output 64-byte AXRS05 with FNV-1a.

New ANF64 `qvu_trace.x86_64` independently parses a real QVU1 `--trace` text stream following `PHASE n max_den`. It refuses duplicate or incomplete measurement bits, inconsistent qubit/cbit, non-0/1 outcomes, non-native source tags, native QVU refusal, inconsistent QVU_FINAL register widths and invalid source fields. On a real recorded **two-qubit** QVU1 run with replay entropy, measurement bits were q0=1 and q1=0; native bridge produced `y=1` then exact CF candidate `1/4`, denominator=4. The emitted 64-byte record is byte-identical to the standalone native solver given those actual measured bits. This is a real connected **small** measurement→arithmetic path, not proof of a 20-qubit inverse QFT or a generic 2048-qubit spectral algorithm. The trace is text and not cryptographically authenticated; pipe from the native executable to preserve provenance.

## 4. Evidence and qualification

Top-level `RUN_ALL_QUALIFICATION.sh` fresh-rebuilds ANF64 source and exercises the real binaries, then reruns the original R4.3 and R4.4.3 suites and original G11 signature. It contains no C/Rust compiler new core. Python programs under `QUALIFICATION/verify_*` are independent test supervisors / mathematics oracles; **never** production quantum backends. The entire original signed engine directory and full pinned planner subtree were independently diffed as byte-identical to the R4.4.3 handoff.

- 94 native STATE acceptance programs, 12 rejection cases; all 25 supported opcodes exercised; 64 randomized *algebraic identity* circuits; 3312 output-state coefficient tuples and 18 exact measurement events audited; exact non-Clifford H-T-H Born weights checked.
- 312 native cyclic-shift orders + 344 native continued-fraction cases and 8 malformed-input refusals.
- 2 real 2048-site modes with 2,560 native measurement events, 10 pixel mappings, 10 malformed-event refusals and 5 emitter-input refusals.
- Native trace→period verified and 11 malformed trace inputs refused.
- 4 independent ANF64 compiler generations emit byte-identical new compiler and bounded general-state executables.
- Preserved R4.3 1787 exact-native oracle cases and R4.4.3 378 56q specialized packet executions, 28 independent small exact-runner crosschecks; both regression suites freshly rerun and passed.

## 5. Open requirements — deliberately not misrepresented as passes

**General execution:** arbitrary large non-Clifford multi-output state and automatic stochastic Born sampling with audited entropy; validated theorem-selected non-Clifford mixed representations, normalized post-measurement state migrations and full reversible gate histories; native broad high-level language with actual typed modules and complete self-hosting.

**SpinLiquid:** Kitaev honeycomb bond geometry/Hamiltonian parameterization, independently verified spectrum/ground-state observables, topological plaquette operators, a genuine syndrome decoder with injected-fault correction, 56q non-Clifford defect probe connected to true patch state, native framebuffer+keyboard interactive Studio (no `/dev/fb0` device available here), GPU/CPU optimization qualification, visual validation.

**Resonance:** actual correctly scheduled inverse QFT with validated controlled rotations and readout for 20 qubits, generalized periodic-signal input, real 2048q supported spectral interference, a defensible link from measured phase to a verified order/period, precision/error and harmonic-spectrum accounting, integrated UI.

**Original R2/R3 wider roadmap:** P00–P19 and Q00–Q17, Fortran/Ada/Pascal/Forth SDK, QEC, formal passes, native ABI, QIR/OpenQASM integration, scientific kernels, Studio, device research, full reproducible release gates all remain controlling and generally incomplete. Clifford/stabilizer is NEVER default; the SpinLiquid demo explicitly selects this opt-in machine.

## 6. Fresh extraction commands

From the archive root: `sh RUN_ALL_QUALIFICATION.sh`. Examine `QUALIFICATION/FRESH_*` logs, `STATE_NATIVE_ANALYTICAL_TESTS.json`, `RESONANCE_ARITHMETIC_RESULTS.json`, `SPIN_NATIVE_QUALIFICATION.json`, `QVU_TRACE_INTEGRATION_RESULT.json`, actual `.axqm/.axqo/.axqs/.axrs` packets, 1920x1080 PPM/PNG outputs, and the archived source/plan inventories. This is evidence of the stated bounded functions, not a substitute for missing research proofs.
