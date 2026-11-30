all: cake_pb_colour cake_pb_clique cake_pb_mclique \
	cake_pb_iso cake_pb_mcis cake_pb_mccis

cake_pb_colour: ../basis_ffi.c cake_pb_colour.S
	gcc ../basis_ffi.c cake_pb_colour.S -o cake_pb_colour

cake_pb_clique: ../basis_ffi.c cake_pb_clique.S
	gcc ../basis_ffi.c cake_pb_clique.S -o cake_pb_clique

cake_pb_mclique: ../basis_ffi.c cake_pb_mclique.S
	gcc ../basis_ffi.c cake_pb_mclique.S -o cake_pb_mclique

cake_pb_iso: ../basis_ffi.c cake_pb_iso.S
	gcc ../basis_ffi.c cake_pb_iso.S -o cake_pb_iso

cake_pb_mcis: ../basis_ffi.c cake_pb_mcis.S
	gcc ../basis_ffi.c cake_pb_mcis.S -o cake_pb_mcis

cake_pb_mccis: ../basis_ffi.c cake_pb_mccis.S
	gcc ../basis_ffi.c cake_pb_mccis.S -o cake_pb_mccis

clean:
	rm -fv cake_pb_colour cake_pb_clique cake_pb_mclique \
		cake_pb_iso cake_pb_mcis cake_pb_mccis

# The default static heap and stack sizes can be changed
# e.g., by passing CML_HEAP_SIZE and CML_STACK_SIZE
# at compile time.
# gcc basis_ffi.c cake_pb.S -o cake_pb -std=c99 \
	-DCML_HEAP_SIZE=65536 -DCML_STACK_SIZE=16384
