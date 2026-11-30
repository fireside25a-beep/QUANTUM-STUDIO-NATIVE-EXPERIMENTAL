#ifndef VINE_LIVE_VM_H
#define VINE_LIVE_VM_H
#include "../01_VINE_IR/vine_ir.h"
#include "../05_DEVICE_BOUNDARY_RING/device_ring.h"
#include "../06_MEMORY_SAFETY/memory_safety.h"
#include "../07_WAVE_SCHEDULER/wave_scheduler.h"
#include "../08_NATIVE_STORAGE/native_storage.h"
#include "../09_MICRO_BLUEPRINTS/micro_blueprints.h"
#include "../10_SPATIAL_PAGING/spatial_paging.h"
#include "../12_SMART_HYPERVISOR/smart_hypervisor.h"
#include "../14_EVENT_STREAMS/event_streams.h"
#include "../15_SNAPSHOTS_REPLAY/snapshots.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/signed_package.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/trust_policy.h"
#include <stdint.h>
#define VINE_GRAPH_HISTORY 16u

typedef struct {
    uint32_t version;
    uint32_t capabilities;
    uint8_t graph_loaded;
    uint8_t graph_hash[32];
    uint64_t logical_time;
    vine_graph graph;
    vine_graph graph_history[VINE_GRAPH_HISTORY];
    uint8_t graph_history_hash[VINE_GRAPH_HISTORY][32];
    uint32_t graph_history_count;
    int32_t last_outputs[VINE_MAX_OUTPUTS];
    uint32_t last_output_count;
    vine_memory memory;
    vine_store store;
    vine_blueprint_registry blueprints;
    vine_spatial_pager pager;
    vine_hypervisor hypervisor;
    vine_event_log events;
    vine_snapshot_store snapshots;
    vine_device_ring devices;
} vine_vm;

void vine_vm_init(vine_vm *vm, uint32_t capabilities);
int vine_vm_load_graph(vine_vm *vm, const vine_graph *g);
int vine_vm_load_trusted_package(vine_vm *vm, const vine_trust_store *trust, const vine_signed_package *pkg, uint32_t minimum_verifier_version);
int vine_vm_swap_blueprint(vine_vm *vm, const vine_swap_token *token);
int vine_vm_step(vine_vm *vm, const int32_t *inputs, uint32_t input_count);
int vine_vm_snapshot(vine_vm *vm, uint16_t *snapshot_index);
int vine_vm_restore(vine_vm *vm, uint16_t snapshot_index);
int vine_vm_replay_verify(const vine_vm *vm);
int vine_vm_save(const vine_vm *vm, const char *path);
int vine_vm_load(vine_vm *vm, const char *path);
#endif
