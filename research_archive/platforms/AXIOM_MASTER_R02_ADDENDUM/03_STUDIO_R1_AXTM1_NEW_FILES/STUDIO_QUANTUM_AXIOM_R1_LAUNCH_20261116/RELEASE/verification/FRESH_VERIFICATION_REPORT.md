# Fresh verification — Studio Quantum AXIOM R1

**Observed 16 November 2026.** This report records execution evidence in the derived launch copy; it does not certify QFabric 0.3.4 source integration.

| Path | Fresh result | Exit evidence | Source log |
|---|---|---|---|
| Studio native binary permission/identity restore | 371 hash-verified native ELF permissions | 0 | [`01_restore_studio.log`](01_restore_studio.log) |
| Studio Canonical R1 full fresh qualification | QISA lattice, native ANF64 compiler, CAELUM, capability gate | 0 | [`02_verify_studio.log`](02_verify_studio.log) |
| QFabric 0.3.3 inherited complete suite | QJournal-1, QStudio, foundation regression | 0 | [`03_verify_qfabric_033.log`](03_verify_qfabric_033.log) |
| Quantum AXIOM 0.4 separate release suite | Final PASS text captured; distinguish the missing supervisor exit code | NO EXIT CODE CAPTURED | [`04_quantum_axiom_04_full.log`](04_quantum_axiom_04_full.log) |
| Causal Epoch native triad/weave regression | real native and corrupt input tests | 0 | [`05_coherent_epoch.log`](05_coherent_epoch.log) |
| Confluence Dev Studio | 64 actual native programs, 16 hardware-RDSEED programs | 0 | [`06_confluence_dev_studio.log`](06_confluence_dev_studio.log) |

**Quantum AXIOM 0.4 exception:** the native release script completed to a terminal `PASS:` message, shown in its preserved log. The launch capture does not contain a separately sampled shell exit status; report it as *terminal textual PASS, exit not independently captured*, rather than manufacturing `0`.

**QWatch 0.3.4 runtime:** NOT RUN — no 0.3.4 native implementation present in the Studio R1 archive. 0.3.4 QWatch publication documents historical source-audited acceptance, which is not a fresh runtime requalification here.

**Physical HIL / OS-free boot:** NOT RUN and NOT established. CPU hardware entropy, native x86-64 ELF operation and a quantum-state simulator/algorithm are distinct claims.

## Original input archive SHA-256

- `STUDIO_QUANTUM_AXIOM_CANONICAL_MERGE_R1_COMPLETE_20261115.zip`: `b6d56edf531109daaa58947b22407426e2ef2dfcc26d9802122d2c286844d4c6` (159,057,616 bytes)
- `AXIOM_QFABRIC_034_DOCUMENTATION_PORTFOLIO_PDF_ODT_LATEX.zip`: `1693b1b0d0371596d4f2979f91f8f6339fa492fbd1127c2aeace97781b9aa325` (6,553,810 bytes)

## Coverage note

These commands were run against an extracted derived copy. Source-root preservation applies to the two uploaded ZIPs, not necessarily to test-generated outputs, which may be refreshed by verification scripts. A PASS applies only to the exercised conditions, accepted request types, devices, toolchains and stated mathematical model.
