# Architecture

## Native execution path

`Vine graph -> canonical identity -> trust/capability validation -> wave scheduler -> region effects -> event record -> snapshot/persistence`

Cells activate when their declared dependencies are available. Loops are represented by bounded recursive graph activation or future recurrence regions, not by hiding a program counter in the guest model. Visible side effects remain explicit capabilities.

## Micro-Blueprint path

`registered blueprint -> zone activation -> in-flight drain -> swap token verification -> staged blueprint -> allocate new state region -> compatible state copy -> revoke/quarantine old state -> epoch commit -> swap event`

The state copy is double-buffered: the replacement region is allocated before the old region is revoked. A failed transfer revokes the replacement region and leaves the old zone authoritative.

## Live VM

The live VM maintains logical time, current graph and graph history, capability memory, native storage, blueprint registry, spatial pager, hypervisor replay nonces, causal events, snapshots, and device counters. The `VINEVM3` file serializes those structures in explicit little-endian fields and appends a SHA-256 digest. Load validates the digest and internal graph/object/snapshot invariants before state becomes usable.

## Cryptographic separation

- Canonical graph SHA-256: logical software identity.
- Ed25519 publisher signature: package authenticity.
- Trust store: publisher authorization, revocation, minimum-version rollback policy.
- Independent 64-bit diversification seed: placement diversity.
- Signed placement artifact: binds graph identity, device identity, contract version, verification bitmap, placement hash, and seed commitment.

## Hardware/device contract

The native runtime targets stable logical display/input/storage/audio/timer/config/trace ports. Host/board adapters map those endpoints to actual environment facilities. Physical pin mappings and vendor drivers are not part of the guest contract.

## Graphics

The included renderer is an actual deterministic forward triangle rasterizer with a capability-gated PPM presentation endpoint. The host adapter probes SDL2 and Vulkan shared libraries. It does not pretend that probing equals a hardware-accelerated Vulkan renderer.

## x86 crystallization

The x86 boundary parses raw instruction streams and executable PT_LOAD segments from little-endian ELF32/ELF64 containers. The declared arithmetic subset is converted into immutable-version dataflow dependencies. Control flow requiring a CFG, memory operands requiring an effect graph, unsupported REX cases, malformed containers, and unsupported opcodes reject with explicit reasons.
