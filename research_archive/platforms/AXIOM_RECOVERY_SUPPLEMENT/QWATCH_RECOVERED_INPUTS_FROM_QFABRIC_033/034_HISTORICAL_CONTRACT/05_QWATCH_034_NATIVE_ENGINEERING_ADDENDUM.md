# AXIOM QFabric 0.3.4 — QWatch-1 native engineering and mathematical contract

**Edition 1.0 | 14 November 2026 | Source-audited incremental release**

## 1. Relationship to the QFabric machine

QWatch-1 is an **additive first-party ANF64 verification path**. It does not substitute for the native QISA, exact-state engine, measured feedback or hardware RDSEED paths in the frozen 0.3.3 machine. Its input is a sequence of genuine `QJNL0001` capsules previously produced from native `QFR2` state and measurement records. It produces a deterministic binary **PONG** receipt after validating *every* capsule in the sequence. All source and output binaries are compiled through the existing ANF64-Q/G11 native compiler chain. No C, Rust or Python application runtime is used.

The original releases, signed foundation and old execution witnesses retain their own canonical identities. The new candidate does not claim external qubit measurement, physical entanglement, an OS-free boot, a fully working visual Studio or closure of any broad roadmap gate.

## 2. Sources and proof anchors

The machine-owned sources and their actual location relative to `qfabric/` are:

- **Native QWatch:** `native/watch/qwatch_chain.anf`.
- **Original QJournal-1:** `native/journal/qjournal_seal.anf` and `native/journal/qjournal_replay.anf`.
- **Existing Studio trace ingress:** `native/journal/qstudio_trace_inspector.anf`.
- **First-party compiler:** `bin/anf-qfabric.x86_64`, with independent frozen G11 compiler image `anf_stage3.x86_64` under `Quantum-AXIOM-0.4/engine/native/selfhost/`.
- **Source-linked measurement records:** `qjournal/qualification/` containing the 8 Basin, 5 GHZ/Bell, 64 RDSEED and 16 fresh-RDSEED capsules used in this test.
- **Native acceptance:** `VERIFY_QWATCH_NATIVE.sh`; optional independent test-only reference `qwatch/verify_qwatch_reference.py`.
- **Source-preservation and qualification receipts:** `CONTINUATION_CONTROL/0_3_4_ACCEPTANCE/` from the release root.

No source is inferred from a screenshot. All the preceding files were inspected in the recovered 0.3.3 tree and the generated new 0.3.4 candidate. See `SOURCE_PATH_INDEX.txt` for the full, unabridged paths.

## 3. QJournal and QFR binary formats

QWatch consumes a byte stream of consecutive, **complete** QJournal-1 records. A record consists of a 48-byte little-endian capsule followed by an original `QFR2` frame.

| Offset (bytes) | Width | QJournal-1 field | Requirement |
|---:|---:|---|---|
| 0 | 8 | `QJNL0001` magic | Exact bytes |
| 8 | 8 | Version | 1 |
| 16 | 8 | QFR payload byte count | 80..32768 |
| 24 | 8 | Measurement event count | 0..64 |
| 32 | 8 | Exact quantum-state entry count | `2^n` for `n` QFR qubits |
| 40 | 8 | FNV-1a-64 digest | Digest of *all* QFR2 payload bytes |
| 48 | variable | Original QFR2 payload | No replacement/normalization |

QFR2 declares 1..8 qubits and an 80-byte header. The exact frame length in this bounded profile is:

$$
L_{\mathrm{QFR}} = 80 + 32\,2^n + 64\,e,
\quad 1\le n\le8,\quad 0\le e\le64.
$$

QWatch validates QFR magic/version, declared state count, event count, exact byte length and every typed event: strictly increasing QISA instruction steps, valid qubit and C-bit indices, outcome in `{0,1}`, and nonzero recorded probability denominator. A corruption in a later frame prevents **all** PONG output, including receipts for earlier valid frames.

## 4. Deterministic PONG certificate

Upon valid end-of-stream QWatch emits exactly **48 bytes** with six unsigned little-endian 64-bit fields:

| Offset | Field | Value |
|---:|---|---|
| 0 | Magic | ASCII `QWPG0001` |
| 8 | Version | 1 |
| 16 | Record count | 1..128 |
| 24 | Input bytes | Entire serialized QJournal sequence |
| 32 | Event sum | Sum of verified native QFR event counts |
| 40 | Chain checksum | FNV-1a-64 of **every capsule byte in source order** |

The bounded stream is at most 262,144 bytes. It is evaluated sequentially; there is **no hidden worker scheduler**, external queue, mutable host memory representation of quantum states or unverified probability generator in QWatch.

For an input byte stream `b_0..b_(N-1)`, QWatch uses the standard FNV-1a recurrence:

$$
h_0=14695981039346656037,\qquad
h_{i+1}=\bigl((h_i\oplus b_i)\times1099511628211\bigr)\bmod2^{64}.
$$

The checksum changes when correctly framed records are reordered, but **reordering by itself is not refused**. A trusted independent expected PONG or external authenticated commitment is necessary for provenance checking. FNV-1a is an accidental corruption detector and is **not collision-resistant, authenticated, or a digital signature**. A malicious producer able to rewrite both data and checksum can defeat it. The QWatch receipt is not evidence that quantum hardware existed or that the original entropy word was preserved.

## 5. Native verification and actual measured input vectors

The native candidate was compiled by both ANF64-Q and the frozen G11 compiler, yielding byte-identical 5.8 KB native executables. The independent reference verifier is outside the quantum runtime. Its corpus consists of original *actual* QJournal capsules:

- 8 Basin selected quantum histories, 5 GHZ/Bell original coherent or measured histories;
- 64 preserved RDSEED-backed GHZ measurements and 16 previously recorded fresh RDSEED measurements;
- 93 individual receipt checks, valid 2/64/93/128-record sequences, and distinct reverse-order commitments;
- 22 negative/refusal inputs, including corrupted capsule magic, version, payload length, state/event counts, version repair with recalculated FNV, invalid measurement field values, truncation, unwanted trailing bytes, 129 records and oversized input;
- explicit check that a bad second record produces **zero** PONG output rather than an apparently valid first-record receipt.

The inherited 0.3.3 test suite was also rerun successfully in the mutable candidate. Sixteen new native RDSEED QFR files were copied to the 0.3.4 acceptance folder before all 3,196 original archive files were restored byte-for-byte; this avoids rewriting preserved evidence. These fresh inherited executions are **not** counted again as a new QWatch quantum backend.

### Reproduction

```sh
# From the 0.3.4 root: real first-party ANF64 code + native-only smoke test
sh qfabric/VERIFY_QWATCH_NATIVE.sh

# Optional independent test-only oracle and adversarial corpus
AXIOM_QWATCH_EXTERNAL_ORACLE=1 sh qfabric/VERIFY_QWATCH_NATIVE.sh

# Caution: inherited tests rewrite generated output in the current working tree.
sh VERIFY_CANONICAL_034_NATIVE.sh
```

## 6. Remaining acceptance gates and boundaries

QWatch advances **M4 / Q14 / P10** source-backed journal semantics and deterministic ordered evidence checking. It does not complete those gates. M4 still needs an authenticated durable journal, original entropy provenance, nonrational Born sampling semantics, entropy-exhaustion proofs and OS-free recovery. This source still compiles native executables for the existing Linux-hosted ELF environment. No new Linux library is introduced, but QWatch does **not** eliminate the inherited `mmap` / `fork` / `write` host boundary.

M1 path-sensitive QMem still needs dynamic generations and revocation, protected runtime handles and interprocedural/interrupt ownership. M2 independent cold boot requires physical target and real boot/interrupt evidence. M3 requires scalable and certified representation transitions with no hidden tableau fallback. M5 needs real externally powered qubit apparatus and independent instruments. M6 requires the independently located 3,072-site payload and a typed bridge, not a replacement with the three-qubit Basin experiment. M7 still needs a full connected first-party Studio, source-level debug and an actual end-to-end open/edit/build/step/save/reopen acceptance recording.

The exact **38 R2/R3** milestones and **7 QFabric M1–M7** milestone statuses are kept in separate canonical JSON ledgers. **Zero full gates are marked closed in this 0.3.4 increment.**

## 7. Watchdog and physical-system design readiness

The name **QWatch-1** describes an *input-driven verifier*: it does not run continuously, schedule its own future invocations, autonomously restart a process or ping ChatGPT. Its binary PONG is issued only after valid input. Turning it into a standalone machine heartbeat requires a separately specified AXIOM-native interrupt/timer source, a protected region, monotonic journal epochs, a trusted boot sequence, bounded fault escalation, verified output channels and hardware trace evidence. No board netlist or schematic is fabricated by this release.

## 8. Open-source release engineering checklist

Keep license and provenance for inherited AXIOM/G11 signatures, research datasets and third-party benchmark vectors; publish hashes of the original 0.3.3 and 0.3.4 volumes; expose the full ANF64 source, native executables, independent tests and limitation register; retain the machine/HIL boundary diagram as **planned** until measured. Future hardware-specific claims must cite device identity, independent power, calibrated instrument sessions, interventions and uncertainties.

![Source-grounded QWatch-1 event and receipt flow. Dashed physical lane is a future target, not implemented hardware.](DIAGRAMS/QWATCH_CHAIN.png)
