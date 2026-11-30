# STUDIO QUANTUM AXIOM

![Release](RELEASE/assets/badge_release.svg) ![Runtime](RELEASE/assets/badge_runtime.svg) ![Docs](RELEASE/assets/badge_docs.svg) ![Native](RELEASE/assets/badge_native.svg) ![Verification](RELEASE/assets/badge_status.svg)

![Studio Quantum AXIOM hero](RELEASE/assets/studio_hero.svg)

**Native first-party ANF64 / QISA engineering release**  
**Canonical Merge R1 · 16 November 2026 · Offline release package**

Studio Quantum AXIOM is an independently verified, **Linux-hosted x86-64 native computation and inspection workspace**. Its active Studio execution uses a QFabric **0.3.3** machine foundation, a bounded native causal-cell lattice, QISA operations, native QJournal, and a read-only inspector. The embedded **Quantum AXIOM 0.4** family of executors remains available as distinct qualified execution lanes.

The accompanying **QWatch-1 0.3.4** publications are included *as documentation*. The canonical 0.3.4 runtime source was **not** present in the uploaded Studio R1 tree and is **not** silently claimed as merged. See the [engineering supplement](DOCUMENTATION/AXIOM_QFABRIC_DOCUMENTATION_PORTFOLIO_034/BOOKS/06_STUDIO_R1_ENGINEERING_UPDATE.md) and [verification register](RELEASE/verification/FRESH_VERIFICATION_REPORT.md).

> **Scope boundary:** this release does not claim a physical quantum processing device, standalone OS-free boot, general 56-qubit dense execution, proven speedup, or a full graphical IDE. QISA exactness and observed executions apply to their documented, bounded native modes.

## Architecture

![Grounded architecture](RELEASE/assets/native_architecture.svg)

The solid green/blue connections represent the connected Studio R1 execution. Dotted lines distinguish opt-in scientific inference or separate historical lanes. Orange outlines denote QWatch 0.3.4 documentation; dashed red endpoints denote unverified future hardware work.

## Start in five commands (Linux x86-64)

From `Studio Quantum AXIOM/` in the extracted release:

```bash
python3 RESTORE_STUDIO_NATIVE_MODES.py
sh RUN_STUDIO_QUANTUM_AXIOM.sh --capabilities
sh RUN_STUDIO_QUANTUM_AXIOM.sh --demo 3
sh RUN_STUDIO_QUANTUM_AXIOM.sh --demo 24
sh VERIFY_STUDIO_QUANTUM_AXIOM.sh
```

Optional, bounded native experimental CAELUM QR input:

```bash
sh RUN_STUDIO_QUANTUM_AXIOM.sh --demo ml
```

For iPhone/Working Copy deployment, see [Bitbucket publishing guide](RELEASE/docs/ON_DEVICE_BITBUCKET.md). For the full inherited QFabric 0.3.3 and Quantum AXIOM 0.4 regression (these may refresh derived test outputs), see [`RELEASE/docs/REPRODUCE.md`](RELEASE/docs/REPRODUCE.md). Native ELF binaries are **not iOS executables**: Working Copy is suitable for browsing/committing/pushing this repository from a phone, not for executing its x86-64 test suite.

## What's verified

| Component | Qualified evidence | Boundary |
|---|---|---|
| Canonical Studio | Fresh native build, read-only inspector, 96 QISA lattice executions | 3/6/12/24 cells, 3-qubit bounded QISA |
| Capability admission | 22 accepted and 2,260 refused candidates | Necessary eligibility, not cross-engine conversion |
| QFabric 0.3.3 | Original full inherited suite; QJournal and trace ingress, 93 records | No OS-free boot or device proof |
| Causal Epoch / Triad | Fresh native regression and negative/adversarial acceptance | User-space ELF, independent concurrency only |
| Confluence Dev Studio | 64 verified native programs, including 16 hardware-RDSEED cases | No graphical IDE |
| Quantum AXIOM 0.4 | Full native release script printed success and recorded constituent qualification logs | Separate specialized engine families |
| QWatch-1 0.3.4 | Existing source-audited PDF / LaTeX / ODT portfolio | **Not merged or rerun against 0.3.4 source here** |

The release verification report distinguishes captured exit codes from script-reported successes. The post-run archive comparison found 3,432 original Studio members present, 572 regenerated evidence/output files, no changes to source-like program files, and 101/101 original documentation members byte-identical. See `RELEASE/verification/ORIGINAL_ARCHIVE_VS_POSTRUN_DIFF.json`.

## Full delivery tree

```text
STUDIO_QUANTUM_AXIOM_R1_LAUNCH_20261116/
├── README.md                         ← public release overview
├── Studio Quantum AXIOM/              ← ALL supplied native Studio source, binaries, tests, evidence
│   ├── AXIOM-QFabric-0.3.3/           ← QFabric / Quantum AXIOM 0.4 / Studio native implementation
│   ├── RUN_STUDIO_QUANTUM_AXIOM.sh
│   ├── VERIFY_STUDIO_QUANTUM_AXIOM.sh
│   └── evidence/
├── DOCUMENTATION/
│   └── AXIOM_QFABRIC_DOCUMENTATION_PORTFOLIO_034/
│       ├── BOOKS/                      ← 0.3.3 master + 0.3.4 QWatch + R1 supplement
│       ├── PDF/                        ← technical publications
│       ├── ODT/                        ← editable technical publications
│       ├── OVERLEAF/                   ← editable XeLaTeX originals
│       ├── DIAGRAMS/                   ← inherited diagrams & source
│       ├── REFERENCE/                  ← source identities and research gates
│       └── HARDWARE/                   ← proposed only, no fabricated netlist
└── RELEASE/
    ├── assets/                         ← original SVG hero, editable DOT/SVG architecture, labels
    ├── docs/                           ← release notes, instructions, scope and source differences
    └── verification/                   ← freshly observed exit codes and preserved raw logs
```

## Publications and editable originals

- **[Recompiled combined publication](DOCUMENTATION/AXIOM_QFABRIC_DOCUMENTATION_PORTFOLIO_034/PDF/06_CURRENT_RELEASE_MASTER.pdf)** — original 0.3.3 master plus verified 0.3.4 addendum and new R1 engineering supplement.
- [Studio R1 Engineering Supplement (PDF)](DOCUMENTATION/AXIOM_QFABRIC_DOCUMENTATION_PORTFOLIO_034/PDF/06_STUDIO_R1_ENGINEERING_UPDATE.pdf) / [ODT](DOCUMENTATION/AXIOM_QFABRIC_DOCUMENTATION_PORTFOLIO_034/ODT/06_STUDIO_R1_ENGINEERING_UPDATE.odt) / [Markdown](DOCUMENTATION/AXIOM_QFABRIC_DOCUMENTATION_PORTFOLIO_034/BOOKS/06_STUDIO_R1_ENGINEERING_UPDATE.md).
- [QWatch 0.3.4 specification (PDF)](DOCUMENTATION/AXIOM_QFABRIC_DOCUMENTATION_PORTFOLIO_034/PDF/05_QWATCH_034_NATIVE_ENGINEERING_ADDENDUM.pdf) / [LaTeX](DOCUMENTATION/AXIOM_QFABRIC_DOCUMENTATION_PORTFOLIO_034/OVERLEAF/QWATCH_034_ADDENDUM/main.tex).
- [Original architecture, math, operation and HIL dossier](DOCUMENTATION/AXIOM_QFABRIC_DOCUMENTATION_PORTFOLIO_034/BOOKS/00_COMPLETE_MASTER.md).

## Provenance, verification, publication

The two user-supplied original ZIPs remain untouched; this is a **derived launch folder**. The R1 machine engine and old technical publications were retained; new presentation, reproducibility, current technical supplement, and post-run evidence were added separately. Native test scripts can regenerate bounded evidence inside this **copy**; the original uploaded archive is not modified. See [source reconciliation](RELEASE/docs/WHAT_CHANGED.md) and the verification directory for exact outcomes.

No remote publication or Git operation was performed. Before public hosting, review licensing and credentials, and ensure the destination repository has sufficient file-size / storage limits. Avoid treating a README badge or compilation log as an independent certification.
