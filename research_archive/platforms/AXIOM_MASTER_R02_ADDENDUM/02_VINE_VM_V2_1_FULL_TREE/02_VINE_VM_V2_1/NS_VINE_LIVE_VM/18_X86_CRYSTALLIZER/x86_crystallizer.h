#ifndef VINE_X86_CRYSTALLIZER_H
#define VINE_X86_CRYSTALLIZER_H
#include "../01_VINE_IR/vine_ir.h"
#include <stddef.h>
#include <stdint.h>

typedef struct {
    vine_graph graph;
    uint32_t decoded_instructions;
    uint32_t code_bytes;
    uint8_t container_kind; /* 0 raw, 1 ELF32, 2 ELF64 */
    uint8_t machine_kind;   /* 1 x86-32, 2 x86-64 */
    char rejection[96];
} vine_x86_crystal;

int vine_x86_crystallize_bytes(const uint8_t *file, size_t file_size, vine_x86_crystal *out);
int vine_x86_crystallize_file(const char *path, vine_x86_crystal *out);
#endif
