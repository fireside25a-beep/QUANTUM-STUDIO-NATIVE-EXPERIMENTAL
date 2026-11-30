# Declared x86 crystallization scope

Accepted container forms: raw bytes, little-endian ELF32 x86 and ELF64 x86-64 executable `PT_LOAD` entry regions.

Implemented instruction semantics in the bounded linear subset include NOP, MOV r32 immediate, register-direct ADD/SUB/XOR, ADD EAX immediate, and RET. Register values are translated into versioned native graph dependencies.

Branches/calls that require a control-flow graph, memory operands that require a memory-effect graph, unsupported REX-prefix cases, malformed containers and unknown opcodes fail closed with explicit rejection strings. This release therefore does **not** claim arbitrary Linux executable or game compatibility.
