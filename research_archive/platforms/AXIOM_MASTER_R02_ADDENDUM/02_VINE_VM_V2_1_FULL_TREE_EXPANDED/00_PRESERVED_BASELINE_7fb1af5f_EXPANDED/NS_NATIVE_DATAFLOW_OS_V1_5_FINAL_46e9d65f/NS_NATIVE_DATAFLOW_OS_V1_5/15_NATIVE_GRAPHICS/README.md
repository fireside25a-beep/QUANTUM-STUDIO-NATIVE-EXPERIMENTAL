# Native graphics dataflow boundary

Graphics are represented as dependency graphs: scene, geometry, material,
visibility, compute, synchronization, and present dependencies. Host display
and GPU APIs are adapters only. A future Vulkan/SDL2 backend must pass the
license, capability, synchronization, and reproducibility audits before it is
enabled.
