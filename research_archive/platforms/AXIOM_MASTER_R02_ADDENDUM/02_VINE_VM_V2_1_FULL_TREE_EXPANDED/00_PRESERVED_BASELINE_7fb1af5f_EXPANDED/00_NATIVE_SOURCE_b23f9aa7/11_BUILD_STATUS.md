# DATS-M1 Build Status

This directory is the first actual machine construction artifact, not a prose-only proposal. It contains the native DATS circuit source, signal alphabet, crystal geometry, operators, action units, machine state, surreal crystal operations, native assembly form, first machine programs, FPGA adapter preservation contract, and circuit test vectors.

The artifact is intentionally not translated into an existing HDL or host language. Such a translation would be a later physical-adapter phase and would not define the DATS machine.

The next concrete engineering gate is an independent circuit-simulator adapter that preserves the three DATS rails and all three coupled lattices. The adapter must be tested against the included vectors before any FPGA synthesis claim is made.

No GCC, Clang, Rust, C, Python, JavaScript, Verilog, VHDL, existing ISA, or binary machine model was used to construct this artifact.
