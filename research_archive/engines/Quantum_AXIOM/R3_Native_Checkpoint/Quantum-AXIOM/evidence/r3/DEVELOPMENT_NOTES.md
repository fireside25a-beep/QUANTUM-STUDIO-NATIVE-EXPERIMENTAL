# Native compatibility development record

During initial execution, three defects were found and fixed before acceptance:

1. The source emitter initially wrote multiple bytes on one `db` line. ANF64 requires one byte per directive. The native bootstrap refused the input; the emitter now produces valid individual directives.
2. A memory-field helper reused the register holding the checksum/copy source pointer. The native packet ABI correctly refused the bad checksum. The helper now uses a separate scratch register. Complete old-packet byte comparisons and independent numerical execution pass.
3. Signed operand parsing could reinterpret an unsigned value above INT64_MAX as a negative phase. Positive signed operands now have an explicit INT64_MAX bound; the negative magnitude bound is separately enforced. The adversarial corpus includes the former alias.

No existing engine source or test was modified to obtain acceptance. Temporary development outputs were not represented as passing artifacts. The final native source files, compiler binary and test receipt identify the accepted implementation.
