# Integrity and provenance — inherited volumes 01–03

## Intake and restoration

- The supplied intake archive `Final top 2.zip` is unchanged. Its SHA-256 is
  `aec08ca6a779ccaf73a6049310646407ec501aea3564dada866247e36e6224ac`.
- 19 supplied version containers were expanded, with their six top-level
  publication PDFs and 25 macOS AppleDouble metadata files preserved.
- Three original prior releases were independently recovered:
  `Quantum_AXIOM_Hpoly_2.7.2_Recursive_Connection_Audit.zip`,
  `Quantum_AXIOM_Research_2.1_04_Unified_Native_Machine.zip`, and
  `Quantum_AXIOM_Research_2.2_05_Canonical_Studio_and_Theoretical_Direction.zip`.
- 22 version containers in total, 115,168 original regular-file entries
  (including restored files), 3,278 explicit directory entries, and
  1,813,555,624 bytes of original file content are accounted for. No
  historical payload is removed, deduplicated or overwritten.
  85 embedded component archives are preserved as original files.
- The original outer ZIP wrappers are not redundantly nested in the release.
  Their SHA-256 digests, original source names and each member's path,
  attributes, size, CRC and SHA-256 are recorded. The unaltered intake
  archive remains the exact original compressed representation.

## Historical checksums

All 17 root-level historical manifests were checked against the appropriate
version trees: 114,395 SHA-256 entries, **114,395 matched, zero missing,
zero mismatches, zero unparsed lines**.

The 2.2 research manifest references the Unified Native Machine and the 2.2
Canonical Studio, whereas the intake included the newer 2.3 Studio. Before
recovery the manifest had 282 missing Unified Native Machine paths and 109
Studio digest differences. All 391 entries were recovered at their exact
expected digests. The entire 432-file 2.2 Studio archive now lives under
`research_archive/history/2.2/canonical_studio/`; the supplied 2.3 Studio
is unchanged under `research_archive/canonical_studio/`.

For the 2.2 manifest, all 432 canonical Studio entries are resolved against
the recovered 2.2 snapshot, not the newer Studio. The manifest itself was
not modified. The audit records the version-specific lookup and aggregate
counts.

Run `python3 tools/verify_historical.py` (from the extracted root) to
independently replay all 17 root manifests using that version mapping.
Other nested historical manifests are preserved as supplied, not claimed
to have been all freshly executed.

## Consolidation checks

The root `SHA256SUMS` covers all original member payloads and newly authored
documentation and verifier files (except the checksum manifest itself).
`tools/verify_release.py` recomputes the hashes of every extracted file and
checks consistency with the complete source map, including explicit original
directories. The release-assembly audit additionally reopens all three ZIPs,
checks every file's CRC and SHA-256, and enforces the exact expected path set.

The fresh `FINAL_REPLAY.log` records the final source package's original
checksum verification, exact Lean rebuild (47/47 modules), 1,785 machine
fixtures and the two independently certified gate-truth-table UNSAT checks.

## Audit files

- `SOURCE_ARCHIVES.json`: exact intake and source container digests,
  archive-to-volume mapping and restoration provenance.
- `SOURCE_FILE_MAP.jsonl`: original member-to-release path mapping, with
  original ZIP attributes and per-file hashes.
- `HISTORICAL_MANIFEST_AUDIT.json`: root manifest counts and any exceptions.
- `FINAL_REPLAY.log`: original proof package rechecked at consolidation time.

## Volume 04 and final nomenclature edition

The original 2.7.4 intake adds 129 original regular-file entries and 10 explicit directory entries. See INTAKE_2.7.4.json, REPLAY_2.7.4.log and INDEPENDENT_REPLAY_2.7.4.log. The separate root manifest SHA256SUMS_2.7.4 covers the additive volume. The final Hpoly nomenclature edition updates only editorial files and collected-book front matter; all inherited payload paths and original digests remain intact. The separate full-release inventory enumerates every file across all four volumes.
