# AXIOM R3 — Fix-first engineering workflow and audit receipts

**Document type:** instruction for a future authorized implementation session. **Current state:** PLAN ONLY / HALTED on implementation. Do not run compilers, tests, benchmarks or source mutations based solely on this planning revision.

## A. Day-zero authority and provenance

1. Never overwrite the original G11.1 archive, its signed files or existing release evidence. Preserve the user-supplied R2 and earlier engineering plan files bit-for-bit.
2. On explicit RESUME, extract source into new separately named candidate worktree; record source ZIP SHA256, signed inventory verifier, canonical tree SHA256, environment and commands. Signed release verification checks a snapshot, not automatically any edited tree.
3. Read G11's actual ANF64 compiler and machine sources as the authority for instruction and ABI behavior; plan text is an intended next design, not an implementation substitute.
4. Establish a machine-readable acceptance state per milestone. No stage may acquire `VERIFIED` status from mere source presence, a unit-test stub, or a partial result.
5. An external implementation or independent testing language can be used for *verification* with explicit provenance, but cannot become a hidden mandatory C11 core compiler stage.
6. Never conceal or workaround a structural technical failure with an upper-layer mock, fake 'hardware' wrapper, or pre-recorded result. Keep negative results in the ledger.

## B. First executable vertical slice (when authorized)

- `P00/Q00`: reproduce original G11 test and signer without modifying the signed distribution.
- `Q01`: define and independently check the intended circuit class/theorem conditions.
- `P01/Q02`: extend **ANF64** compiler source with a tiny typed AXQIR instruction region; lower to existing native G11 ABI; compile and run an unseen program on the real engine; cross-check output against the frozen G11 direct path.
- `Q03`: implement one scalable packed tableau operation end-to-end (H then S, then CX and measurement, with the exact generator rows), benchmark and verify independently before adding more.
- `Q04/Q05`: measurement/inverse-tableau/SIMD only after base exactness; do not write SIMD merely for appearance.
- `Q06/Q07`: pick a real non-Clifford Clifford+T example and a low-bond tensor example, execute against the bounded dense oracle and record exact/approx semantics honestly.
- `Q10`: compose at least two *executing* kernels across one legal region boundary, then measure conversion cost on unseen circuits.
- `Q12`: extend three native compiler generations so AXIOM compiles its own new compiler without a canonical C11 intermediate.

The first accepted speed grade should be a wide *exact stabilizer* campaign on an ordinary CPU, not a massive and scientifically uninformative 'number of qubits' banner.

## C. Required milestone receipt

Each completed stage must emit or allow reconstruction of:

```
{
  "milestone": "Qxx",
  "status": "VERIFIED_EXACT | VERIFIED_APPROX | FAILED | BLOCKED | REJECTED_HYPOTHESIS",
  "source_tree_sha256_manifest": "...",
  "compiler_source_sha256": "...",
  "compiler_executable_sha256": "...",
  "binary_abi_version": "...",
  "target_machine": {"architecture":"...", "cpu_features":[], "os":"..."},
  "command_lines": [],
  "tool_versions": {},
  "test_counts": {"executed":0, "passed":0, "failed":0, "skipped":0},
  "independent_oracle_and_scope": "...",
  "input_program_sha256": "...",
  "exact_or_approx": "...",
  "precision_and_error": {},
  "median_wall_ms_and_spread": {},
  "peak_rss_bytes": null,
  "compiler_generation_chain": [],
  "historical_release_receipts_reused": [],
  "novelty_comparison": {},
  "remaining_defects": [],
  "next_checkpoint": "..."
}
```

The JSON above is an *unpopulated specification example*, not a test result. Populate real measured fields only after executing. Missing information stays null/unknown; no invented zeros or fabricated success.

## D. Anti-stuck / self-evaluation policy

Keep an on-disk deterministic stage state: `PENDING → RUNNING → VERIFYING → VERIFIED` or `FAILED/BLOCKED/REJECTED`, with checkpoints after a real successful gate. A **run-local** watchdog may measure elapsed time, memory, output growth and liveness, and terminate a stuck kernel without corrupting the baseline; log termination as failure and retain the input. Do not promise a personal background ping every 200 seconds or autonomous work across chats unless a real scheduled service is explicitly configured and running. 'Recursive' does not mean faking continuous execution; retry only from a reproducible checkpoint and change/repair the specific cause.

## E. Testing truth rules

- On error: reduce to minimal reproducer, fix the actual faulty source, run its dedicated regression and all impacted G11/AXIOM gates, then advance. Do not weaken tests.
- On timeout or memory exhaustion: retain counters, reject precisely, establish complexity/work-budget diagnosis, and assess a new algorithm; never silently downgrade exact to approximate.
- On external-device unavailability: continue all offline CPU-native compiler stages, mark device-specific tasks blocked only.
- On code ownership: do not copy third-party compiler/Stim/PyZX/other source into AXIOM absent the correct license/design process; independent comparison execution is separate from implementation.
- On editor, Studio or screenshots: display only real compiler events and runtime fields, and preserve the lineages that generated them.
- On performance: compare identical tasks on the same hardware; report when previous/native or other published engine wins.
- On release: run fresh extraction, source-to-binary chain, native executables, independent tests, checksum/signature, SDK compatibility, reproduction instructions and adverse-case corpus.

## F. Packaging and resumption

Retain versioned source, frozen originals, compiled native toolchain, independent tests, benchmark raw logs, QA exceptions, semantic proof receipts, seed history, platform ledger, README/license/SBOM and signed manifest. The user prefers complete source/evidence volumes with any individual split archive at most 300 MB when needed. Do not claim a final machine is implemented based on a planner package.

**Current handoff checkpoint:** `R3_MASTER_PLAN_WRITTEN / NO_ENGINE_CODE_CHANGES / IMPLEMENTATION_PAUSED`. Next work permitted by this user turn is delivery of the planning package, not an actual engineering build.
