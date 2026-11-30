CC ?= cc
AR ?= ar
CFLAGS ?= -std=c11 -O2 -Wall -Wextra -Werror -pedantic
CPPFLAGS ?=
LDLIBS ?= -lcrypto -ldl
BUILD := build
CORE_SRC := \
  01_VINE_IR/vine_ir.c \
  02_CANONICAL_FORMAT/canonical.c \
  02_CANONICAL_FORMAT/merkle.c \
  03_CRYPTOGRAPHIC_IDENTITY/crypto_identity.c \
  03_CRYPTOGRAPHIC_IDENTITY/signed_package.c \
  03_CRYPTOGRAPHIC_IDENTITY/trust_policy.c \
  04_HARDWARE_CONTRACT/hardware_contract.c \
  05_DEVICE_BOUNDARY_RING/device_ring.c \
  06_MEMORY_SAFETY/memory_safety.c \
  07_WAVE_SCHEDULER/wave_scheduler.c \
  08_NATIVE_STORAGE/native_storage.c \
  09_MICRO_BLUEPRINTS/micro_blueprints.c \
  10_SPATIAL_PAGING/spatial_paging.c \
  11_PLACER_ROUTER/placer_router.c \
  11_PLACER_ROUTER/placement_artifact.c \
  12_SMART_HYPERVISOR/smart_hypervisor.c \
  13_LIVE_NATIVE_VM/live_vm.c \
  14_EVENT_STREAMS/event_streams.c \
  15_SNAPSHOTS_REPLAY/snapshots.c \
  16_DEVICE_ACCESS/device_access.c \
  17_GRAPHICS_PRESENTATION/graphics.c \
  18_X86_CRYSTALLIZER/x86_crystallizer.c
CORE_OBJ := $(CORE_SRC:%.c=$(BUILD)/%.o)

.PHONY: all clean test sanitize audit bench demo
all: $(BUILD)/vine-tests $(BUILD)/vinevm $(BUILD)/vine-x86 $(BUILD)/vine-performance $(BUILD)/vine-energy

$(BUILD)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

$(BUILD)/libvine.a: $(CORE_OBJ)
	$(AR) rcs $@ $^

$(BUILD)/vine-tests: tests/test_all.c $(BUILD)/libvine.a
	$(CC) $(CPPFLAGS) $(CFLAGS) $< $(BUILD)/libvine.a $(LDLIBS) -o $@

$(BUILD)/vinevm: 13_LIVE_NATIVE_VM/vinevm.c $(BUILD)/libvine.a
	$(CC) $(CPPFLAGS) $(CFLAGS) $< $(BUILD)/libvine.a $(LDLIBS) -o $@

$(BUILD)/vine-x86: 18_X86_CRYSTALLIZER/x86_crystal_cli.c $(BUILD)/libvine.a
	$(CC) $(CPPFLAGS) $(CFLAGS) $< $(BUILD)/libvine.a $(LDLIBS) -o $@

$(BUILD)/vine-performance: 22_PERFORMANCE_TESTS/performance.c $(BUILD)/libvine.a
	$(CC) $(CPPFLAGS) $(CFLAGS) $< $(BUILD)/libvine.a $(LDLIBS) -o $@

$(BUILD)/vine-energy: 23_ENERGY_TESTS/energy_proxy.c $(BUILD)/libvine.a
	$(CC) $(CPPFLAGS) $(CFLAGS) $< $(BUILD)/libvine.a $(LDLIBS) -o $@

test: all
	$(BUILD)/vine-tests
	@rm -rf test_out && mkdir test_out
	$(BUILD)/vinevm demo test_out
	$(BUILD)/vinevm resume test_out/vine_state.bin 11
	./tools/test_native_interface.sh
	$(BUILD)/vine-performance
	$(BUILD)/vine-energy

sanitize: clean
	$(MAKE) CFLAGS='-std=c11 -O1 -g -Wall -Wextra -Werror -pedantic -fsanitize=address,undefined -fno-omit-frame-pointer' LDLIBS='-lcrypto -ldl -fsanitize=address,undefined' all
	ASAN_OPTIONS=detect_leaks=0 $(BUILD)/vine-tests

audit:
	./tools/audit_source.sh

bench: $(BUILD)/vine-performance $(BUILD)/vine-energy
	$(BUILD)/vine-performance
	$(BUILD)/vine-energy

demo: $(BUILD)/vinevm
	@rm -rf demo_out && mkdir demo_out
	$(BUILD)/vinevm demo demo_out

clean:
	rm -rf $(BUILD) test_out demo_out vine_vm_state_a.bin vine_vm_state_b.bin vine_store.bin vine_frame.ppm vine_pkg.vpkg
