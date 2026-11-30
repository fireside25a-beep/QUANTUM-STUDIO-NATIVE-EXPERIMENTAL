all: cake_pb_cp

cake_pb_cp: ../basis_ffi.c cake_pb_cp.S
	gcc ../basis_ffi.c cake_pb_cp.S -o cake_pb_cp

clean:
	rm -fv cake_pb_wcp cake_pb_cp

# The default static heap and stack sizes can be changed
# e.g., by passing CML_HEAP_SIZE and CML_STACK_SIZE
# at compile time.
# gcc basis_ffi.c cake_pb.S -o cake_pb -std=c99 \
	-DCML_HEAP_SIZE=65536 -DCML_STACK_SIZE=16384
