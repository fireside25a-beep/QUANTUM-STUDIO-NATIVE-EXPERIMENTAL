all: cake_pb

cake_pb: basis_ffi.c cake_pb.S
	gcc basis_ffi.c cake_pb.S -o cake_pb

# To compile for native ARMv8 (replace gcc with your compiler)
#cake_pb_arm8: basis_ffi.c cake_pb_arm8.S
#	gcc basis_ffi.c cake_pb_arm8.S -o cake_pb

clean:
	rm -fv cake_pb

# The default static heap and stack sizes can be changed
# e.g., by passing CML_HEAP_SIZE and CML_STACK_SIZE
# at compile time.
# gcc basis_ffi.c cake_pb.S -o cake_pb -std=c99 \
	-DCML_HEAP_SIZE=65536 -DCML_STACK_SIZE=16384
