# Build and run

Requirements used by this release:

- C11 compiler and `make`.
- OpenSSL 3.x `libcrypto` development interface for SHA-256 and Ed25519.
- POSIX `dlopen` for optional host graphics-library availability probing.

Commands:

```sh
make clean
make all
make test
make sanitize
```

Live demonstration:

```sh
mkdir demo_out
./build/vinevm demo demo_out
./build/vinevm resume demo_out/vine_state.bin 11
```

Performance/energy instrumentation:

```sh
./build/vine-performance
./build/vine-energy
```

The energy tool reports deterministic work counters and only reports Joules when the host exposes an appropriate hardware energy counter. It never fabricates an energy number.

For the x86 crystallizer:

```sh
./build/vine-x86 FILE
```

Accepted behavior is limited to the declared subset in `18_X86_CRYSTALLIZER/x86_crystallizer.c`. A rejection is an intentional safety result, not a successful compatibility claim.
