#ifndef VINE_MERKLE_H
#define VINE_MERKLE_H
#include <stddef.h>
#include <stdint.h>
#define VINE_MERKLE_MAX_LEAVES 64u
int vine_merkle_root(const uint8_t *data, size_t size, size_t chunk_size, uint8_t out[32]);
#endif
