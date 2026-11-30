# Acceptance register (not a claim of full completion)

| Gate | Required evidence | Current status |
|---|---|---|
| ANF64 self-hosting + QISA | Original signed native release + tests | Retained foundation (historical) |
| QFabric host-native | Existing x86-64 ELF CPU-QISA execution | Retained foundation (historical) |
| HyperTP R0.1 standalone native boot | Raw boot sector + cell execution + VGA | Compiled, static-tested; not booted |
| HyperTP R0.2 control console | Assembly VGA/BIOS keyboard, 3 pages | Compiled, static checks; not booted |
| QFabric receipt bridge | QJ1 validated and packed, CRC16 on boot | Generated + static negative tests; not booted |
| QFabric gates without Linux | Full QISA execution in freestanding machine | NOT COMPLETE |
| Full Vine VM capabilities | Capability memory, rollback, blueprints, cryptographic identity | NOT COMPLETE |
| Protected modern framebuffer | Memory-map-validated GOP + display only | NOT COMPLETE |
| Independent emulator video | QEMU TCG no host devices, screenshot hash | NOT RUN (no QEMU available) |
| Real-hardware deployment | Board-specific boot chain, privilege / device audit | NOT AUTHORIZED |

No completed-gate status is inferred from files that merely compile.
