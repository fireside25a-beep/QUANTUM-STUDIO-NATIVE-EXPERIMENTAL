# DATS Native Machine Release Audit

## Artifact identity

This release is reconstructed from the attached `DATS_NATIVE_MACHINE_M1 2`
source and extended with explicit phase 10 timing and hazard rules, phase 11
transaction and trace validation, and phase 12 adapter obligations.

The previously reported package
`DATS_COMPLETE_12_PHASE_NATIVE_MACHINE_20260826.zip` is not present in the
accessible workspace or retained file archive. Its reliable forensic traces
are limited to the filename, the reported SHA256
`4e9b2c62fbe12f5c184b896b3e13d10774250fea97a44d0e495a6466dcf1ad56`, and the
feature list supplied in the conversation. No missing source file, manifest,
build log, execution trace, or simulator output from that package was found.
The feature list is therefore treated as an unverified historical claim, not
as evidence that the recovered M1 source contained those features.

## Native design boundary

The DATS files are the machine definition. They use semantic signals, coupled
crystals, incidence relations, action crystals, witnesses, waves, and named
results. They do not define numeric opcodes, fixed instruction widths, address
registers, program counters, byte fields, or imported x86, RISC V, Setun, or
other ternary instruction semantics.

SystemVerilog appears only under `12_FPGA_ADAPTER`. It is a physical carrier
adapter and testbench. It is not the DATS language, ISA, or machine model.

## Phase coverage

The package contains the ordered native construction from machine scope and
signal cells through geometry, operators, action crystals, state, finite
surreal structures, native assembly, machine programs, timing and hazards,
execution traces and finite validation, and the optional FPGA adapter.

## Verification status

The archive is structurally checked for the required files, named semantics,
and absence of macOS metadata in the release staging tree. The included
SystemVerilog testbench now has hard failing assertions and emits
`dats_m1_cell.vcd` for inspection by an IEEE compatible simulator.

This environment has no installed Icarus Verilog, Verilator, GHDL, or other
SystemVerilog simulator. Therefore this release does not claim a waveform or
simulator pass. The exact simulator command and expected cases are recorded in
`12_FPGA_ADAPTER/README.md`.

The absence of a simulator is an environment limitation, not a successful
hardware validation result. The native DATS files are a source specification
in a project defined syntax. This package does not contain a DATS parser,
compiler, synthesizable native machine, or proof that the declarative source
has been executed. Those would be separate implementation milestones.

## Findings corrected in this release

The package no longer implies that a cell level SystemVerilog test proves the
full native machine. The adapter currently tests four cases: positive join,
opposed relation conflict, invalid one-of-three input, and incomplete witness
propagation. The scheduler, transaction, rollback, retry, trace, and finite
matrix rules are present as native DATS specifications and validation vectors,
but are not claimed as hardware simulated results.
