# Studio Quantum AXIOM · HyperTP native monitor R0.2

## Intended machine stack

1. **Quantum language + compiler/seed** — the existing first-party ANF64/ANF64-Q compiler and original G11/Quantum AXIOM foundation remain byte-identical in `FOUNDATION/STUDIO_QUANTUM_AXIOM_R1_AXTM1_NATIVE_UPDATED_FULL_20261116.zip`.
2. **Quantum execution** — existing QISA, QFabric, QEntropy, QMem, QJournal and AXTM1 lanes are preserved. Their **current** Linux-hosted ELF execution is retained, not quietly replaced.
3. **Vine HyperTP** — separate first-party relational cell language, bounded static compile to CPU instructions, raw floppy image and dedicated runtime stage.
4. **Native non-OS control module** — keyboard + VGA monitor, three pages, read-only QFabric journal capsule verified by native CRC16. No X11, SDL, JS, browser, libc or Linux runtime inside the boot image.

## What is now connected

QFabric historical journal → validated source QSTUDIO QJ1 → fixed read-only QFCP1 capsule → guest boot memory → native CRC16 verification → VGA measurement page. The cell graph is independently executed by native 16-bit instructions while the monitor can display its last result and guest controls.

**Quantum gates are not executed through HyperTP in this version.** A saved QJournal report is not evidence that a QISA program has run within the BIOS image. Before a full bare-metal release, the QISA runtime's Linux services must be replaced and a real 64-bit guest code handoff proven.

## Native keys (guest only)

`1` = live HyperTP cell result. `2` = imported QFabric saved QJournal bits. `3` = machine access policy. Space = pause/resume frames; `r` = restart 96-wave run; Escape = halt. This is a bounded monitor, **not another operating system**.

See `RELEASE/PORTING_CONTRACT.md`, `RELEASE/QFCP_FORMAT.md`, `RELEASE/NEXT_RELEASE_GATES.md`, `EVIDENCE/*`.
