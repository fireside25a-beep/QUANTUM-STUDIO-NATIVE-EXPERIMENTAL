# Quantum AXIOM 0.4.0 — Verified final handoff

This is the **single consolidated native release**, not a set of R2/R3/R4 production trees. All five supported capability families are included: Exact Paths, Quantum State, 56-qubit Hidden Shift, SpinLiquid and Resonance, as well as the signed G11 foundation, source compiler, binaries and controlling plans.

## Verification performed on a fresh extraction

`sh scripts/release/VERIFY_RELEASE.sh` completed with exit code **0**. It rebuilt the existing ANF64-native executables and ran IQFT, arbitrary-state, intermediate-width, dual-native algorithm, large plaquette, state/feedback, CCX/CCZ, 56-qubit packet, G11-signature and exported-binary checks. Recorded output is under `release/logs/`, `release/results/` and `QUALIFICATION/`.

The previous 0.4 package contained one **real test-harness provenance defect**: `evidence/r4_3/SOURCE_PIN_SHA256SUMS` still pinned the older `roadmap/MILESTONES.json`. The active pin has been updated to the current corrected 0.4 milestone ledger; the original file is retained byte-for-byte as `SOURCE_PIN_SHA256SUMS.R4_3_FROZEN`. The signed G11 engine and all `engine/`, `native/`, `bin/`, `tests/`, and `scripts/` bytes are unchanged relative to the preceding canonical 0.4 archive.

## Run locally

On compatible Linux x86-64, from this archive root:

```sh
sh scripts/release/VERIFY_RELEASE.sh
```

For a quick read-only check **before** running tests (the tests regenerate some logged outputs):

```sh
sha256sum -c release/manifests/PAYLOAD_SHA256SUMS.txt
(cd engine && sh security/VERIFY_RELEASE.sh)
```

## Scope and remaining milestones

This 0.4.0 release includes real ANF64-native executors for the qualified circuit classes, not a claim of unrestricted high-width general quantum execution. The 56-qubit hidden-shift path is theorem-family-qualified; full-state non-Clifford measurement is currently bounded; SpinLiquid does not certify a physical spin-liquid ground state or non-Abelian braiding; 20-qubit IQFT arithmetic is Q30 finite precision. The roadmap remains 12 verified partial milestones, 26 planned, none completely closed. Clifford remains opt-in.

For inputs, packets, native source, generated outputs, independent reference tests and exact acceptance conditions see `README.md`, `docs/RELEASE_SCOPE.md`, `docs/RELEASE_VERIFICATION.md`, `QUALIFICATION/`, `tests/`, `roadmap/`, and `release/results/FINAL_VERIFIED_RELEASE_RUN.json`.
