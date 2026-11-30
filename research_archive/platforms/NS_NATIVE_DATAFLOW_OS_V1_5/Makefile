.PHONY: all test clean
all: test
test:
	$(MAKE) -C 01_FRAMEWORK_CORE all
	$(MAKE) -C 10_X86_CRYSTALLIZER all test
	$(MAKE) -C 13_NATIVE_VM all test
	$(MAKE) -C 15_NATIVE_GRAPHICS all test
clean:
	$(MAKE) -C 01_FRAMEWORK_CORE clean
	$(MAKE) -C 10_X86_CRYSTALLIZER clean
	$(MAKE) -C 13_NATIVE_VM clean
	$(MAKE) -C 15_NATIVE_GRAPHICS clean
