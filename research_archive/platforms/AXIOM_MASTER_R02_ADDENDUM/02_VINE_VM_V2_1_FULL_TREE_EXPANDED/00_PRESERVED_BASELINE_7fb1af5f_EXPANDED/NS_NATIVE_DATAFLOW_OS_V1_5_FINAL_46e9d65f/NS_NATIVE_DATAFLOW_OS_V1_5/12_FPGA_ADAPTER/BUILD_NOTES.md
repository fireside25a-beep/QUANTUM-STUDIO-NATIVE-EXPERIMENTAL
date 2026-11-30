# Adapter Build Notes

The workspace did not contain `iverilog`, Verilator, Yosys, or GHDL during this build. The SystemVerilog source and testbench were therefore checked structurally and by independent signal-path inspection, but no simulator result is claimed here.

The missing simulator is an environment capability, not a DATS design failure. The testbench is complete and ready for an IEEE-compatible simulator. The DATS semantics do not depend on the simulator vendor.

The Makerchip benchmark in `../MAKERCHIP/top.tlv` was compiled and simulated
with SandPiper 1.14 and Verilator 5.020: `Simulation PASSED!!!`, exit code 0.
The standalone adapter remains source-checked here because no local HDL
simulator is installed in this packaging environment.
