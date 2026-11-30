#include "placement_artifact.h"
#include "../02_CANONICAL_FORMAT/canonical.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/crypto_identity.h"
#include <string.h>

static void put32buf(uint8_t *buf, size_t *n, uint32_t v) {
    buf[(*n)++] = (uint8_t)v;
    buf[(*n)++] = (uint8_t)(v >> 8);
    buf[(*n)++] = (uint8_t)(v >> 16);
    buf[(*n)++] = (uint8_t)(v >> 24);
}

static int placement_hash(const vine_placement *p, uint8_t out[32]) {
    uint8_t buf[4 + 8 + 4 + VINE_MAX_CELLS * 4];
    size_t n = 0;
    uint32_t i;
    if (!p || !out || p->cell_count > VINE_MAX_CELLS) return VINE_ERR_BAD;
    put32buf(buf, &n, p->cell_count);
    for (i = 0; i < 8; ++i) buf[n++] = (uint8_t)(p->seed_commitment >> (8u * i));
    put32buf(buf, &n, p->routing_cost);
    for (i = 0; i < p->cell_count; ++i) put32buf(buf, &n, p->logical_to_physical[i]);
    return vine_sha256(buf, n, out) == 0 ? VINE_OK : VINE_ERR_BAD;
}

static int graph_hash(const vine_graph *g, uint8_t out[32]) {
    char canonical[VINE_CANONICAL_MAX];
    size_t n;
    if (vine_graph_canonical(g, canonical, sizeof(canonical), &n) != VINE_OK) return VINE_ERR_BAD;
    return vine_sha256(canonical, n, out) == 0 ? VINE_OK : VINE_ERR_BAD;
}

static void signing_data(const vine_placement_artifact *a, uint8_t out[116]) {
    size_t n = 0;
    uint32_t values[3] = {a->version, a->contract_version, a->verification_bitmap};
    unsigned i, j;
    for (j = 0; j < 3; ++j) for (i = 0; i < 4; ++i) out[n++] = (uint8_t)(values[j] >> (8u * i));
    memcpy(out + n, a->device_identity, 32); n += 32;
    memcpy(out + n, a->logical_graph_hash, 32); n += 32;
    memcpy(out + n, a->placement_hash, 32); n += 32;
    for (i = 0; i < 8; ++i) out[n++] = (uint8_t)(a->seed_commitment >> (8u * i));
}

int vine_placement_artifact_create(vine_placement_artifact *a, const vine_graph *g,
                                   const vine_placement *p, const uint8_t dev[32],
                                   uint32_t contract_version, uint32_t verification_bitmap,
                                   const uint8_t pub[32], const uint8_t priv[32]) {
    uint8_t msg[116];
    if (!a || !g || !p || !dev || !pub || !priv || contract_version == 0 || verification_bitmap == 0 ||
        vine_placement_validate(g, p) != VINE_OK) return VINE_ERR_BAD;
    memset(a, 0, sizeof(*a));
    a->version = 1;
    a->contract_version = contract_version;
    a->verification_bitmap = verification_bitmap;
    memcpy(a->device_identity, dev, 32);
    memcpy(a->signer_public_key, pub, 32);
    a->seed_commitment = p->seed_commitment;
    if (graph_hash(g, a->logical_graph_hash) != VINE_OK || placement_hash(p, a->placement_hash) != VINE_OK) return VINE_ERR_BAD;
    signing_data(a, msg);
    return vine_ed25519_sign(priv, msg, sizeof(msg), a->signature) == 0 ? VINE_OK : VINE_ERR_SIGNATURE;
}

int vine_placement_artifact_verify(const vine_placement_artifact *a, const vine_graph *g,
                                   const vine_placement *p, uint32_t required_bitmap) {
    uint8_t msg[116], gh[32], ph[32];
    if (!a || !g || !p || a->version != 1 || a->contract_version == 0 ||
        (a->verification_bitmap & required_bitmap) != required_bitmap || a->seed_commitment != p->seed_commitment) return VINE_ERR_BAD;
    if (graph_hash(g, gh) != VINE_OK || placement_hash(p, ph) != VINE_OK ||
        memcmp(gh, a->logical_graph_hash, 32) != 0 || memcmp(ph, a->placement_hash, 32) != 0) return VINE_ERR_SIGNATURE;
    signing_data(a, msg);
    return vine_ed25519_verify(a->signer_public_key, msg, sizeof(msg), a->signature) == 0 ? VINE_OK : VINE_ERR_SIGNATURE;
}
