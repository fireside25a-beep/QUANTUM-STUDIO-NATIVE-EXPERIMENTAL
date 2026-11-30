#include "native_storage.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/crypto_identity.h"
#include <stdio.h>
#include <string.h>

static void put32(FILE *f, uint32_t v) {
    uint8_t b[4] = {(uint8_t)v, (uint8_t)(v >> 8), (uint8_t)(v >> 16), (uint8_t)(v >> 24)};
    (void)fwrite(b, 1, sizeof(b), f);
}

static int get32(FILE *f, uint32_t *v) {
    uint8_t b[4];
    if (!f || !v || fread(b, 1, sizeof(b), f) != sizeof(b)) return -1;
    *v = (uint32_t)b[0] | ((uint32_t)b[1] << 8) | ((uint32_t)b[2] << 16) | ((uint32_t)b[3] << 24);
    return 0;
}

void vine_store_init(vine_store *s) {
    if (s) memset(s, 0, sizeof(*s));
}

int vine_store_validate(const vine_store *s) {
    uint32_t i, count = 0;
    uint8_t d[32];
    if (!s || s->count > VINE_STORE_OBJECTS) return VINE_ERR_BAD;
    for (i = 0; i < VINE_STORE_OBJECTS; ++i) {
        const vine_store_object *o = &s->objects[i];
        if (!o->used) continue;
        count++;
        if (o->version == 0 || o->size == 0 || o->size > VINE_STORE_BYTES || o->capability == 0) return VINE_ERR_BAD;
        if (vine_sha256(o->data, o->size, d) != 0 || memcmp(d, o->digest, 32) != 0) return VINE_ERR_REPLAY;
    }
    return count == s->count ? VINE_OK : VINE_ERR_BAD;
}

int vine_store_put(vine_store *s, const void *data, size_t size, uint32_t version,
                   uint32_t capability, uint8_t digest_out[32]) {
    uint8_t d[32];
    uint32_t i;
    if (!s || !data || size == 0 || size > VINE_STORE_BYTES || version == 0 || capability == 0) return VINE_ERR_BAD;
    if (vine_sha256(data, size, d) != 0) return VINE_ERR_BAD;
    for (i = 0; i < VINE_STORE_OBJECTS; ++i) {
        if (s->objects[i].used && memcmp(s->objects[i].digest, d, 32) == 0) {
            if (digest_out) memcpy(digest_out, d, 32);
            return VINE_OK;
        }
    }
    for (i = 0; i < VINE_STORE_OBJECTS; ++i) {
        if (!s->objects[i].used) {
            vine_store_object *o = &s->objects[i];
            memset(o, 0, sizeof(*o));
            o->used = 1;
            memcpy(o->digest, d, 32);
            o->version = version;
            o->size = (uint32_t)size;
            o->capability = capability;
            memcpy(o->data, data, size);
            s->count++;
            if (digest_out) memcpy(digest_out, d, 32);
            return VINE_OK;
        }
    }
    return VINE_ERR_LIMIT;
}

int vine_store_get(const vine_store *s, const uint8_t digest[32], uint32_t capability,
                   void *out, size_t cap, size_t *out_size) {
    uint32_t i;
    if (!s || !digest || !out || !out_size || vine_store_validate(s) != VINE_OK) return VINE_ERR_BAD;
    for (i = 0; i < VINE_STORE_OBJECTS; ++i) {
        if (s->objects[i].used && memcmp(s->objects[i].digest, digest, 32) == 0) {
            const vine_store_object *o = &s->objects[i];
            if ((capability & o->capability) != o->capability) return VINE_ERR_CAPABILITY;
            if (cap < o->size) return VINE_ERR_LIMIT;
            memcpy(out, o->data, o->size);
            *out_size = o->size;
            return VINE_OK;
        }
    }
    return VINE_ERR_BAD;
}

int vine_store_save(const vine_store *s, const char *path) {
    FILE *f;
    uint32_t i;
    if (!s || !path || vine_store_validate(s) != VINE_OK) return VINE_ERR_BAD;
    f = fopen(path, "wb");
    if (!f) return VINE_ERR_IO;
    if (fwrite("VSTORE2\0", 1, 8, f) != 8) { fclose(f); return VINE_ERR_IO; }
    put32(f, s->count);
    for (i = 0; i < VINE_STORE_OBJECTS; ++i) {
        if (s->objects[i].used) {
            const vine_store_object *o = &s->objects[i];
            if (fwrite(o->digest, 1, 32, f) != 32) { fclose(f); return VINE_ERR_IO; }
            put32(f, o->version);
            put32(f, o->size);
            put32(f, o->capability);
            if (fwrite(o->data, 1, o->size, f) != o->size) { fclose(f); return VINE_ERR_IO; }
        }
    }
    {
        int io_error = ferror(f) != 0;
        int close_error = fclose(f) != 0;
        if (io_error || close_error) return VINE_ERR_IO;
    }
    return VINE_OK;
}

int vine_store_load(vine_store *s, const char *path) {
    FILE *f;
    char magic[8];
    uint32_t count, i;
    int trailing;
    if (!s || !path) return VINE_ERR_BAD;
    f = fopen(path, "rb");
    if (!f) return VINE_ERR_IO;
    if (fread(magic, 1, 8, f) != 8 || memcmp(magic, "VSTORE2\0", 8) != 0 ||
        get32(f, &count) || count > VINE_STORE_OBJECTS) { fclose(f); return VINE_ERR_BAD; }
    vine_store_init(s);
    for (i = 0; i < count; ++i) {
        vine_store_object *o = &s->objects[i];
        if (fread(o->digest, 1, 32, f) != 32 || get32(f, &o->version) || get32(f, &o->size) ||
            get32(f, &o->capability) || o->version == 0 || o->size == 0 ||
            o->size > VINE_STORE_BYTES || o->capability == 0) { fclose(f); return VINE_ERR_BAD; }
        o->used = 1;
        if (fread(o->data, 1, o->size, f) != o->size) { fclose(f); return VINE_ERR_IO; }
        s->count++;
    }
    trailing = fgetc(f);
    if (trailing != EOF || ferror(f)) { fclose(f); return VINE_ERR_BAD; }
    if (fclose(f) != 0) return VINE_ERR_IO;
    return vine_store_validate(s);
}
