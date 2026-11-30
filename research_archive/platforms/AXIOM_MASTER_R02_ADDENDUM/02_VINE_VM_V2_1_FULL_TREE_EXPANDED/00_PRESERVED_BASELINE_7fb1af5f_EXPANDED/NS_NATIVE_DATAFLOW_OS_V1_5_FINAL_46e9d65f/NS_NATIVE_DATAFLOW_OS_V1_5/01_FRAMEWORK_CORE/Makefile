CC ?= cc
CFLAGS ?= -std=c11 -O2 -Wall -Wextra -Werror -pedantic
.PHONY: all test clean
all: test
test: nsdf_test
	./nsdf_test
nsdf_test: src/nsdf.c src/nsdf.h tests/test_nsdf.c
	$(CC) $(CFLAGS) -Isrc src/nsdf.c tests/test_nsdf.c -o $@
clean:
	rm -f nsdf_test
