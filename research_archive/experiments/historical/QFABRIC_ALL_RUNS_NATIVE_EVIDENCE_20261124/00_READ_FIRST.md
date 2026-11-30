# Quantum AXIOM / QFabric — all recovered run evidence (R01, R03–R13)

**Prepared 24 November 2026.** Account/conversation-file recovery and reorganization, NOT a new proof or independent rerun of every historical test.

## Directory layout

- `RUNS/Rxx_*/BINARIES`: compiled first-party native ELF executables where originally packaged and compiled `.qvb` quantum circuit binaries.
- `RUNS/Rxx_*/LOGS`: raw native executor logs, stdout/stderr and resource receipts.
- `RUNS/Rxx_*/RESULTS_JSON`: per-round numerical results, verification outputs and metadata.
- `RUNS/Rxx_*/MATH_AND_NOTES`: exact mathematical identities and known limits preserved from run archives.
- `MANIFEST_ALL_FILES.json`: per-file SHA-256, name in original archive, exact recovery provenance; `SHA256SUMS.txt` covers each included file.
- `VALIDATION.json`: ZIP CRC, JSON parsing, tests in this repackaging session.

The original source-like `.py` and `.axqir` are deliberately NOT included per user instruction. No historical file has been replaced or modified. An `.axqir` file is an intermediate representation, not a compiled `.qvb` binary. Some early archives do not include a standalone ELF executor; this is not evidence that the run was executed in this packaging session.

**Provenance limitation:** All documented R01–R13 tests here use the original Quantum AXIOM R3 native x86-64 dense pathway; they do not establish a 2,048 physical-qubit PolyCell/HyperTP run. No energy/HIL claim is made. Historical pass counts are evidence claims in the archived logs; they are not automatically independent proof.

**Missing:** R02 is not present among 12 source archives recovered for the round collection; 2048 source/binary and any missing original benchmark have not been invented.
