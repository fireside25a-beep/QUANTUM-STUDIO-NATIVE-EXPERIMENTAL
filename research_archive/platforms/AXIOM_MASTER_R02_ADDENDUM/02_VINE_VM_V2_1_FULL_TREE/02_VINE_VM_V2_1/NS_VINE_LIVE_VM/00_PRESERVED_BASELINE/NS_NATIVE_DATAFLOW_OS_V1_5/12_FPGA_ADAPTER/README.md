# DATS-M1 FPGA Adapter

This is the first circuit-level realization of the DATS-M1 semantics in an HDL. It is an adapter, not the definition of DATS.

The module uses separate physical carrier wires for the three DATS rails and separate wires for state, relation, and witness. The carrier is allowed to use ordinary digital simulation signals; DATS identity remains the coupled three-lattice object.

The testbench verifies positive join, opposed relation conflict, invalid
two-rail and three-rail inputs, and incomplete witness propagation. Invalid
input is unresolved and never coerced to neutral. Exact-one validation uses
widened sums rather than XOR parity.

Run from this directory with an IEEE compatible SystemVerilog simulator:

```text
iverilog -g2012 -s dats_m1_cell_tb -o dats_m1_cell.vvp dats_m1_cell.sv dats_m1_cell_tb.sv
vvp dats_m1_cell.vvp
```

The expected terminal result is `DATS-M1 adapter tests passed (5 cases); waveform=dats_m1_cell.vcd`.
The testbench writes a VCD waveform so the five adapter cases can be inspected
with a waveform viewer. A passing adapter test does not prove FPGA synthesis,
physical timing, or completeness of the native DATS machine; those require a
separate device and timing flow.

Run with an IEEE-compatible SystemVerilog simulator using `dats_m1_cell.sv` and `dats_m1_cell_tb.sv`. No compiler or host-language runtime is part of the DATS design.
