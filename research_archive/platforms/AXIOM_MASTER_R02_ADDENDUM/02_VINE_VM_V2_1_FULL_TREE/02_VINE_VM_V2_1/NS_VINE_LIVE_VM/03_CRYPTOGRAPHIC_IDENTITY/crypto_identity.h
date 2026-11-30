#ifndef VINE_CRYPTO_IDENTITY_H
#define VINE_CRYPTO_IDENTITY_H
#include <stddef.h>
#include <stdint.h>
int vine_sha256(const void *data, size_t len, uint8_t out[32]);
int vine_ed25519_generate(uint8_t pub[32], uint8_t priv[32]);
int vine_ed25519_sign(const uint8_t priv[32], const void *data, size_t len, uint8_t sig[64]);
int vine_ed25519_verify(const uint8_t pub[32], const void *data, size_t len, const uint8_t sig[64]);
void vine_hex32(const uint8_t in[32], char out[65]);
#endif
