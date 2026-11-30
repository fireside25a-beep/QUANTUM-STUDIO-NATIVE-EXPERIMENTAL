# License and clean-room audit

## v2 implementation

The v2 Vine source in directories `01_` through `18_`, the test suite, build scripts and audit scripts were produced as original clean-room implementation for this project. No Linux/Unix/Windows kernel source, QEMU/Rosetta/emulator core, Intel/AMD microcode, proprietary GPU driver source, vendor FPGA IP source, game source/assets, or copied third-party implementation is included.

## Preserved source

`00_PRESERVED_BASELINE/` is an immutable project baseline supplied/generated earlier in this project. It is separated from the new v2 implementation and retains its own provenance and terms.

## Host dependencies

- OpenSSL 3.x `libcrypto` is used through its public API for SHA-256 and Ed25519. OpenSSL 3.x is distributed under Apache License 2.0. No OpenSSL source or binary is bundled in this release.
- SDL2 and Vulkan are not compiled into the guest/runtime implementation. The graphics boundary only probes for their shared-library availability with `dlopen`. No SDL2, Vulkan loader, driver, header, source or binary is redistributed here.
- The normal C runtime/toolchain remains a host build boundary and is not a guest operating-system ABI.

No new public redistribution license for the user's project is asserted by this audit.
