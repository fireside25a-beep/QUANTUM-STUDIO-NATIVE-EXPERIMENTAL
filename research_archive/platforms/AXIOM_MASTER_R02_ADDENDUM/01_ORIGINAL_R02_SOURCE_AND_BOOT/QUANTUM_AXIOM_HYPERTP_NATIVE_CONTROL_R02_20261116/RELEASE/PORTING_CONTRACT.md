# QFabric → HyperTP — Native service replacement contract

Inspected source: `qfabric/native/qfabric_runtime.anf`, inside the pinned canonical Studio foundation. The current program is native ANF64-Q code but its service ABI is **Linux**, as witnessed directly by `imm 0 9; syscall` and `imm 0 57; syscall` etc. This is not a criticism of the quantum math representation; it identifies the boot/OS contract that must be replaced.

| Present ANF64-Q behavior | Required first-party freestanding HyperTP service | Gate for acceptance |
|---|---|---|
| `mmap` syscall 9, 32KiB shared ring | Bounded, owner-tagged QRegion, aligned producer/consumer words | Zero OS calls; overflow/refusal tests |
| `fork` syscall 57, worker/producer | QWave CPU worker via explicit native dispatch | Same QISA order and feedback; no lost commands |
| `sched_yield` syscall 24 | Bounded HyperTP scheduler yield | Fairness and halt/timeout proof |
| `wait4` syscall 61 | Epoch acknowledgment and worker completion | Anti-replay and process-free protocol |
| `write` syscall 1 for QFR | QJournal ring and QDisplay immutable snapshot | Exact byte identity of measured QFR |
| `exit` syscall 60 | QHalt service; no Linux process | No write to host devices / boot media |
| `RDSEED` CPUID-gated measurement | CPU feature probe + bounded entropy acquisition (no RNG substitution) | Physical CPU witness, retry/failure path |
| `RDTSC` elapsed timing | Native serialized clock receipt, calibrated separately | Separates guest compute from firmware/boot overhead |

**Not implemented by R0.2:** these replacement services, 64-bit protected CPU bootstrap, QFabric native gate transfer, secure boot or active QISA in the monitor. The working boundary today is read-only QJournal receipt transport, not a live quantum executor. Do not label future intentions as passing tests.

## Exit criteria before 'bare-metal QFabric' claim

1. Rebuild actual ANF64-Q source to freestanding target using first-party toolchain while preserving semantics (no mechanical ELF header truncation).
2. Entrypoint and 64-bit handoff proven in isolated emulator (not host direct execution).
3. Freestanding QFabric executes a **fresh** QISA circuit not embedded as a stored receipt, generates fresh QFR and QJournal, and passes independent witnesses.
4. HyperTP validates and reads results through explicit capability contract and only then exposes them to the monitor.
5. All failures, corrupted program cases, unauthorized device accesses, and loss-of-entropy cases fail closed; independent device security review prior to hardware.
