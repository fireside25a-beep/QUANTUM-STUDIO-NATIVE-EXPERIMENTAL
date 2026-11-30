# Implementation status

This release is a working native-dataflow research foundation, not a claim of
a finished bootable operating system. The following components are executable
and tested in this release:

- C11 dataflow graph core with deterministic evaluation, cycle rejection,
  bounds checks, generation handles, scrubbing, and stale-handle rejection.
- Deterministic native crystal runner for the documented graph format.
- Bounded x86 executable ingester for NOP, MOV r32/immediate, ADD EAX/EBX,
  RET, and short JMP/JZ, with explicit unsupported-opcode rejection.
- Deterministic forward triangle renderer producing a reproducible PPM frame.
- Repaired Makerchip DATS-M1 benchmark, previously verified with SandPiper and
  Verilator.

The complete native kernel, userland, GPU backend, and broad x86 instruction
coverage remain subsequent implementation milestones. They are not hidden
behind empty files or reported as complete here.
