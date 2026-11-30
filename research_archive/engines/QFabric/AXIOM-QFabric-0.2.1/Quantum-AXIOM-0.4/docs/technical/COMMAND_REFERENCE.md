# Command reference

All commands below use the extracted Linux application directory as the working directory. [The operating guide](../GETTING_STARTED.md) contains the startup path. The native packet, state and history fields are defined in `engine/docs/MACHINE_ABI.md`; the language contract is in `engine/docs/ANF64.md` and `engine/docs/LANGUAGE.md`.

| Command | Input | Output | Source or contract |
|---|---|---|---|
| `bash VERIFY.sh` | Extracted app directory | Per file inventory check; signature check if a detached signature exists | `engine/security/VERIFY_RELEASE.sh` |
| `./bin/axiom doctor` | Host feature and file checks | Human readable environment report | `engine/bin/axiom` |
| `./bin/axiom selfhost` | Bundled source and compiler seed | Three checked native compiler generations | `engine/native/selfhost/build_selfhost.py`; `engine/docs/ANF64.md` |
| `./bin/axiom compile` | ANF64 on standard input | Binary seed or native image on standard output, according to source | `engine/native/selfhost/compiler.anf` |
| `./bin/axiom run` | Native seed on standard input | Complete history packet on standard output | `engine/native/machine/quantum_machine.anf` |
| `./bin/axiom history` | Complete history on standard input | Reversed history on standard output | `engine/native/machine/reverse_history.anf` |
| `./bin/axiom history seed` | Complete history on standard input | Original seed bytes | Same source and machine ABI |
| `./bin/axiom history next` | Executed history on standard input | Next seed with the final bank and retained entropy | Same source and machine ABI |
| `./bin/axiom dense-inspect FILE` | QVU1 binary | Inspected dense program | `engine/docs/DENSE_PACKET_ABI.md` |
| `./bin/axiom dense-run FILE` | QVU1 binary | Digital fixed point result | `engine/docs/LANGUAGE.md` |

Example with explicit files:

```sh
set -o pipefail
./bin/axiom compile < share/axiom/examples/Machine/entropy_seed_loop.anf > experiment.seed
./bin/axiom run < experiment.seed > experiment.history
./bin/axiom history < experiment.history > experiment.reverse.history
./bin/axiom history seed < experiment.reverse.history > restored.seed
cmp experiment.seed restored.seed
./bin/axiom history next < experiment.history > next.seed
```

These are binary streams. Discard a partial output when a command fails. The native machine refuses malformed admissions, fuel exhaustion, ownership and history violations with status 74. Hardware entropy unavailable or bounded retries exhausted returns 66, without a software fallback. See the ABI for exact rules. An inverse requires the full retained journal; final state alone is insufficient. The dense QVU1 profile is separate and does not consume this history format.
