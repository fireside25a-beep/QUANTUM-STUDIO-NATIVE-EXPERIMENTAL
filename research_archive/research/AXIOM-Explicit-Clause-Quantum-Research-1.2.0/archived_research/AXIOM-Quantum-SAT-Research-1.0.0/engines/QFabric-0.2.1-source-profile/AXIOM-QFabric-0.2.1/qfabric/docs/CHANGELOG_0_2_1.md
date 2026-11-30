# QFabric 0.2.1 — actual source changes from QFabric 0.2.0

**Native source fixes, not a replacement C/Python runtime:**

1. Original CPU-feedforward test used `imm` and `call qsubmit` for each gate; added two reusable ANF64-Q source programs that use `qh`, `qt`, `qcx`, `qmeas`, `qx`, `qz` with CPU-side shared-memory classical feedforward.
2. Corrected C0..C63 exact-state native classical mask handling with a new fork-local `qfabric_classical_masks` 64 × u64 array and explicit native worker initialization. Legacy eight qubit masks stay in the preserved original source. Native tests confirm C37 and C63 conditional-X actually change basis coefficients, not just event text.
3. Corrected `qif0` compiler source mapping for T/Tdg/H: offset adjustment for interleaved if1/if0 opcodes; all 20 independent C37 conditional cases now pass with eight full amplitudes compared per result.
4. Added native-only first-party verifier (`qfabric/VERIFY_NATIVE_ONLY.sh` and `qfabric/VERIFY_NATIVE_QISA_ONLY.sh`). The default `qfabric/VERIFY_ALL.sh` executes no C/Python quantum arithmetic or verifier.
5. Kept the offline independent exact amplitude reference evaluators as an explicitly optional opt-in via `AXIOM_EXTERNAL_ORACLES=1` for scientific validation, not as native engine dependencies.
6. Archived two historical duplicate ELF names under `qfabric/provenance/legacy_elf_aliases/`; nine canonical native ELF exports are rebuilt from first-party ANF64 and pinned in `qfabric/release/BINARY_IDENTITIES.sha256`.
7. Reran the signed G11 baseline and source pins. All existing 1,506 original foundation/evaluator files remain pinned unchanged.

**Accepted recheck:** eight selected branches with byte-identical native exact-state result, six fresh RDSEED paths, changed-source T/Tdg, unmeasured-bit refusal, C37 and C63 real conditional corrections, optional 2048-site tableau output, independent 36 core tests, 21 tableau comparisons + two refusals, 40 CPU feedforward runs + four refusals, 20 conditional matrix cases, signed engine verification, and executable hash identities.

**Execution environment:** Compiled output is standalone static x86-64 ELF with Linux system calls used by shared mmap/fork/wait. This does not prove external physical-qubit operation or an OS-independent bare-metal runtime.
