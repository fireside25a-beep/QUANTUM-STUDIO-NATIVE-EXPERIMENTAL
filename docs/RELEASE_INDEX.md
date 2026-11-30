# The Hpoly Research Framework — release index 2.7.4

All four volumes merge into a single `Quantum_AXIOM/` root. Historical
archive-internal paths remain intact. Original publications are deliberately
not modified to assert the later result.

```text
Quantum_AXIOM/
├── README.md                     Framework overview
├── ADDENDUM_2.7.4.md              Latest recursive decision audit
├── REPRODUCE.md                  Verification instructions
├── RELEASE_NOTES.md
├── CITATION.cff
├── SHA256SUMS                    Volumes 01–03
├── SHA256SUMS_2.7.4              Volume 04
├── docs/
│   ├── P_Subset_BQP_Supplement.pdf
│   ├── P_Subset_BQP_Supplement.md
│   ├── RESULTS_AND_SCOPE.md
│   ├── RELEASE_INDEX.md
│   ├── BOOK_INDEX_2.7.4.md
│   ├── NOTEBOOK_INDEX_2.7.4.md
│   └── Recursive_Decision_Audit_Supplement_2.7.4.pdf
├── tools/
│   ├── verify_release.py
│   └── verify_historical.py
├── provenance/
│   ├── SOURCE_ARCHIVES.json
│   ├── SOURCE_FILE_MAP.jsonl
│   ├── HISTORICAL_MANIFEST_AUDIT.json
│   ├── FINAL_REPLAY.log
│   ├── INTEGRITY.md
│   └── intake_metadata/           Retained AppleDouble records
├── publications/
│   ├── original/                 Six supplied PDF books/studies
│   └── updated/                  718-page canonical collected book
├── notebooks/                    New 2.7.4 verification companion
├── hpoly/                         Versioned formal / executable releases
│   ├── Quantum_AXIOM_Affine_Closure_2.4.0/
│   ├── Quantum_AXIOM_NonAffine_Closure_2.5.0/
│   ├── Quantum_AXIOM_Separator_Closure_2.6.0/
│   ├── Quantum_AXIOM_Hpoly_2.6.1_RECONSTRUCTED/
│   ├── Quantum_AXIOM_Hpoly_2.6.2_Formal_Integration/
│   ├── Quantum_AXIOM_Hpoly_Publication_2.6.3/
│   ├── Quantum_AXIOM_Hpoly_2.6.4_Conditional_Closure/
│   ├── Quantum_AXIOM_Hpoly_2.6.5_Recursive_Generator/
│   ├── Quantum_AXIOM_Hpoly_2.6.6_Resolution_Closure/
│   ├── Quantum_AXIOM_Hpoly_2.6.7_Diagonal_Final/
│   ├── Quantum_AXIOM_Hpoly_2.6.8_Block_Contraction/
│   ├── Quantum_AXIOM_Hpoly_2.6.10_Amplification_Oracle/
│   ├── Quantum_AXIOM_Hpoly_2.7.0_Final_Integration/
│   │   └── recovered/              2.6.6, 2.6.7, 2.6.8, 2.6.9
│   ├── AXIOM_Hpoly_2.7.1_Oracle_Compiler/
│   ├── AXIOM_Hpoly_2.7.2_Recursive_Connection_Audit/
│   ├── AXIOM_Hpoly_2.7.3_Class_Inclusion/
│   └── AXIOM_Hpoly_2.7.4_Recursive_Decision_Audit/
└── research_archive/
    ├── README.md                   Historical 2.2 root README
    ├── REPRODUCE.md
    ├── SHA256SUMS.txt              Historical 2.2 manifest
    ├── research/
    ├── verification/
    ├── figures/
    ├── notebooks/
    ├── workbench/
    ├── provenance/
    ├── engines/
    ├── experiments/
    ├── platforms/
    ├── unified_machine/            Recovered 2.1 volume 04
    ├── canonical_studio/           Supplied latest 2.3 volume 05
    └── history/2.2/
        └── canonical_studio/       Recovered original 2.2 volume 05
```

## Research chronology

| Version | Principal contribution (scope in original README) |
|---|---|
| 2.1–2.3 | Native machines, platforms, Studio, original verification and theory |
| 2.4 | Exact affine preparation and certified inconsistency |
| 2.5 | Non-affine counted preparation with a frontier criterion |
| 2.6.0 | Separator contraction and width-dependent work |
| 2.6.1–2.6.4 | Reconstructed, integrated and consolidated Hpoly conditional theorem with measured resource bounds |
| 2.6.5 | Sound and complete recursive witness generation, backdoor-dependent work |
| 2.6.6 | Binary projection/resolution and qualified ternary fallback |
| 2.6.7 | Adverse family for the preceding recursion |
| 2.6.8 | Certified block contraction closing that specific adverse family |
| 2.6.9 | Coherent uniformity, preserved in 2.7.0 recovered tree |
| 2.6.10 | Clean phase oracle and coherent amplification |
| 2.7.0 | Integrated conditional and exact one-round contract |
| 2.7.1 | Constructive native oracle, marking and encoding bounds |
| 2.7.2 | Polynomial-independent-repetition route limitation |
| 2.7.3 | Unconditional P ⊆ BQP, with exact one-readout P decision (supplementary) |
| 2.7.4 | Exact recursive decision and literal recursion resource obstruction |

## Original standalone PDFs

- `publications/original/Affine_Closure_Study.pdf`
- `publications/original/NonAffine_Closure_Study.pdf`
- `publications/original/Separator_Closure_Study.pdf`
- `publications/original/Native_Engineering_Journal.pdf`
- `publications/original/Theoretical_Direction_Book.pdf`
- `publications/original/Quantum_AXIOM_Final_Research_Book.pdf`

Read the new supplement together with those historical publications.

## Detailed provenance

`provenance/SOURCE_ARCHIVES.json` records input container names, digest, size,
origin category, volume and destination. `SOURCE_FILE_MAP.jsonl` records every
expanded member including directory entries, relative target, file digest,
CRC, size and original ZIP metadata. Embedded archives belonging to the
historical evidence or engine distributions are kept as original files.

## Final release file count

| Volume | Regular files | Explicit ZIP directory entries |
|---|---:|---:|
| 01 Formal and Publication | 50,682 | 3,278 |
| 02 Research and Native Engines | 15,897 | 0 |
| 03 Experiments and Studio | 48,605 | 0 |
| 04 Recursive Decision and Canonical Book | 139 | 10 |
| **Total** | **115,323** | **3,288** |

All 115,297 original file entries are retained. The remaining 26 files are editorial documentation, provenance, verification artifacts, and root manifests. Counts include duplicate-content files at distinct original paths, not only unique hashes.
