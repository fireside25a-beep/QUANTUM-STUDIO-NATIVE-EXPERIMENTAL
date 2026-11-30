all: cake_pb_wcnf cake_pb_cnf

cake_pb_wcnf: ../basis_ffi.c cake_pb_wcnf.S
	gcc ../basis_ffi.c cake_pb_wcnf.S -o cake_pb_wcnf

cake_pb_cnf: ../basis_ffi.c cake_pb_cnf.S
	gcc ../basis_ffi.c cake_pb_cnf.S -o cake_pb_cnf

clean:
	rm -fv cake_pb_wcnf cake_pb_cnf

# The default static heap and stack sizes can be changed
# e.g., by passing CML_HEAP_SIZE and CML_STACK_SIZE
# at compile time.
# gcc basis_ffi.c cake_pb.S -o cake_pb -std=c99 \
	-DCML_HEAP_SIZE=65536 -DCML_STACK_SIZE=16384
