# AXIOM QFabric 0.2.1 — native ANF64-Q CPU–vQPU fork

**Controlling handoff.** This is the complete native QISA source, runnable ELF binaries, signed frozen AXIOM 0.4 foundation, and independent evidence. The fork is independent: original source and release signatures were not modified.

## What actually executes

- `qfabric/native/anf_qfabric_compiler.anf` — first-party ANF64-Q compiler, compiled by frozen `anf_stage3.x86_64`.
- `qfabric/native/programs/teleport_cpu_feedforward_qisa.anf` and `teleport_phase_cpu_feedforward_qisa.anf` — source programs using **qh / qt / qcx / qmeas / qx / qz** as native compiled quantum micro-ops, with CPU-side C0/C1 reads from shared memory.
- `qfabric/native/qfabric_runtime.anf` — first-party mmap shared command-ring CPU producer and forked native worker, with RDSEED measurement sampling and native measurement/event output.
- `qfabric/native/exact_gates_qfabric.anf`, `exact_measurement_qfabric.anf` — fork-local adaptations of the signed exact-state source; separate 64-bit C-register masks avoid the previous high-Cbit error.
- `qfabric/native/tableau_adapted.anf` — the **explicitly optional** wide tableau backend.

All first-party quantum execution above runs as **statically linked x86-64 ELF**; no C, C++, Rust, Python, NumPy or interpreter is linked into the compiled quantum programs. The ELF uses Linux system calls (`mmap`, `fork`, `wait4`, `read/write`); this is native user-space CPU–vQPU execution, *not* an independently demonstrated OS-free or external physical QPU path.

## Run the first-party native qualification (no C/Python)

From the `AXIOM-QFabric-0.2.1` root:

```sh
sh qfabric/VERIFY_ALL.sh
```

This rebuilds **nine canonical native ELF exports** using the ANF64-Q toolchain, checks complete quantum amplitudes and measurement records for eight selected teleportation branches against preserved native results, checks a T→Tdg source mutation, tests C37/C63 measurement+conditional corrections, runs six fresh RDSEED circuits, checks fail-closed effect rejection, validates the opt-in 2048-site tableau output, validates SHA-256 pins, and verifies the original G11 Ed25519 signature.

For optional *independent* mathematics reference validation (not a runtime or compilation dependency):

```sh
AXIOM_EXTERNAL_ORACLES=1 sh qfabric/VERIFY_ALL.sh
```

That explicitly opts in to Python-only **offline** math oracles; these are separated from the first-party native machine. It does not turn the native engine into Python or C. The unrelated C/NumPy/PyTorch benchmark references are preserved as historical evidence under `EVALUATOR_CORRECTED/`, not installed QFabric runtimes.

## Source preservation and status

- `Quantum-AXIOM-0.4/`: unchanged original foundation; its signed G11 release verifies.
- `qfabric/native/`: active QFabric ANF64-Q source and fork-local corrections.
- `qfabric/bin/`: nine source-linked native ELF outputs; old duplicate ELF names moved without deletion into `qfabric/provenance/legacy_elf_aliases/`.
- `qfabric/release/logs/`, `qfabric/release/results/`, `qfabric/release/native_qisa/`: retained complete test outputs, source inputs, binary outputs, and hashes.
- `qfabric/tests/`: optional independent external evaluation scripts. These scripts do not execute gates on behalf of QFabric.
- `qfabric/release/manifests/`: exhaustive file identity listing.
- `qfabric/docs/`: architecture and validation contracts.

The signed G11 foundation, baseline R2/R3 engineering scope, old benchmark logs and evidence are retained. Earlier 0.2.0 binaries are preserved as historical copies, not counted as canonical 0.2.1 exports. Rebuilding/checking does not require network access.
