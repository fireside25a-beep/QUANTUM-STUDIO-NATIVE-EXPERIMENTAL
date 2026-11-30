# Security boundary

The reference implementation is designed to reduce exploit classes, not to claim unhackability.

Protected software/reference boundaries include capability escalation, stale generation handles, out-of-bounds memory, immediate reuse after release, duplicate/replayed swap tokens, stale epochs, inconsistent blueprint schemas, tampered signed packages, tampered placement artifacts, corrupt snapshots, corrupt VM-state digests, malformed event ancestry and unsupported x86 behavior.

Per-device placement diversity can reduce portability of attacks that assume a fixed physical mapping. It cannot by itself eliminate logic vulnerabilities, key compromise, malicious trusted publishers, side channels, denial of service, supply-chain compromise, physical probing, or faults in a future board/GPU adapter.

No native graph can acquire additional capabilities by recursive activation. Host libraries and host files remain outside the guest semantic contract.
