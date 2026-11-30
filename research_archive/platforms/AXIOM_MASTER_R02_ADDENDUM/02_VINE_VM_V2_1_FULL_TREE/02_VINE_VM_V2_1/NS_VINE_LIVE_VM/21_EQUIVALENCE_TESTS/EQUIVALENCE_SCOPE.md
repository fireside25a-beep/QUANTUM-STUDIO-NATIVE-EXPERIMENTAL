# Equivalence scope

The software reference verifies that two distinct physical-slot permutations of the same logical Vine graph remain structurally valid and evaluate to the same logical result. It separately verifies deterministic persistence and deterministic forward-render frame hashes.

This is logical/reference equivalence. Physical place-and-route timing closure, board pin behavior, clock-domain closure, and real FPGA fault behavior require a selected target device and vendor-neutral or vendor-specific synthesis flow and are not fabricated by this release.
