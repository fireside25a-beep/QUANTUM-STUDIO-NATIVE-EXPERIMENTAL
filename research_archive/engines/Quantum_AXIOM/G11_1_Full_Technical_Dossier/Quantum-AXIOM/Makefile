PYTHON ?= python3
.PHONY: all test art dossier package check
all:
	$(MAKE) -C engine all
test:
	bash engine/scripts/RUN_VERIFICATION.sh
art:
	$(PYTHON) -B visuals/build_readme_art.py
dossier:
	$(PYTHON) -B tooling/build_technical_figures.py
	@for file in docs/technical/figures/*.svg; do inkscape "$$file" --export-type=pdf --export-filename="$${file%.svg}.pdf" >/dev/null 2>&1; done
	$(PYTHON) -B tooling/build_technical_paper.py
package:
	$(PYTHON) -B tooling/package_release.py
check: package
	$(PYTHON) -B tooling/check_release.py
