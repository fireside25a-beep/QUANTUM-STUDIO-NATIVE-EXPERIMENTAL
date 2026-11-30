# cake_pb_cnf

Note: The version of `cake_pb_cnf` here included here includes faster support
for dominance proofs.

The `cake_pb_cnf` files are built from the following repository versions

```
HOL4:   0ae7030322cdf2b0d46dc9d5503e2d5eae2fa726

CakeML: 15375c4eebab452ff9db08b511c4663bd9c8caa4

```

# Instructions

To use the checker on large proofs, you may wish to significantly increase the heap and stack sizes (to the limits on your machine).

This can be achieved by setting compile time flags, e.g., for 64GB heap and 16GB stack:

```
	gcc ../basis_ffi.c cake_pb_cnf.S -o cake_pb_cnf -std=c99 \
	-DCML_HEAP_SIZE=65536 -DCML_STACK_SIZE=16384
```

For other instructions and information, browse to the parent directory.
