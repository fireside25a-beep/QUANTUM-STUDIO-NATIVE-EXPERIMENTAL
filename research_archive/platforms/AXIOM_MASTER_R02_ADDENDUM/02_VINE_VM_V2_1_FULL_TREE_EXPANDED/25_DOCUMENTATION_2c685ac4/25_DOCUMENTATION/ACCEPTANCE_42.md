# 42-area acceptance map

This map is deliberately stricter than a feature checklist. `PASS` means the software/reference behavior is implemented and exercised. `BOUNDED` means a real implementation exists but its declared scope is intentionally smaller than the eventual hardware/universal target. `HW-PENDING` means the software contract exists but physical target evidence cannot be produced without actual FPGA/GPU/energy hardware.

| # | Area | Status | Evidence |
|---:|---|---|---|
| 1 | Preserve verified baseline | PASS | `00_PRESERVED_BASELINE/` contains the unchanged v1.5 archive; baseline SHA-256 is pinned in `VERSION_MANIFEST.txt`. |
| 2 | Freeze Vine invariants | PASS | Fixed-capacity cells, capabilities, bounded recursion/memory, deterministic ordering, fail-closed return codes across 01/06/07/12. |
| 3 | Logical Vine IR | PASS | `01_VINE_IR/` typed logical graph with stable IDs, dependencies, literals, input slots, capabilities and outputs. |
| 4 | Canonical serialization | PASS | `02_CANONICAL_FORMAT/` deterministic graph encoding plus duplicate/dependency validation. |
| 5 | Separate identity/authenticity/diversification | PASS | SHA-256 graph identity, Ed25519 package signature, independent placement seed. |
| 6 | Key lifecycle | PASS | Fixed trust store supports admission, revocation, minimum package version and explicit signature algorithm ID; no private release keys are shipped. |
| 7 | Signed Spatial Package | PASS | `signed_package.c` save/load/sign/verify and capability/verifier constraints. |
| 8 | Abstract Virtual Cell Grid | PASS | Logical cell IDs are independent of `vine_placement` physical-slot permutation. |
| 9 | Hardware Contract | PASS | `04_HARDWARE_CONTRACT/` stable typed logical ports, payload limits and capabilities. |
| 10 | Device Boundary Ring | PASS | `05_DEVICE_BOUNDARY_RING/` enables/authorizes ports and records I/O counters. |
| 11 | Static trust region | PASS | Trust/package verification, capability authority, pager/hypervisor validation and VM load validation remain outside untrusted graph execution. |
| 12 | Micro-Blueprint format | PASS | Version, compatibility class, capabilities, state size, max cells, graph and canonical hash. |
| 13 | Micro-Blueprint registry | PASS | Fixed registry, canonical deduplication and bounds. |
| 14 | Spatial paging | PASS | Zone activation, staged replacement, epoch transition and state transfer. |
| 15 | Swap token | PASS | Zone/from/to/epochs/capabilities/nonce, with stale and replay rejection. |
| 16 | Quiescence | PASS | Any in-flight wave blocks preparation. |
| 17 | Double-buffered zones/state | PASS | Replacement region is allocated and populated before old-region revocation; transfer failure rolls replacement back. Physical dual FPGA regions are HW-PENDING. |
| 18 | Persistent execution state | PASS | `VINEVM3` persists graph history, memory, storage, blueprints, pager, hypervisor, events, snapshots and devices with trailing SHA-256. |
| 19 | Native event streams | PASS | Causal append-only input/graph/swap/snapshot event records with replay validation. |
| 20 | Dynamic graph loading | PASS | Raw validated graphs and trust-verified signed package loading are implemented. |
| 21 | Snapshot system | PASS | Snapshot digest covers graph identity, outputs, memory and spatial state. |
| 22 | Restore and replay | PASS | Restore returns to historical graph identity; replay follows recorded graph-load events. |
| 23 | Native storage | PASS | Fixed content-addressed SHA-256 object store with capability checks and deterministic restart format. |
| 24 | Capability-secure memory | PASS | Bounds, generations, stale-handle rejection, scrub, quarantine and delayed reuse. |
| 25 | Per-device placement diversification | PASS | Deterministic valid permutations differ by independent seed. |
| 26 | Diversification limits | PASS | Only physical-slot mapping changes; logical graph and capabilities remain unchanged. |
| 27 | Placement verification | BOUNDED | Structural permutation, source-order invariance, and logical-result equivalence are verified; FPGA timing/routing closure is HW-PENDING. |
| 28 | Client Spatial Artifact | PASS | Signed placement artifact binds device ID, graph hash, placement hash, seed commitment, contract version and verification bitmap. |
| 29 | Update compatibility | BOUNDED | Package versions, rollback policy and blueprint compatibility classes are enforced; arbitrary future state-schema migration is not claimed. |
| 30 | Live native VM | PASS | Persistent state, signed loading, stepping, graph changes, swap events, snapshots, storage, resume and replay operate in `vinevm`. |
| 31 | Native device access | PASS | Typed capability endpoints for the logical hardware ring; display/input are exercised. |
| 32 | Native graphics presentation | BOUNDED | Deterministic forward renderer and capability-gated PPM presentation are real; hardware Vulkan rendering is HW-PENDING. |
| 33 | x86 runtime compatibility | BOUNDED | Raw/ELF arithmetic subset crystallizes into Vine graphs; CFG/memory/unsupported behavior fails closed. Universal Linux/game execution is not claimed. |
| 34 | Forward-recursive execution | PASS | Bounded parent-to-child graph execution, authority narrowing and cycle rejection are exercised. |
| 35 | Security model | PASS | Capability, stale state, replay, bounds, tamper, extreme-value budget underflow and invalid-input gates plus source audit. |
| 36 | Cryptographic audit | PASS | Canonical identity, Merkle tamper sensitivity, Ed25519 package/placement signatures, trust, revocation and rollback gates. |
| 37 | Adversarial tests | PASS | Malformed graph, package tamper, snapshot tamper, stale epoch, replay nonce, incompatible blueprint, capacity and unsupported x86 cases. |
| 38 | Equivalence tests | PASS | Identical logical graph result under multiple diversified placements, source-order-invariant placement/snapshot/persistence, plus deterministic frame/state checks. |
| 39 | Performance and energy | BOUNDED | Real scheduler timing and deterministic work counters are measured; physical Joules are only reported when a host counter exists. |
| 40 | Legal/clean-room rules | PASS | New v2 source is original clean-room code; no copied kernel/emulator/driver/microcode/FPGA IP source; third-party host dependency documented. |
| 41 | Release structure | PASS | Numbered subsystem directories, preserved baseline, reports, component ZIPs, checksums and verifier. |
| 42 | Final acceptance | BOUNDED | All 78 software/reference gates, sanitizer checks, deterministic build/run checks, clean packaging and fresh extraction are required. Physical FPGA synthesis/timing/energy, real Vulkan acceleration and universal x86 remain outside evidence and therefore are not falsely marked complete. |
