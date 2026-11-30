# Final software security audit

The release promotion gate requires 78/78 executable software acceptance gates, strict C11 compilation, ASan/UBSan execution, source/privacy scanning, cross-compiler validation, repeat-build identity, component ZIP integrity, and a fresh-extraction rebuild.

The final two regression gates specifically verify that canonical-equivalent source permutations produce identical placement/snapshot/persistent VM state and that recursive resource accounting rejects extreme unsigned underflow attempts without mutating the remaining budget.

Physical FPGA timing closure, physical reconfiguration timing, hardware Joules, hardware Vulkan rendering, and universal x86/Linux-game compatibility are not claimed by this software/reference release.
