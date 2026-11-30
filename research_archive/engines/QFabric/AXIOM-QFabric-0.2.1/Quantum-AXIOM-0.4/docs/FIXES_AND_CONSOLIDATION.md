# Quantum AXIOM 0.4 — integration, fixes and source preservation

The release is assembled from one canonical ANF64-native source tree, not five competing engine snapshots. Earlier development folder labels remain **only** in build paths, regression scripts and historical planner evidence, so the original verified commands stay reproducible.

## Included and source-verified

| Area | Incorporated source and verified checks |
|---|---|
| Original compiler and machine | Unchanged, separately Ed25519-verified G11 source/seed/native compiler/journals |
| Exact non-Clifford PATH | Source compiler and targeted-amplitude engine, 2,048-bit register support subject to operation/H-count budget; all 3 older source changes accounted for by CCX/CCZ enhancements |
| CCX / CCZ | Compiler, native executor, semantic refusal logic and 1,787-case independent oracle regression retained; no stale `axqp03` replacement silently used |
| Hidden Shift (56-qubit) | All 27 earlier ANF64-native source units byte-identical to the verified checkpoint; actual packet emitter and packet executor; 378 packet cases and 28 independent bounded generic checks remain in qualification |
| General quantum state | Native multi-output, exact algebraic operation kernels, measurement and conditional feedback for bounded widths; 94 successful / 12 negative cases |
| SpinLiquid | 2,048-site bond circuits, 3,072-site 1,024-plaquette ancilla checks, native readout and rendering |
| Resonance | Exact integer arithmetic, measured QVU1 phase bridge, independent native full-state gate IQFT and radix-two IQFT for up to 20 qubits |

Source-lineage comparisons and byte identities are in `provenance/SOURCE_LINEAGE_COMPARISON.json`. Files from the latest three checkpoints are byte-identical. No full older release ZIP was copied into this consolidated tree: the active source, executable inputs, raw logs, testers and pinned mathematical requirements are preserved without redundant duplicates.

## Actual release-engineering corrections

- The former development README and G11-only download links have been replaced by a **single 0.4 product guide** that exposes all five native capabilities and their real boundaries.
- Existing build and test commands are kept executable at their original relative paths. A stable `bin/` facade exports 24 verified real Linux native ELF images; `scripts/release/EXPORT_BINARIES.sh` checks exact bytes against the rebuilt outputs.
- `QUALIFICATION/verify_axqm_native.py` was repaired to write its result JSON relative to its actual release root. A first relocated suite revealed the wrong two-directory traversal; the corrected complete suite passed.
- Evidence is separated: `QUALIFICATION/` retains the exact original test fixtures and native packets; `release/logs/` holds rerun transcripts; `release/results/` holds verified machine-readable outcomes; `release/manifests/` records every shipped file and cryptographic hash.
- The 56-qubit native packet emitter/executor and its full test matrix are explicitly incorporated into the 0.4 acceptance wrapper. General non-Clifford state, SpinLiquid and Resonance are not substitutes for this earlier engine.
- Original signed G11 content was **not rebuilt in place**. Its independent historical extended-suite recheck is run only on a disposable copy, because rebuilding regenerates signed evidence files.

## Qualification and integrity rules

1. Validate shipping hashes before any mutation-capable regression. Run `sha256sum -c release/manifests/PAYLOAD_SHA256SUMS.txt` at the extracted root.
2. Run `sh VERIFY_RELEASE.sh` for the full 0.4 regression. It rebuilds and tests the native modules and emits precise logs. The operation can rewrite generated outputs, so rerunning alters the shipping manifest by design.
3. Keep clifford/tableau an explicit opt-in backend; no hidden auto-selection from the exact PATH or state compiler.
4. An AXHC hidden-shift certificate is **not** a gate-by-gate AXHST11 history; the native 20q IQFT is Q30 numerical, not exact irrational arithmetic.
5. All broader features not proven by executable evidence remain open in `roadmap/MILESTONES.json` and `docs/RELEASE_SCOPE.md`.
