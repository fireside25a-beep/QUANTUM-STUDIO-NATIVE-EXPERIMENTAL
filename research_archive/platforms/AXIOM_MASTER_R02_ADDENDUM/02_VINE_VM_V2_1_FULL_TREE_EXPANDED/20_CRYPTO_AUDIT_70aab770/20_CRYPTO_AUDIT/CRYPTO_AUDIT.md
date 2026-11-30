# Cryptographic audit

- Logical graph identity: SHA-256 over deterministic canonical graph text.
- Large canonical content support: deterministic SHA-256 Merkle root.
- Package authenticity: Ed25519.
- Placement-artifact authenticity: Ed25519.
- Algorithm field: explicit `VINE_SIG_ED25519`; unknown values fail closed.
- Trust policy: fixed publisher trust entries, per-key revocation and minimum package-version rollback protection.
- Placement diversity: independent numeric diversification seed; private signing keys are never used as placement entropy.
- Persistent VM integrity: `VINEVM3` appends SHA-256 over the entire serialized payload and verifies it before parsing state into service.
- Snapshot integrity: SHA-256 covers version/time/event cursor, graph-history identity, outputs, memory and pager state.
- Native storage identity: SHA-256 content addressing; loaded objects are rehashed during VM validation.
- Private test keys are generated ephemerally and zeroed after use. No private release key is included.

Cryptography is provided by the host OpenSSL 3.x `libcrypto` boundary rather than a home-grown cipher implementation.
