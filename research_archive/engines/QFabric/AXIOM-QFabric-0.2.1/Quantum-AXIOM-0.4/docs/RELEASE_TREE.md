# Quantum AXIOM 0.4 — canonical tree

Generated full tree is in `release/manifests/FILE_INDEX.tsv`.

```text
Quantum-AXIOM-0.4/
├── README.md, VERSION, LICENSE
├── bin/                     Canonical named ANF64-built ELF executables
├── engine/                  Unmodified signed compiler, 32-site G11 machine, seed and history
├── native/
│   ├── axqir/               Native ABI / compatibility compilation
│   ├── nonclifford_paths/   Exact PATH non-Clifford arithmetic
│   ├── hidden_shift_bent/   Full 56-qubit hidden-shift native packet path
│   ├── optin_tableau_v2/    Explicit stabilizer selection only
│   └── apps/
│       ├── state/            Exact multi-output/measurement/feedback
│       ├── spinliquid/      Bond circuits, hexagonal plaquettes, visualization
│       └── resonance/       Continued fractions and two IQFT implementations
├── build/                   Source-linked real native builds + immutable sample packets
├── tests/                   Regression and negative cases
├── scripts/                 Native builds + release qualification wrappers
├── QUALIFICATION/           Raw native input/output state, packets, measured frames
├── release/
│   ├── logs/                Separated test and compilation transcripts
│   ├── results/             Machine-readable run outcomes
│   └── manifests/           Full file index, payload hashes, binary map
├── docs/                    Professional 0.4 guide and original scientific contracts
├── roadmap/                 38 pinned development milestones and tests
├── CONTROLLING_PLANS/       Preserved R2/R3 specifications, not redundant binaries
└── provenance/              Historical source pins and reconciliation evidence
```

Current public product documentation is `docs/RELEASE_NOTES.md`; prior G11 release notes are retained as historical material under `docs/history/`. The current 0.4 acceptance status supersedes previous historical ledger checkpoints, which remain preserved separately.
