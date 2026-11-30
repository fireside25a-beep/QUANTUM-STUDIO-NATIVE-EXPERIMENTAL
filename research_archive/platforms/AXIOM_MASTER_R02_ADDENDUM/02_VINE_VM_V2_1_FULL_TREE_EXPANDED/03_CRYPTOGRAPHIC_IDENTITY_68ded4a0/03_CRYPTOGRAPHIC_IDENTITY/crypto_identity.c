#include "crypto_identity.h"
#include <openssl/evp.h>
#include <openssl/rand.h>
#include <string.h>

int vine_sha256(const void *data, size_t len, uint8_t out[32]) {
    EVP_MD_CTX *ctx = NULL;
    unsigned out_len = 0;
    int ok = 0;
    if (!data || !out) return -1;
    ctx = EVP_MD_CTX_new();
    if (!ctx) return -1;
    if (EVP_DigestInit_ex(ctx, EVP_sha256(), NULL) != 1) goto done;
    if (EVP_DigestUpdate(ctx, data, len) != 1) goto done;
    if (EVP_DigestFinal_ex(ctx, out, &out_len) != 1 || out_len != 32u) goto done;
    ok = 1;
done:
    EVP_MD_CTX_free(ctx);
    return ok ? 0 : -1;
}

int vine_ed25519_generate(uint8_t pub[32], uint8_t priv[32]) {
    EVP_PKEY *pkey = NULL;
    size_t pub_len = 32, priv_len = 32;
    int ok = 0;
    if (!pub || !priv) return -1;
    pkey = EVP_PKEY_Q_keygen(NULL, NULL, "ED25519");
    if (!pkey) return -1;
    if (EVP_PKEY_get_raw_public_key(pkey, pub, &pub_len) != 1 || pub_len != 32) goto done;
    if (EVP_PKEY_get_raw_private_key(pkey, priv, &priv_len) != 1 || priv_len != 32) goto done;
    ok = 1;
done:
    EVP_PKEY_free(pkey);
    return ok ? 0 : -1;
}

int vine_ed25519_sign(const uint8_t priv[32], const void *data, size_t len, uint8_t sig[64]) {
    EVP_PKEY *pkey = NULL;
    EVP_MD_CTX *ctx = NULL;
    size_t sig_len = 64;
    int ok = 0;
    if (!priv || !data || !sig) return -1;
    pkey = EVP_PKEY_new_raw_private_key_ex(NULL, "ED25519", NULL, priv, 32);
    if (!pkey) return -1;
    ctx = EVP_MD_CTX_new();
    if (!ctx) goto done;
    if (EVP_DigestSignInit(ctx, NULL, NULL, NULL, pkey) != 1) goto done;
    if (EVP_DigestSign(ctx, sig, &sig_len, data, len) != 1 || sig_len != 64) goto done;
    ok = 1;
done:
    EVP_MD_CTX_free(ctx);
    EVP_PKEY_free(pkey);
    return ok ? 0 : -1;
}

int vine_ed25519_verify(const uint8_t pub[32], const void *data, size_t len, const uint8_t sig[64]) {
    EVP_PKEY *pkey = NULL;
    EVP_MD_CTX *ctx = NULL;
    int rc = -1;
    if (!pub || !data || !sig) return -1;
    pkey = EVP_PKEY_new_raw_public_key_ex(NULL, "ED25519", NULL, pub, 32);
    if (!pkey) return -1;
    ctx = EVP_MD_CTX_new();
    if (!ctx) goto done;
    if (EVP_DigestVerifyInit(ctx, NULL, NULL, NULL, pkey) != 1) goto done;
    rc = EVP_DigestVerify(ctx, sig, 64, data, len) == 1 ? 0 : -1;
done:
    EVP_MD_CTX_free(ctx);
    EVP_PKEY_free(pkey);
    return rc;
}

void vine_hex32(const uint8_t in[32], char out[65]) {
    static const char h[] = "0123456789abcdef";
    size_t i;
    for (i = 0; i < 32; ++i) {
        out[i*2] = h[in[i] >> 4];
        out[i*2+1] = h[in[i] & 15u];
    }
    out[64] = '\0';
}
