CC ?= cc
CFLAGS ?= -std=c11 -O2 -Wall -Wextra -Werror -pedantic
.PHONY: all test clean
all: x86_ingest
x86_ingest: src/x86_ingest.c
	$(CC) $(CFLAGS) $< -o $@
test: x86_ingest
	printf '\220\270\001\000\000\000\001\330\303' > valid.bin
	./x86_ingest valid.bin | grep -q CRYSTALLIZE_ACCEPTED_SUBSET
	printf '\377' > invalid.bin
	if ./x86_ingest invalid.bin >/dev/null 2>&1; then exit 1; fi
	rm -f valid.bin invalid.bin
	@echo 'x86 crystallizer tests passed'
clean:
	rm -f x86_ingest valid.bin invalid.bin
