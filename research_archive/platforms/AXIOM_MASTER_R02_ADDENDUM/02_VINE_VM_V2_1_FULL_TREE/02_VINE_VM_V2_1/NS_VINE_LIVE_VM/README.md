# NS Vine Live VM v2.1

This release is a clean-room C11 reference implementation of the VineComputing native dataflow runtime layered on the preserved DATS/NS v1.5 baseline.

## What is real in this release

- Fixed-capacity logical Vine IR with no guest-visible program counter, register file, thread model, or guest allocator.
- Deterministic canonical graph serialization, SHA-256 identities, Merkle roots, Ed25519-signed packages, publisher trust/revocation, rollback protection, and explicit signature-algorithm identifiers.
- Capability-checked memory with generation handles, release quarantine, scrubbing, bounds checks, and delayed reuse.
- Deterministic wave execution and bounded forward-recursive child-graph execution with authority narrowing and cycle rejection.
- Content-addressed native object storage.
- Micro-Blueprint registry, staged spatial paging, quiescence, epoch swaps, rollback, replay-token rejection, and double-buffered state transfer.
- Deterministic per-device logical placement diversity plus signed placement artifacts and equivalence checks.
- Persistent `VINEVM3` live VM state containing graph history, memory, storage, blueprints, spatial pager, hypervisor nonces, event stream, snapshots, and device counters, protected by a trailing SHA-256 integrity digest.
- Signed/trusted dynamic graph loading, live input events, blueprint swap events, snapshot/restore, deterministic replay across graph changes, and state resume.
- Capability-gated deterministic forward graphics presentation to PPM plus host SDL2/Vulkan runtime availability probing.
- Bounded raw/ELF x86 arithmetic crystallization into the native Vine graph. Unsupported control-flow and memory operands reject explicitly instead of being guessed.

## Build

```sh
make clean
make all
make test
```

The build uses strict C11 flags with warnings as errors. `make sanitize` runs the same core acceptance suite under AddressSanitizer and UndefinedBehaviorSanitizer. Leak scanning is intentionally disabled in the sanitizer target because the build environment used for this release blocks the required tracer path.

## Run the live VM

```sh
mkdir -p demo_out
./build/vinevm demo demo_out
./build/vinevm resume demo_out/vine_state.bin 11
./build/vinevm inspect demo_out/vine_state.bin
./build/vinevm step demo_out/vine_state.bin 11 demo_out/vine_state_next.bin
```

`inspect` validates and reports persistent state. `step` performs one deterministic transition and saves the resulting state separately. CLI integers are range-checked and must be consumed completely.

The demo performs signed graph loading, native wave execution, snapshot capture, Micro-Blueprint replacement, a second signed graph load, persistent storage, deterministic forward rendering, state serialization, reload, and replay verification.

## Important physical boundary

This release proves the software/reference semantics. It does not claim a synthesized FPGA bitstream, measured physical partial-reconfiguration timing, hardware Joules, a Vulkan GPU renderer, or universal x86/Linux-game compatibility. Those require real target hardware/backend integration. Unsupported x86 behavior fails closed.

The preserved v1.5 release is contained under `00_PRESERVED_BASELINE/` unchanged by v2 source development.
