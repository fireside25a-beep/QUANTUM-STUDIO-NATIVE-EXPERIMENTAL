# DATS-M1 framework 1.5 validation

- Input archive inspected; its numbered native sources match the prior M1
  source baseline byte-for-byte.
- Version 1.5 adds an explicit deterministic data-tidy contract and vectors.
- Makerchip `top.tlv`: compiled and simulated successfully with SandPiper 1.14
  and Verilator 5.020; `Simulation PASSED!!!`; TLV exit code 0.
- Ten embedded regression cases and A-H architecture checks are self-checking.
- Makerchip Fabric visualization renders successfully.
- Adapter exact-one logic rejects both two-rail and three-rail inputs; no XOR
  parity validation remains.
- Standalone SystemVerilog testbench is assertion-complete but not claimed as
  locally simulated because no HDL simulator is installed here.
- Native C11 framework core builds with strict GCC warnings and passes graph,
  cycle-rejection, bounds, generation, scrubbing, and stale-handle tests.
- Native VM runner builds and passes deterministic crystal execution tests.
- Native forward renderer builds and produces a deterministic P6 frame with
  triangle rasterization; its output-size and header checks pass.
- x86 ingester builds and passes accepted-subset and unsupported-opcode
  rejection tests.
- AddressSanitizer/UBSan run passes with leak scanning disabled; the container
  prevents LeakSanitizer from reading `/proc`, so a leak-scan pass is not
  claimed.
- Release excludes `__MACOSX` and AppleDouble metadata and includes hashes.
- The release status is explicit: this is a working native-dataflow foundation
  with executable core/VM/ingester/renderer components, not a falsely labeled
  finished bootable OS or universal x86 runtime.
