# Boot interface alternatives reviewed (16 Nov 2026)

- UEFI 2.10 GOP and ExitBootServices: https://uefi.org/specs/UEFI/2.10/12_Protocols_Console_Support.html ; https://uefi.org/specs/UEFI/2.10/07_Services_Boot_Services.html . The GOP can expose a framebuffer; UEFI handoff is still firmware-dependent.
- Limine protocol: https://github.com/Limine-Bootloader/limine-protocol/blob/trunk/PROTOCOL.md . Freestanding programs can receive memory and framebuffer descriptions, but its normal executable/ABI handoff does not automatically provide first-party HyperTP semantic execution.
- HyperTP R0.1 uses fixed BIOS/VGA for a testable narrow transport; this is not a target UX/driver plan for modern machines.
