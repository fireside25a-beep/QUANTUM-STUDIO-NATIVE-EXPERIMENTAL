# Quantum AXIOM R4.4.3 — Full native 56q packet checkpoint and R2/R3 pin reconciliation

**13 Nov 2026 | verified native ANF64, 56-qubit theorem-qualified exact special-family workload**

This is a *merged development volume*, not completion of the original 38 R2/R3
milestones. Previous R4.4.1 and R4.4.2 inputs remain unchanged; this branch
adds verified evidence and repairs release-pinned planner compatibility.

## Source basis and actual vertical connection

The existing R4.4.2 native source tree is the canonical emitter/executor basis.
Its native `AXHS -> AXQP03 -> AXHC` flow is not a C/Rust/Python simulator:
`native/hidden_shift_bent/emitter_input.anf`, `emitter_gates.anf`,
`parse_helpers.anf`, `error_message.anf`, `emitter_storage.anf` compile via
`engine/native/selfhost/anf_stage3.x86_64` into the actual source-linked
`build/r4_4/axhs_emitter.x86_64`. The packet executor is compiled from
`packet_executor.anf`, `packet_executor_helpers.anf`, `packet_support.anf`,
`error_message.anf`, `packet_executor_storage.anf` to
`build/r4_4/packet_executor.x86_64`. `packet_support.anf` is *not* an empty
adapter; it supplies actual freestanding native Linux I/O and hash code.

Read `docs/R4_4_2_56Q_NATIVE_PACKET_INTEGRATION.md` for the mathematical
proof and exact wire format; read the preserved R4.4.1 detailed contract in
`docs/r4_4/NATIVE_56Q_PACKET_EXECUTION_CONTRACT_R4_4_1.md`.

The 56-qubit test program is a full binary 364-record stream with 168 H,
56 CZ, 56 T/TDG, 52 CCZ and 32 X gates for the representative secret.
The exact result is derived by the *validated finite Walsh transform of a
bent function*, not an exponential state vector. Real `AXQP03` bytes are
parsed and checked. Off-target requested amplitudes are exactly zero.
This *restricted special family* is **not** arbitrary non-Clifford 56-qubit
full-state computation, cryptographic secrecy, a general efficiency theorem,
physical measurement, or AXHST11 per-gate history.

## Integration of R4.4.1 and R4.4.2 evidence

- Source equality across R4.4.1 and R4.4.2 of all 12 existing native
  `hidden_shift_bent/` source members was established via exact file diff.
- R4.4.2 recovered proper source-linked canonical native emitter, symbolic
  and packet executables. Older stale binaries are preserved under
  `preserved/r4_4_precanonical_binaries`.
- `sh scripts/r4_4/VERIFY_FULL_56Q.sh` runs the complete native packet
  regression and 378 further actual variable-program packet queries, with
  28 independent same-packet exact-PATH runs at n=4,6.
- In R4.4.3, four independent test-only FNV checks over emitted packets and
  native certificates are added. Python only verifies byte integrity and
  edits malformed packets; *all quantum execution is compiled ANF64 ELF*.
- All 27 even register sizes 4..56, seven named examples, 10 checksum-valid
  corruption refusals, one mismatched dual oracle refusal and native
  alternative-target zero-amplitude pass.
- The historical `scripts/r4_3/VERIFY_R4_3.sh` passes against original
  G11 signed inventory and native prior version regressions.

## Historical release pin defect found and corrected

R4.4.2 updated `roadmap/MILESTONES.json` and `roadmap/PLAN_PIN.json` in place,
which **caused the older R4.3 `SOURCE_PIN_SHA256SUMS` verification to fail on
two checks**. That branch's copied historical regression log was not enough
to prove post-edit pin compliance. R4.4.3 restores both historical files
**exactly** from the original R4.3 checkpoint and retains their original
SHA-256 values:

- `roadmap/MILESTONES.json`: `4cd6e6c31ef72e32286b7ab0ff76876baf74adf56b4fd1bea1a90ce28abdc0b8`
- `roadmap/PLAN_PIN.json`: `c1af2da8d1d3c9d040ece5dc5019290f526c1da9bbc4d2acdf3f8752b7aab1f5`

Latest progress is in the **additive overlay**
`roadmap/MILESTONES_R4_4_3.json`. The R4.4.1 overlay remains preserved.
All P00-P19, Q00-Q17 original milestone commitments and the latest user
architectural overrides remain binding. No full milestone is closed.

## Reproduce independently

From `Quantum-AXIOM/` on Linux x86-64, after extraction with `unzip` (which
preserves native ELF executable permissions):

```sh
sha256sum -c evidence/r4_3/SOURCE_PIN_SHA256SUMS
sh scripts/r4_4/VERIFY_FULL_56Q.sh
sh scripts/r4_4/VERIFY_56Q.sh
sh scripts/r4_3/VERIFY_R4_3.sh
```

`evidence/r4_4/R4_4_3_FULL_NATIVE_MATRIX.log` and
`R4_4_3_R4_3_RECHECK.log` contain actual local execution output. Full volume
uses a file-by-file SHA-256 manifest and a tested ZIP. Timing fields with
0.00 s precision/0 KiB RSS are not reliable performance or memory statistics.

## Outstanding vertical milestones

A true general quantum-native language plus typed IR, dynamic non-Clifford
measurement and feedback, broader scalable representations (not merely a
single special family), rigorously qualified state migration and history,
scientific SDK/language interoperability, native Studio, complete historical
full test campaign and fair cross-framework performance are still open.
Clifford stays explicit user opt-in only. No further unrequested languages.
