# Native boot architecture and evidence boundary

`AXIOM ANF64 source -> ANF compiler/seed -> QISA/QFabric native ELF` is retained in the untouched canonical foundation. QFabric itself is **not yet freestanding**: its process/IPC/input/output syscalls have not been replaced. `Vine HyperTP .htp -> build-time seed compiler -> native 16-bit generated instructions -> raw BIOS boot image` is the existing R0.1 bounded boot lane, extended here with a **separate** control monitor.

The new connection is **QFabric journal receipt -> strict QSTUDIO QJ1 parser at build time -> QFCP1 immutable 24-byte capsule -> BIOS read-only image -> native assembly CRC16 checker -> native VGA monitor.** It is a real native read-only *evidence interface*, not a claim that quantum gates executed inside the boot image. QFCP1 uses CRC16-CCITT as accidental-corruption detection, not cryptographic authentication; SHA-256 of the source receipt is pinned in the inventory.

## Trust and isolation

* Guest contains no Linux system calls, filesystem implementation, networking stack, or host disk access. The bootstrap issues only BIOS INT 13h **read** and BIOS INT 10h video mode initialization. Control code invokes only BIOS INT 16h keyboard and BIOS INT 10h video; VGA draws to fixed guest framebuffer. These are legacy firmware interfaces, not an assertion of independent security from firmware.
* This image does not implement paging, IOMMU, protected mode, CPU privilege isolation, signed boot chain, UEFI GOP, or a vetted quantum hardware connection. **DO NOT run directly on physical machines or writable media.**
* Boot is not proven in QEMU or on hardware in the current environment. Use only an opt-in QEMU TCG offline disposable sandbox with readonly virtual floppy and no host file share, networking, or device passthrough.
* Demonstrable native operation in this release is compilation to 16-bit machine instructions, capability/transfer bytecode-free native code, capsule validation and bounded VGA/keyboard routines. Actual boot/framebuffer execution awaits emulator testing.

## Next required gates for complete bare-metal QFabric

1. First-party ANF64 compiler/linker emits a freestanding binary for a specified 64-bit CPU handoff ABI, without Linux syscalls.
2. HyperTP boot code enters 64-bit mode with page tables, protected stack and restricted memory map, then loads/verifies actual QFabric code; the 16-bit VGA module alone cannot load the existing ELF64 CPU engine.
3. Replace `mmap`, `fork`, `wait4`, `read`/`write`, entropy command ring and exit services with capability-bounded native services; preserve RDSEED gating and journal semantics.
4. Program ABI and end-to-end binary handshake from QISA to VM to UI; test fresh native results, not only stored receipts.
5. QEMU isolated boot and video capture; negative corruption tests, independent mathematical witnesses, then external safety review before hardware.
