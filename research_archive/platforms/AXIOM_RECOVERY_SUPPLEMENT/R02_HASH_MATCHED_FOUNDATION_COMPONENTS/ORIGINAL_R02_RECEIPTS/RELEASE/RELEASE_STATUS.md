# Studio Quantum AXIOM / Vine HyperTP R0.2 — release status

Compiled bytes: boot sector 512; stage2 native machine code 1455; read-only QFabric QFCP1 capsule 24; image 1,474,560.

- HyperTP independent source/native graph checks: **31 PASS / 0 FAIL**.
- Native capsule/host-effect static controls: **42 PASS / 0 FAIL**.
- Independent native disassembly: boot BIOS interrupts ['13', '10']; stage BIOS interrupts ['10', '10', '16', '16', '10', '10']; no guest Linux syscalls identified in this bounded compiled source.
- Actual QEMU boot/screen: **NOT RUN** (emulator not installed). This is not an executed guest runtime release claim.
- Full QFabric bare-metal QISA execution: **NOT IMPLEMENTED**. Existing Linux-hosted native ELF engine is retained bit-identically inside the full release foundation.
- Hardware entropy in this boot image: **NOT IMPLEMENTED** (preserved in original native QFabric lane).
- No real hardware writes, original archive modifications, user repository changes or external publication were performed.

`SHA256SUMS.txt` pins the contents; the source-only edition intentionally excludes the full canonical ZIP to keep public Git-friendly size. The complete edition bundles it as an unchanged binary archive.
