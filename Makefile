# Universal Geodetic Kernel — Developer Makefile (v0.1)
# Quick targets for local build, test, and Python integration workflows.

SHELL := /bin/bash
VENV := .venv
PY := $(VENV)/bin/python
PIP := $(VENV)/bin/pip

.PHONY: help venv pydev smoke lint-profiles ingest-ngs ingest-ngs-check acceptance acceptance-strict test dl-test coq coq-clean ocaml-lib ocaml-lib-clean ci clean-venv wheels wheels-linux wheels-smoke

help:
	@echo "Targets:"
	@echo "  venv                Create Python venv and install maturin/setuptools/wheel/tomli"
	@echo "  pydev               Build and install the Python extension in editable mode via maturin"
	@echo "  wheels              Build Python wheels into dist/ via maturin [python/pyproject.toml](python/pyproject.toml:1)"
	@echo "  wheels-linux        Build manylinux_2_28 wheels into dist/ via maturin [python/pyproject.toml](python/pyproject.toml:1)"
	@echo "  wheels-smoke        Create temp venv, install built wheel from dist/, run smoke test [tests/python/smoke.py](tests/python/smoke.py:1)"
	@echo "  smoke               Run Python smoke test (identity-like forward) [tests/python/smoke.py](tests/python/smoke.py:1)"
	@echo "  lint-profiles       Lint profiles and policy TOML, bbox, and CSV existence [tests/ci/lint_profiles.py](tests/ci/lint_profiles.py:1)"
	@echo "  ingest-ngs          Parse local NGS datasheets into normalized CSV [tools/ingest_ngs_gcps.py](tools/ingest_ngs_gcps.py:1)"
	@echo "  ingest-ngs-check    Lint profile and report CSV row count [tests/ci/lint_profiles.py](tests/ci/lint_profiles.py:1)"
	@echo "  acceptance          Non-strict acceptance metrics report [tests/ci/acceptance_report.py](tests/ci/acceptance_report.py:1)"
	@echo "  acceptance-strict   Enforce median<=0.10m & P95<=0.25m thresholds"
	@echo "  calibrate           Calibrate Helmert, update provenance, compute and save profile SHA256 [tools/calibrate_helmert.py](tools/calibrate_helmert.py:1)"
	@echo "  acceptance-report   Non-strict acceptance metrics summary (P50/P95) [tests/ci/acceptance_report.py](tests/ci/acceptance_report.py:1)"
	@echo "  certificate         Generate certificate JSON (prints path; jq snippet) [tools/generate_certificate.py](tools/generate_certificate.py:1)"
	@echo "  test                Cargo tests for the entire workspace"
	@echo "  dl-test             Kernel tests with feature 'dl' (dynamic lib FFI hook)"
	@echo "  coq                 Build the Coq project with dune [coq/dune-project](coq/dune-project:1)"
	@echo "  coq-clean           Clean Coq _build (dune clean) [coq/dune](coq/dune:1)"
	@echo "  ocaml-lib           Build OCaml/C shared library via dune -> _build/default/ocaml/src/libgeodetic_stub.{so,dylib}"
	@echo "  ocaml-lib-clean     Clean dune _build under ocaml/"
	@echo "  ci                  Run lint, cargo tests, and smoke test locally"
	@echo "  clean-venv          Remove local Python virtual environment"

venv:
	python3 -m venv $(VENV)
	$(PIP) install --upgrade pip maturin setuptools wheel tomli tomli_w numpy

pydev: venv
	$(PY) -m maturin develop -m python/Cargo.toml

smoke: pydev
	$(PY) tests/python/smoke.py --profile profiles/nad27_ucsc.toml --from-id NAD27_UCSC --to-id WGS84_G2139

wheels:
	maturin build -m python/pyproject.toml --release -o dist

wheels-linux:
	maturin build -m python/pyproject.toml --release -o dist --compatibility manylinux_2_28

wheels-smoke: wheels
	@set -e; \
	tmp_dir=$$(mktemp -d); \
	python3 -m venv $$tmp_dir/venv; \
	$$tmp_dir/venv/bin/pip install --upgrade pip; \
	if ! ls dist/*.whl >/dev/null 2>&1; then echo "No wheels found in dist/"; exit 1; fi; \
	$$tmp_dir/venv/bin/pip install dist/*.whl; \
	$$tmp_dir/venv/bin/python tests/python/smoke.py --profile profiles/nad27_ucsc.toml; \
	rm -rf "$$tmp_dir"

lint-profiles: venv
	$(PY) tests/ci/lint_profiles.py --profile profiles/nad27_ucsc.toml --policy config/policy.toml

# Ingest NGS datasheets (local only)
ingest-ngs: venv
	$(PY) tools/ingest_ngs_gcps.py --datasheets external/ngs_ucsc --output tests/data/gcps_nad27_ucsc.csv

# Lint profile and report CSV row count
ingest-ngs-check: venv
	$(PY) tests/ci/lint_profiles.py --profile profiles/nad27_ucsc.toml --policy config/policy.toml
	@$(PY) -c 'import os; p="tests/data/gcps_nad27_ucsc.csv"; n=(sum(1 for _ in open(p,"r",encoding="utf-8"))-1) if os.path.exists(p) else 0; print("Ingest CSV rows:", max(n,0))'

acceptance: pydev
	$(PY) tests/ci/acceptance_report.py --profile profiles/nad27_ucsc.toml || true

acceptance-strict: pydev
	$(PY) tests/ci/acceptance_report.py --profile profiles/nad27_ucsc.toml --strict

test:
	cargo test --workspace --all-features --all-targets

dl-test:
	# Set GEODETIC_VERIFIED_LIB to a path exposing the symbols in [ocaml/include/c_api.h](ocaml/include/c_api.h:1) to exercise FFI.
	cargo test -p kernel --features dl -- --nocapture

ci: lint-profiles test smoke acceptance

clean-venv:
	rm -rf $(VENV)

# Coq build helpers (with fallback if dune is unavailable)
coq:
	@if command -v dune >/dev/null 2>&1 ; then \
		cd coq && dune build ; \
	else \
		echo "[info] dune not found; falling back to plain coqc build"; \
		coqc -q -Q coq "" coq/ellipsoid.v && \
		coqc -q -Q coq "" coq/ecef_geodetic.v && \
		coqc -q -Q coq "" coq/helmert.v && \
		coqc -q -Q coq "" coq/extraction.v ; \
	fi

coq-clean:
	@if command -v dune >/dev/null 2>&1 ; then \
		cd coq && dune clean ; \
	else \
		echo "[info] dune not found; removing .vo/.glob artifacts"; \
		rm -f coq/*.vo coq/*.glob ; \
	fi

# OCaml/C shared library via dune
ocaml-lib:
	cd ocaml && dune build

ocaml-lib-clean:
	cd ocaml && dune clean

# Calibration and certificate utilities
.PHONY: calibrate calibrate-write certificate

# Calibrate Helmert parameters, write back to profile, update provenance, and record SHA256
calibrate: venv
	$(PY) tools/calibrate_helmert.py --profile profiles/nad27_ucsc.toml --gcp tests/data/gcps_nad27_ucsc.csv --train-frac 0.7 --seed 42 --write
	@$(PY) -c "import datetime,tomli,tomli_w; p='profiles/nad27_ucsc.toml'; f=open(p,'rb'); prof=tomli.load(f); f.close(); m=prof.setdefault('metadata',{}); m['calibration_date']=datetime.date.today().isoformat(); m['calibration_tool']='tools/calibrate_helmert.py'; m['calibration_train_frac']='0.7'; m['calibration_seed']='42'; m['calibration_source_csv']='tests/data/gcps_nad27_ucsc.csv'; f=open(p,'wb'); tomli_w.dump(prof,f); f.close(); print('[calibrate] Updated metadata provenance in', p)"
	@mkdir -p artifacts/profile_hashes
	@shasum -a 256 profiles/nad27_ucsc.toml | awk '{print $$1, "profiles/nad27_ucsc.toml"}' > artifacts/profile_hashes/nad27_ucsc.sha256
	@echo "[calibrate] Profile SHA256:"
	@cat artifacts/profile_hashes/nad27_ucsc.sha256

# Estimate parameters and write them back to the profile (no provenance/hash)
calibrate-write: venv
	$(PY) tools/calibrate_helmert.py --profile profiles/nad27_ucsc.toml --gcp tests/data/gcps_nad27_ucsc.csv --train-frac 0.7 --seed 42 --write

# Acceptance report (non-strict) alias
acceptance-report: pydev
	$(PY) tests/ci/acceptance_report.py --profile profiles/nad27_ucsc.toml

# Generate a non-strict certificate JSON under artifacts/certificates/
certificate: pydev
	$(PY) tools/generate_certificate.py --profile profiles/nad27_ucsc.toml --policy config/policy.toml --out artifacts/certificates/NAD27_UCSC_certificate.json
	@echo "[certificate] Path: artifacts/certificates/NAD27_UCSC_certificate.json"
	@if command -v jq >/dev/null 2>&1 ; then \
		echo "jq -r '.profile.sha256, .policy.sha256, .acceptance.metrics.median_m, .acceptance.metrics.p95_m, .engine_version' artifacts/certificates/NAD27_UCSC_certificate.json"; \
	fi