# Quantum AXIOM 0.4.0 — consolidated native engineering release

**One canonical Linux x86-64 source tree.** This release unifies the original signed G11 compiler/machine and the later native AXIOM execution paths without shipping duplicate project trees or historic ZIPs.

## Implemented and verified capabilities

- ANF64 compiler construction and signed original G11 compatibility; direct native ELF binaries, original full historical suite passed on an isolated copy.
- Exact Paths: requested basis-amplitude evaluation including non-Clifford T/Tdg and native CCX/CCZ, with tested wide register declarations and explicitly bounded path expansion.
- General Quantum State: eight-qubit maximum full state, 25 operations with exact measurement branch, reset and conditional feedback under the published contract.
- Hidden Shift: a complete 4–56-qubit *qualified* non-Clifford bent-family quantum packet path, source-linked certificates and independent native crosschecks.
- Optional tableau/SpinLiquid: measured 2,048-site spin circuit and 3,072-site data-plus-ancilla plaquette runs, record-driven frames and measured syndrome pairs.
- Resonance: continued-fraction arithmetic, native measurement-trace connection and two independent 1–20-qubit IQFT implementations on supplied complex states (Q30 arithmetic).

All listed native programs are ANF64-authored; no C/Rust/Python quantum runtime is introduced. Clifford execution is explicitly opt-in.

## Release evidence

- Reproduced from a fresh extraction: `release/logs/INDEPENDENT_0_4_NATIVE_RECHECK.log`.
- Independent complete historical G11 regression: `release/logs/G11_FULL_HISTORICAL_RECHECK.log` (separate disposable copy; shipped signed engine unchanged).
- Detailed logs: `release/logs/`; structured results: `release/results/`; binary provenance: `release/manifests/EXECUTABLE_MAP.json`.
- Complete file index/checksums: `release/manifests/FILE_INDEX.tsv` and `PAYLOAD_SHA256SUMS.txt`.
- Current milestone ledger: `roadmap/MILESTONES.json`; the previous development checkpoint is retained in `roadmap/preserved/MILESTONES_BEFORE_0_4_RELEASE.json`.

## Important scope boundaries

This release does not establish universal 56-qubit non-Clifford simulation, physical coherent-qubit operation, physical topological phase characterization, arbitrary-width QFT, a completed high-level compiler/Studio, or all 38 research milestones. See `docs/RELEASE_SCOPE.md` for tested-vs-planned distinctions.

## Install / verify

Extract the distribution and validate payload hashes **before** running mutating test commands:

```sh
sha256sum -c release/manifests/PAYLOAD_SHA256SUMS.txt
sh VERIFY_RELEASE.sh
```

Older source-era release notes are preserved in `docs/history/G11_HISTORICAL_RELEASE_NOTES.md` and are **not** the current product release description.
