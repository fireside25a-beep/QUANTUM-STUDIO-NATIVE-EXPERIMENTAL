# Native VM interface

The v2.1 native C interface adds safe state inspection and persistent single-step execution without adding a guest ABI, shell dependency, or hidden host authority.

```sh
make all
mkdir -p demo_out
./build/vinevm demo demo_out
./build/vinevm inspect demo_out/vine_state.bin
./build/vinevm step demo_out/vine_state.bin 11 demo_out/vine_state_next.bin
./build/vinevm inspect demo_out/vine_state_next.bin
```

`inspect` validates the complete state and its trailing SHA-256 digest before reporting version, logical time, graph identity, history, event/snapshot/storage counts, blueprints, and outputs. `step` accepts only a complete signed 32-bit integer, runs one deterministic transition, and writes a separately validated persistent state. Existing `resume` remains non-persistent.

Malformed numbers, overflow, truncated or tampered states, failed execution, and failed persistence return non-zero status. The regression test is `tools/test_native_interface.sh`.
