#include "live_vm.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/signed_package.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/crypto_identity.h"
#include "../16_DEVICE_ACCESS/device_access.h"
#include "../17_GRAPHICS_PRESENTATION/graphics.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <limits.h>

static vine_graph make_graph(int addend) {
    vine_graph g;
    uint32_t a, b, c, d, o;
    vine_graph_init(&g, 2);
    if (vine_graph_add(&g, VINE_OP_INPUT, -1, -1, -1, 0, 0, 0, &a) != VINE_OK ||
        vine_graph_add(&g, VINE_OP_CONST, -1, -1, -1, addend, 0, 0, &b) != VINE_OK ||
        vine_graph_add(&g, VINE_OP_ADD, (int32_t)a, (int32_t)b, -1, 0, 0, 0, &c) != VINE_OK ||
        vine_graph_add(&g, VINE_OP_CONST, -1, -1, -1, 2, 0, 0, &d) != VINE_OK ||
        vine_graph_add(&g, VINE_OP_MUL, (int32_t)c, (int32_t)d, -1, 0, 0, 0, &o) != VINE_OK ||
        vine_graph_set_outputs(&g, &o, 1) != VINE_OK) {
        vine_graph_init(&g, 0);
    }
    return g;
}

static int join_path(char *out, size_t cap, const char *dir, const char *name) {
    int n = snprintf(out, cap, "%s/%s", dir, name);
    return n > 0 && (size_t)n < cap ? 0 : -1;
}

static int parse_i32(const char *text, int32_t *out) {
    char *end = NULL;
    long value;
    if (!text || !out || text[0] == '\0') return -1;
    errno = 0;
    value = strtol(text, &end, 0);
    if (errno == ERANGE || end == text || *end != '\0' ||
        value < INT32_MIN || value > INT32_MAX) return -1;
    *out = (int32_t)value;
    return 0;
}

static void print_vm_status(const vine_vm *vm) {
    char hash[65];
    vine_hex32(vm->graph_hash, hash);
    printf("VINE_VM_STATUS version=%u logical_time=%llu graph_loaded=%u graph_version=%u\n",
           vm->version, (unsigned long long)vm->logical_time,
           (unsigned)vm->graph_loaded, vm->graph.version);
    printf("graph_hash=%s history=%u events=%u snapshots=%u storage_objects=%u blueprints=%u\n",
           hash, vm->graph_history_count, vm->events.count, vm->snapshots.count,
           vm->store.count, vm->blueprints.count);
    printf("outputs=%u", vm->last_output_count);
    for (uint32_t i = 0; i < vm->last_output_count; ++i) printf(" %d", vm->last_outputs[i]);
    putchar('\n');
}

static int inspect_state(const char *path) {
    vine_vm vm;
    if (vine_vm_load(&vm, path) != VINE_OK) {
        fprintf(stderr, "vinevm: invalid or tampered state: %s\n", path);
        return 1;
    }
    print_vm_status(&vm);
    return 0;
}

static int step_state(const char *input_path, const char *input_text, const char *output_path) {
    vine_vm vm;
    int32_t input;
    if (parse_i32(input_text, &input) != 0) {
        fprintf(stderr, "vinevm: input must be a complete signed 32-bit integer\n");
        return 2;
    }
    if (vine_vm_load(&vm, input_path) != VINE_OK) {
        fprintf(stderr, "vinevm: invalid or tampered state: %s\n", input_path);
        return 1;
    }
    if (vine_vm_step(&vm, &input, 1) != VINE_OK || vine_vm_save(&vm, output_path) != VINE_OK) {
        fprintf(stderr, "vinevm: persistent step failed\n");
        return 1;
    }
    printf("VINE_STEP_OK state=%s\n", output_path);
    print_vm_status(&vm);
    return 0;
}

static int demo(const char *dir) {
    vine_vm vm, check;
    vine_graph g1 = make_graph(3), g2 = make_graph(4);
    vine_signed_package pkg, pkg2;
    vine_trust_store trust;
    uint8_t pub[32], priv[32], object_hash[32];
    uint16_t b1, b2, snapshot_index, trust_index;
    vine_swap_token token;
    vine_scene scene;
    vine_frame frame;
    vine_triangle triangle = {8, 8, 80, 12, 42, 56, 100, 220, 120};
    int32_t input[1] = {7};
    char state_path[512], store_path[512], frame_path[512], package_path[512];

    if (g1.version == 0 || g2.version == 0 ||
        join_path(state_path, sizeof(state_path), dir, "vine_state.bin") ||
        join_path(store_path, sizeof(store_path), dir, "vine_store.bin") ||
        join_path(frame_path, sizeof(frame_path), dir, "vine_frame.ppm") ||
        join_path(package_path, sizeof(package_path), dir, "vine_app.vpkg")) return 2;

    vine_vm_init(&vm, VINE_CAP_DISPLAY | VINE_CAP_INPUT | VINE_CAP_STORAGE |
                       VINE_CAP_CONFIG | VINE_CAP_TRACE);
    vine_trust_init(&trust);
    if (vine_ed25519_generate(pub, priv) != 0 ||
        vine_package_sign(&pkg, &g1, 1, VINE_CAP_INPUT, 1, pub, priv) != VINE_OK ||
        vine_package_sign(&pkg2, &g2, 2, VINE_CAP_INPUT, 1, pub, priv) != VINE_OK ||
        vine_trust_add(&trust, pub, 1, &trust_index) != VINE_OK) {
        memset(priv, 0, sizeof(priv));
        return 3;
    }
    (void)trust_index;
    memset(priv, 0, sizeof(priv));

    if (vine_package_save(&pkg, package_path) != VINE_OK ||
        vine_vm_load_trusted_package(&vm, &trust, &pkg, 1) != VINE_OK) return 4;

    if (vine_blueprint_register(&vm.blueprints, &g1, 1, 1, 0, 8, 64, &b1) != VINE_OK ||
        vine_blueprint_register(&vm.blueprints, &g2, 2, 1, 0, 8, 64, &b2) != VINE_OK ||
        vine_zone_activate(&vm.pager, &vm.memory, &vm.blueprints, 0, b1, VINE_CAP_CONFIG) != VINE_OK) return 5;

    if (vine_vm_step(&vm, input, 1) != VINE_OK || vm.last_outputs[0] != 20 ||
        vine_vm_snapshot(&vm, &snapshot_index) != VINE_OK) return 6;

    token = (vine_swap_token){0, b1, b2, 0, vm.pager.zones[0].epoch,
                              vm.pager.zones[0].epoch + 1, 0, 1};
    if (vine_vm_swap_blueprint(&vm, &token) != VINE_OK ||
        vine_vm_load_trusted_package(&vm, &trust, &pkg2, 1) != VINE_OK) return 7;

    if (vine_vm_step(&vm, input, 1) != VINE_OK || vm.last_outputs[0] != 22) return 8;

    if (vine_store_put(&vm.store, "live-session", 12, 1, VINE_CAP_STORAGE, object_hash) != VINE_OK ||
        vine_store_save(&vm.store, store_path) != VINE_OK) return 9;

    vine_scene_init(&scene, 7, 17, 31);
    if (vine_scene_add_triangle(&scene, &triangle) != VINE_OK ||
        vine_forward_render(&scene, vm.logical_time, &frame) != VINE_OK ||
        vine_device_present_frame(&vm.devices, VINE_CAP_DISPLAY, &frame, frame_path) != VINE_OK ||
        vine_vm_save(&vm, state_path) != VINE_OK) return 10;

    if (vine_vm_load(&check, state_path) != VINE_OK || check.last_outputs[0] != 22 ||
        check.store.count != 1 || check.blueprints.count != 2 || check.snapshots.count != 1 ||
        check.pager.zones[0].active_blueprint != b2 || check.devices.tx_count[VINE_PORT_DISPLAY] != 1 ||
        vine_vm_replay_verify(&check) != VINE_OK) return 11;

    printf("VINE_LIVE_VM_OK logical_time=%llu output=%d snapshot=%u zone_epoch=%u\n",
           (unsigned long long)vm.logical_time, vm.last_outputs[0],
           (unsigned)snapshot_index, vm.pager.zones[0].epoch);
    printf("ARTIFACT state=%s\nARTIFACT storage=%s\nARTIFACT frame=%s\nARTIFACT package=%s\n",
           state_path, store_path, frame_path, package_path);
    return 0;
}

int main(int argc, char **argv) {
    if (argc == 3 && strcmp(argv[1], "demo") == 0) return demo(argv[2]);
    if (argc == 4 && strcmp(argv[1], "resume") == 0) {
        vine_vm vm;
        int32_t input[1];
        if (parse_i32(argv[3], &input[0]) != 0) {
            fprintf(stderr, "vinevm: input must be a complete signed 32-bit integer\n");
            return 2;
        }
        if (vine_vm_load(&vm, argv[2]) != VINE_OK || vine_vm_step(&vm, input, 1) != VINE_OK) return 1;
        printf("VINE_RESUME_OK logical_time=%llu output=%d\n",
               (unsigned long long)vm.logical_time, vm.last_outputs[0]);
        return 0;
    }
    if (argc == 3 && strcmp(argv[1], "inspect") == 0) return inspect_state(argv[2]);
    if (argc == 5 && strcmp(argv[1], "step") == 0) return step_state(argv[2], argv[3], argv[4]);
    fprintf(stderr, "usage:\n"
                    "  vinevm demo OUTDIR\n"
                    "  vinevm inspect STATE\n"
                    "  vinevm resume STATE INPUT\n"
                    "  vinevm step STATE INPUT OUTPUT_STATE\n");
    return 2;
}
