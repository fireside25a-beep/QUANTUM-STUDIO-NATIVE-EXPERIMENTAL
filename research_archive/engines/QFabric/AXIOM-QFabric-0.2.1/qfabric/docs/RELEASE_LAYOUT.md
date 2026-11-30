# Directory structure

```
AXIOM-QFabric-0.2.1/
├── README_FIRST.md
├── Quantum-AXIOM-0.4/           # preserved source, signed foundation, IQFT, SpinLiquid, Resonance, earlier 56q work
├── EVALUATOR_CORRECTED/         # historical third-party mathematical references, optional
├── qfabric/
│   ├── native/
│   │   ├── anf_qfabric_compiler.anf
│   │   ├── qfabric_runtime.anf
│   │   ├── qfabric_storage.anf
│   │   ├── exact_gates_qfabric.anf
│   │   ├── exact_measurement_qfabric.anf
│   │   ├── tableau_adapted.anf
│   │   └── programs/
│   │       ├── teleport_cpu_feedforward_qisa.anf
│   │       └── teleport_phase_cpu_feedforward_qisa.anf
│   ├── bin/                       # exactly 9 canonical native ELF exports
│   ├── build/                     # deterministic source combinations, native compiler products
│   ├── tests/                     # optional independent external math oracles
│   ├── provenance/                # original pins and preserved duplicate historic ELF names
│   ├── evidence/                  # original 0.1/0.2 checkpoints
│   ├── release/
│   │   ├── logs/                   # current and historical qualification
│   │   ├── results/                # measured branch outputs
│   │   ├── native_qisa/            # native-only test source/executable/output corpus
│   │   └── manifests/             # SHA-256 all payloads, machine/readiness accounting
│   ├── BUILD_NATIVE.sh
│   ├── REBUILD_ALL_NATIVE.sh
│   ├── VERIFY_NATIVE_QISA_ONLY.sh
│   ├── VERIFY_NATIVE_ONLY.sh
│   ├── VERIFY_ALL.sh               # default: native-only
│   └── VERIFY_EXTERNAL_ORACLES.sh  # explicitly optional external evaluator
└── provenance/                    # legacy 0.2 fork reference
```
