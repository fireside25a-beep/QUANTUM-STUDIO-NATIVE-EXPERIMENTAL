#ifndef VINE_TRUST_POLICY_H
#define VINE_TRUST_POLICY_H
#include "signed_package.h"
#include <stdint.h>
#define VINE_TRUST_KEYS 32u

typedef struct {
    uint8_t used;
    uint8_t public_key[32];
    uint32_t minimum_package_version;
    uint8_t revoked;
} vine_trust_key;
typedef struct { vine_trust_key keys[VINE_TRUST_KEYS]; uint32_t count; } vine_trust_store;
void vine_trust_init(vine_trust_store *s);
int vine_trust_add(vine_trust_store *s, const uint8_t public_key[32], uint32_t minimum_package_version, uint16_t *out_index);
int vine_trust_revoke(vine_trust_store *s, uint16_t index);
int vine_trust_verify_package(const vine_trust_store *s, const vine_signed_package *p,
                              uint32_t available_capabilities, uint32_t verifier_version);
#endif
