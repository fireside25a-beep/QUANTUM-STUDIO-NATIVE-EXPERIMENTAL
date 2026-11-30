# Full source, tests, results and logs

Run `sh scripts/release/VERIFY_RELEASE.sh` from the extracted root. For reference, the native build-and-test driver is `sh scripts/r4_6_2/VERIFY_ALL.sh` and its inherited application driver is `sh RUN_ALL_QUALIFICATION.sh`.

The full suite rebuilds the native IQFT implementations and native-state/compiler applications, checks four self-hosting generations, executes the 8×3072-site plaquette runs, the 20-qubit arbitrary-state IQFT and independent dual-algorithm runs, the 56-qubit native source-to-packet-to-certificate matrix, the 1,787-case CCX/CCZ path oracle, original G11 signed-inventory verification and the inherited application tests.

**All test methods are distinguished:** `QUALIFICATION/` contains raw run inputs/outputs and independent oracle scripts, `tests/` contains package regression scripts, `release/logs/` contains execution logs, and `release/results/` contains machine-readable result records. Independent Python test programs never become native quantum engines.

`release/manifests/PAYLOAD_SHA256SUMS.txt` is frozen after the final test execution. A re-run necessarily regenerates some logs and payloads, so validate the shipping snapshot with `sha256sum -c release/manifests/PAYLOAD_SHA256SUMS.txt` **before** executing mutation-capable regression tests. SHA-256 and FNV checksums are integrity checks, not third-party release authorship attestations. The original signed engine is separately Ed25519-verified.

Scope and exact numerical rounding rules are documented in the original `docs/r4_*/` technical contracts. Those are retained for reproducibility even though the externally presented product version is **0.4**.

An additional independent full original G11 `scripts/RUN_VERIFICATION.sh` executed on a disposable signed-engine copy and **passed to its final release-record stage**. Full receipt: `release/logs/G11_FULL_HISTORICAL_RECHECK.log`; 103 regenerated evidence artifacts are split between `release/logs/g11_extended` and `release/results/g11_extended`. This extra check does not mutate the shipping signed engine.
