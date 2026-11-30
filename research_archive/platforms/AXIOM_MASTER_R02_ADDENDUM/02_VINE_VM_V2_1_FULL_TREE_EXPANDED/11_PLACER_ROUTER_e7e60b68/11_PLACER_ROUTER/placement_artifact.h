#ifndef VINE_PLACEMENT_ARTIFACT_H
#define VINE_PLACEMENT_ARTIFACT_H
#include "placer_router.h"
#include <stdint.h>

typedef struct {
    uint32_t version;
    uint32_t contract_version;
    uint32_t verification_bitmap;
    uint8_t device_identity[32];
    uint8_t logical_graph_hash[32];
    uint8_t placement_hash[32];
    uint64_t seed_commitment;
    uint8_t signer_public_key[32];
    uint8_t signature[64];
} vine_placement_artifact;

int vine_placement_artifact_create(vine_placement_artifact *a, const vine_graph *g,
                                   const vine_placement *p, const uint8_t device_identity[32],
                                   uint32_t contract_version, uint32_t verification_bitmap,
                                   const uint8_t signer_public_key[32], const uint8_t signer_private_seed[32]);
int vine_placement_artifact_verify(const vine_placement_artifact *a, const vine_graph *g,
                                   const vine_placement *p, uint32_t required_verification_bitmap);
#endif
