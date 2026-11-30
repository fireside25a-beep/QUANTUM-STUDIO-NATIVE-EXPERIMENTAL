# Native dataflow VM boundary

The VM boundary is deliberately separate from the native guest. It owns host
translation, capability mediation, virtual time, snapshots, and replay. The
guest remains a pure dataflow graph; no Unix or Windows ABI is exposed to it.
The x86 ingester currently accepts only the documented bounded instruction
subset and rejects all other opcodes with a diagnostic.
