# Native canonical integration

Run commands from the assembled research root on a Linux x86-64 machine supporting the original native ABI and required CPU features. Original sources remain in their respective research, engine and platform trees. The controller creates a new session and refuses to overwrite an existing one.

```sh
./canonical_studio/bin/studio_session.x86_64
./canonical_studio/bin/studio_console.x86_64
python canonical_studio/verification/qualify.py .
```

The native controller is a real static executable built from assembly. The quantum engine executes native QISA/ANF64 sources and existing target-specific binaries. The console displays the native RGB output and graph inspection. Archive a completed session under another name before requesting a new run. No background service is required.

The measured signed hardware event graph is constructed after the native machine selects and executes the next spin stage; Vine does not choose the algorithm. The measured handoff is a classical record, not a coherent state conversion. The signed graph's output must equal the already-selected mode for transport qualification.

## Source build

```sh
python canonical_studio/native/build_qisa.py . canonical_studio
python canonical_studio/native/build_repair.py . canonical_studio
python canonical_studio/ports/build_misa.py /path/to/ld.lld
python canonical_studio/native/build_studio.py canonical_studio
gcc -no-pie canonical_studio/native/studio_console.S -o canonical_studio/bin/studio_console.x86_64
```

The Vine adapter links the unmodified original Vine v2.1 library (OpenSSL crypto dependency). Build that library with its original Makefile and link the adapter with `gcc -no-pie native/vine_studio.S build/vine/libvine.a -lcrypto`. The existing build object collection and compiled native adapter are preserved. The MISA LLVM IR is built using installed LLVM 19; the portable kernels have native ELF outputs for x86-64, AArch64 and RV64. The latter two are compiled kernels, not qualified complete bare-metal ports.

## Experimental witness generator

```sh
python canonical_studio/native/experimental_generator.py . canonical_studio/inputs/experimental_peelable.json experiment
./experiment/generated.x86_64 > experiment/result.qfr
```

The signed-triple compiler finds a reverse leaf order, generates exact native gates with no witness input and refuses non-peelable or unsupported inputs. The checker is independent from the generator. The implemented exact profile accepts up to eight positions; the mathematical theorem is not limited to that width.

## External qualification

See the English Theoretical Direction Book for precise definitions, claims and evidence. The certificate script accepts actual CaDiCaL and CakeLPR binary paths, and the boot interpreter independently executes the real-mode guest image. The four-state simulator/synthesis script is independent of the production quantum path. The formal source includes Lean 4.19 and a separately exported Lean 4.36 prelude; the scope of each check is stated in the book.

Use a real Bochs installation with matching BIOS and VGA ROMs for a separate full-system boot. A generated read-only capsule image from either archived branch can be passed to its floppy-image configuration. The bounded interpreter results are not Bochs results. No target hardware or physical quantum device is claimed.
