CC ?= cc
CFLAGS ?= -std=c11 -O2 -Wall -Wextra -Werror -pedantic
.PHONY: all test clean
all: ns_render
ns_render: ns_render.c
	$(CC) $(CFLAGS) $< -o $@
test: ns_render
	./ns_render frame.ppm
	test "$$(head -c 2 frame.ppm)" = P6
	test "$$(wc -c < frame.ppm)" -eq 12301
	rm -f frame.ppm
	@echo 'native forward renderer tests passed'
clean:
	rm -f ns_render frame.ppm
