# Quantum AXIOM × Vine HyperTP — Native Control R0.2

**Experimental non-OS monitor · First-party compiled cell logic · Read-only QFabric evidence bridge · 16 November 2026**

![Architecture](VISUAL/architecture_r02.svg)

## Contents

The original **Studio Quantum AXIOM R1 + AXTM1** full release (ANF64-Q language, compiler/seed, QISA/QFabric, entropy, QJournal, tests and historical results) is preserved as an untouched archive under `FOUNDATION/`. The original **Vine VM** is also preserved as an untouched archive. This R0.2 contributes a *separate* native VGA control module for the bounded HyperTP boot carrier.

- `HYPERTP/scene.htp`: first-party 8-cell relational source.
- `HYPERTP/hypertp_seed.py`: **build-time only** initial deterministic lowering to assembly. **The compiler is not yet self-hosted in HyperTP.**
- `BOOT/boot16.S` + `BOOT/stage16.S`: freestanding 16-bit x86 native boot and bounded cell execution.
- `CONTROL/monitor16.S`: **native control interface**, 3 views, keyboard and VGA, capsule CRC validator.
- `DATA/`: real stored QFabric journal output and its packed QFCP1 read-only capsule with SHA-256 provenance.
- `VINE_HYPERTP_QFABRIC_NATIVE_CONTROL_READONLY.img`: compiled BIOS floppy image, not ELF.
- `TESTS/`, `EVIDENCE/`: reproducible checks and explicit not-run gates.
- `RELEASE/`: service porting, format, references and acceptance plan.

![Presentation-only monitor preview; not a native screenshot](VISUAL/control_layout_reference.png)

**What passes:** bounded native code generation; independent native binary reproduction; read-only QFabric receipt extraction and 24/24 single-bit corruptions rejected; native CRC16 integrity code present. **What is not proven:** actual QEMU boot, actual GUI rendering on machine, full live QFabric quantum execution in the booted guest, HyperTP self-hosting, or physical hardware startup. The existing native QFabric ELF lane remains preserved, but it still requires Linux for its current service layer. This new bridge shows saved QJournal results, not live quantum measurements.

## Build and static validation (offline, no guest run)

```sh
python3 HYPERTP/build_native_control.py
python3 TESTS/verify_control.py
python3 TESTS/verify.py
```

**Only inside an additional disposable host sandbox with no host devices/network:** `TESTS/safe_emulator.sh` can run QEMU TCG (not present in the build environment; not executed). Do not write the image to real hardware or physical disks.

## Controls, isolation and release gates

Use `1` live HyperTP cells, `2` read-only QFabric result bits, `3` guest device policy, Space to pause, `r` restart, Escape halt. See `RELEASE/README_ARCHITECTURE.md`, `RELEASE/PORTING_CONTRACT.md`, `RELEASE/QFCP_FORMAT.md`, `RELEASE/NEXT_RELEASE_GATES.md`, and `RELEASE/RESEARCH_REFERENCES.md`.

**Packaging:** the full release ZIP contains the unchanged canonical Studio archive. For public Git repositories use the smaller source-only ZIP, because the canonical foundation archive is large and may exceed hosting limits; reference the separately distributed complete volume by its recorded SHA-256.
