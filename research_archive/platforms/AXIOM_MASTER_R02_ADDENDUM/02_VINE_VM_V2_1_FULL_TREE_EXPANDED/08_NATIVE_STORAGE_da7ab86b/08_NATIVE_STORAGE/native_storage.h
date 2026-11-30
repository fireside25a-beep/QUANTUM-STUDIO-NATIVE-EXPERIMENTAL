#ifndef VINE_NATIVE_STORAGE_H
#define VINE_NATIVE_STORAGE_H
#include "../01_VINE_IR/vine_ir.h"
#include <stddef.h>
#include <stdint.h>

#define VINE_STORE_OBJECTS 64u
#define VINE_STORE_BYTES 512u

typedef struct {
    uint8_t used;
    uint8_t digest[32];
    uint32_t version;
    uint32_t size;
    uint32_t capability;
    uint8_t data[VINE_STORE_BYTES];
} vine_store_object;
typedef struct { vine_store_object objects[VINE_STORE_OBJECTS]; uint32_t count; } vine_store;

void vine_store_init(vine_store *s);
int vine_store_validate(const vine_store *s);
int vine_store_put(vine_store *s, const void *data, size_t size, uint32_t version, uint32_t capability, uint8_t digest_out[32]);
int vine_store_get(const vine_store *s, const uint8_t digest[32], uint32_t capability, void *out, size_t cap, size_t *out_size);
int vine_store_save(const vine_store *s, const char *path);
int vine_store_load(vine_store *s, const char *path);
#endif
