# Quantum AXIOM — The Hpoly Research Framework
**Uniform Quantum Witness Generation, Native Oracle Compilation and Exact Recursive Decision**

**Canonical collected research release 2.7.4 | 30 November 2026 | Alexandru Moraru**

## Central research direction

$$\boxed{\mathcal H_{\mathrm{poly}}\implies\mathrm{NP}\cup\mathrm{coNP}\subseteq\mathrm{BQP}}$$

Hpoly is the uniform polynomial witness-generator hypothesis: one uniform,
deterministic polynomial-time generator emits polynomial-size circuits for
arbitrary explicitly encoded 3-CNF and achieves inverse-polynomial witness
success on every satisfiable input. The conditional consequence is proved in
the stated reduction and measured-protocol model; the Lean ordinary-class
transfer explicitly retains the `UniformCookLevin` and
`UniformMeasuredCompilation` model-translation premises. The universal Hpoly
hypothesis itself is not established.

The framework coordinates the following **project component names**; these
are descriptive names for the existing implementations and formal studies,
not new mathematical claims or source identifiers.

- **AXIOM Hpoly Witness-Generation Algorithm** — constructive native
  witness generation, qualified restricted families and explicit resource
  bounds; general completeness does not imply polynomial-time generation.
- **AXIOM Native Quantum Oracle Compiler** — constructive native reversible
  predicate compilation and exact coherent marking.
- **AXIOM Recursive Decision Evaluator** — exact recursive amplitude and
  acceptance-mass decision, with proved limits for the literal unshared
  evaluator.
- **AXIOM Formal Verification Framework** — the inherited Lean mathematical
  development, native execution records, and independent circuit certificates.

## Unconditional formal supplement

$$\boxed{\mathrm P\subseteq\mathrm{BQP}}$$

Version 2.7.3 formalizes this established class inclusion constructively in the
inherited finite-table, polynomially uniform native-circuit model. The generated
decision circuit returns the correct bit with probability one in a single
readout, with the preceding deterministic polynomial decision computation
included in the generator's cost. This is not an unconditional general-SAT
witness generator, a new complexity-class separation, or a quantum speedup.

## Start here

- [Canonical collected research book (718 pages)](publications/updated/Quantum_AXIOM_Canonical_Collected_Research_Book_2.7.4.pdf)
- [Book sources and page index](docs/BOOK_INDEX_2.7.4.md)
- [Results and scientific scope](docs/RESULTS_AND_SCOPE.md)
- [Release index and directory layout](docs/RELEASE_INDEX.md)
- [Reproduction and independent verification](REPRODUCE.md)
- [Release notes](RELEASE_NOTES.md)
- [Unconditional P-in-BQP supplement](docs/P_Subset_BQP_Supplement.pdf)
- [Recursive decision audit 2.7.4](ADDENDUM_2.7.4.md)
- [Notebook inventory](docs/NOTEBOOK_INDEX_2.7.4.md) and [latest verification companion](notebooks/Quantum_AXIOM_2.7.4_Verification_Companion.ipynb)

## Extract all four volumes

Extract all four ordinary ZIPs into the same parent. Each contains paths
beginning with `Quantum_AXIOM/`; the payload file sets are disjoint.
No split-ZIP program is needed. The four release archives are:

1. `Quantum_AXIOM_Hpoly_Research_Framework_2.7.4_01_Formal_and_Publication.zip`
2. `Quantum_AXIOM_Hpoly_Research_Framework_2.7.4_02_Research_and_Native_Engines.zip`
3. `Quantum_AXIOM_Hpoly_Research_Framework_2.7.4_03_Experiments_and_Studio.zip`
4. `Quantum_AXIOM_Hpoly_Research_Framework_2.7.4_04_Recursive_Decision_and_Canonical_Book.zip`

From the resulting root, verify every payload:

```sh
python3 tools/verify_release.py
python3 tools/verify_historical.py
sha256sum -c SHA256SUMS_2.7.4
# macOS alternative for the additive manifest:
# shasum -a 256 -c SHA256SUMS_2.7.4
```

The inherited root manifest `SHA256SUMS` covers volumes 01–03;
`SHA256SUMS_2.7.4` covers volume 04. Both omit only their respective
self-referential manifest file. The full separate release inventory lists
all 115,323 regular-file entries, including both manifests.

## Preservation and scientific boundary

All 23 original version archives (19 submitted initially and three recovered
earlier, plus the supplied 2.7.4 archive) are represented. Their original
115,297 regular-file entries are preserved byte-for-byte, including historical
sources, binaries, notebooks, PDFs, logs, certificates and manifests. The
609-page original handbook remains intact; the 718-page collected edition
has updated front matter only. Historical version names and machine-readable
identifiers are not renamed. The original compressed intake wrappers were
not altered; their digests and member paths are documented.

The 2.7.4 audit shows exact classical recursive decidability for the inherited
BQP generators and an evaluator-specific exponential leaf-count obstruction.
It proves neither BQP ⊆ P, P = BQP, P ≠ BQP, nor unconditional NP/coNP
containment. Evidence remains qualified by its original model and version.

## Publication and licensing

Cite the exact artifact, version and theorem. Existing upstream licenses and
attributions continue to govern the original components; this editorial
consolidation does not relicense them, rerun every historical experiment,
or assert physical quantum hardware execution.
