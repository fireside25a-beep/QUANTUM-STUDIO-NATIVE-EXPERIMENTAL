PYTHON ?= python3
.PHONY: all test art package check
all:
	$(MAKE) -C engine all
test:
	bash engine/scripts/RUN_VERIFICATION.sh
art:
	$(PYTHON) -B visuals/build_readme_art.py
package:
	$(PYTHON) -B tooling/package_release.py
check: package
	$(PYTHON) -B tooling/check_release.py
