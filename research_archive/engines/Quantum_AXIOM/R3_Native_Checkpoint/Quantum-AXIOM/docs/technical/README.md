# Technical dossier

This dossier is generated around the sealed G11 engine. It explains the source, the machine contracts, and the executed evidence. It does not change the signed engine.

| Item | Purpose |
|---|---|
| [Technical paper](AXIOM_TECHNICAL_PAPER.pdf) · [LaTeX source](AXIOM_TECHNICAL_PAPER.tex) | Printable architecture and evaluation with explicit scope |
| [Architecture](figures/01_source_machine_isometric.svg) | Source to compiler to machine and journal relationships |
| [Guest ownership](figures/02_guest_frames_isometric.svg) | Sixteen tested guest levels sharing one digital stabilizer bank |
| [Seed history](figures/03_seed_history_braid.svg) | Twelve recorded generations linked by seed identities |
| [Acceptance](figures/04_acceptance_evidence.svg) | Executed counts with separate unit labels |
| [3D model](model/axiom_architecture.gltf) | Self-contained glTF architecture nodes with source paths in metadata |
| [Figure provenance](FIGURE_PROVENANCE.json) | Source and evidence SHA-256 values used to generate the views |
| [Command reference](COMMAND_REFERENCE.md) | Commands, inputs, outputs and failure handling |
| [Reproducibility](REPRODUCIBILITY.md) | Detached build, verification and artifact checks |
| [Qualification matrix](RELEASE_QUALITY_MATRIX.md) | Verified properties and boundaries |

The visual depth and 3D coordinates are editorial. They represent neither physical qubit positions nor measured spatial hardware. The SVGs, glTF model and figure provenance regenerate from `python3 -B tooling/build_technical_figures.py` in the project root. The builder checks source anchors, evidence statuses and seed links before drawing. The PDF embeds rendered figures; the LaTeX manuscript references the included vector PDF exports for independent typesetting. This environment generated the supplied PDF with `tooling/build_technical_paper.py` because a complete TeX installation was unavailable.

The engine's own ABI, source derived machine diagrams, disassembly, traces, raw histories and verification logs are in `engine/docs/` and `engine/evidence/`. The root [source index](../../SOURCE_INDEX.md) maps every major component. A rendered figure is a reading aid; source and recorded evidence remain the authority.
