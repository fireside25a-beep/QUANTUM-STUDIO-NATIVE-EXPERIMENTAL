CC ?= cc
CFLAGS ?= -std=c11 -O2 -Wall -Wextra -Werror -pedantic
.PHONY: all test clean
all: nsvm
nsvm: nsvm.c ../01_FRAMEWORK_CORE/src/nsdf.c ../01_FRAMEWORK_CORE/src/nsdf.h
	$(CC) $(CFLAGS) -I../01_FRAMEWORK_CORE/src ../01_FRAMEWORK_CORE/src/nsdf.c nsvm.c -o $@
test: nsvm
	printf 'const 2\nconst 3\nadd 0 1\nmul 2 1\n' | ./nsvm | grep -q '^3=15$$'
	@echo 'native VM tests passed'
clean:
	rm -f nsvm
