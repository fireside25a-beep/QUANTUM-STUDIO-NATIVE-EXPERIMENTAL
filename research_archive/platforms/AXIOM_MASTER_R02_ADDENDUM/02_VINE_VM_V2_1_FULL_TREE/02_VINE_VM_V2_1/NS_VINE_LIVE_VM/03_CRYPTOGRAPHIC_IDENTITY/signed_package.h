#ifndef VINE_SIGNED_PACKAGE_H
#define VINE_SIGNED_PACKAGE_H
#include "../01_VINE_IR/vine_ir.h"
#include <stddef.h>
#include <stdint.h>

enum { VINE_SIG_ED25519 = 1u };
typedef struct {
    uint32_t package_version;
    uint32_t signature_algorithm;
    uint32_t required_capabilities;
    uint32_t verifier_version;
    uint8_t graph_hash[32];
    uint8_t publisher_public_key[32];
    uint8_t signature[64];
    vine_graph graph;
} vine_signed_package;

int vine_package_sign(vine_signed_package *p, const vine_graph *g, uint32_t package_version,
                      uint32_t required_capabilities, uint32_t verifier_version,
                      const uint8_t publisher_public_key[32], const uint8_t publisher_private_seed[32]);
int vine_package_verify(const vine_signed_package *p, uint32_t available_capabilities, uint32_t verifier_version);
int vine_package_save(const vine_signed_package *p, const char *path);
int vine_package_load(vine_signed_package *p, const char *path);
#endif
