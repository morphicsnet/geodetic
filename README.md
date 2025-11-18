# Formally Verified, Universal Geodetic Kernel

Code is universal; data is specific. A three-layer, formally verified geodetic conversion kernel delivering machine‑verifiable assurance for national geospatial infrastructure.

- Formal core: Rocq/Coq proofs extracted to OCaml
- Safe runtime: memory‑safe Rust engine with verified‑first dynamic‑link (dl) path
- Analyst API: Python package for Jupyter/Pandas/GIS workflows

Quick links:

- Continuous Integration: [.github/workflows/ci.yml](.github/workflows/ci.yml)
- Profiles directory: [profiles/](profiles/)
- Policy: [config/policy.toml](config/policy.toml)
- Acceptance data: [tests/data/](tests/data/)
- Python smoke test: [tests/python/smoke.py](tests/python/smoke.py:1)

## Table of Contents

- Overview
- Architecture
  - Layer 1: Coq Kernel (Formal Correctness)
  - Layer 2: Rust Runtime (Safe, High‑Performance Engine)
  - Layer 3: Python API (High‑Level Analyst Access)
- Data governance: “Code is universal; data is specific”
- Validation strategy (four classes)
- Build and install
- Quickstart (Rust and Python)
- Acceptance and certification pipeline
- Repository layout
- Status and roadmap
- Security and responsible disclosure
- Contributing
- License
- Citation
- Acknowledgments
- Contact

## Overview

Legacy, non‑global datums (e.g., Pulkovo 1942, NAD27) are mathematically incompatible with GNSS‑native frames (WGS84/ITRF). This kernel replaces empirical, tool‑specific transformations with a single, mathematically proven calculus:

- A Trusted Theory Base (TTB): prove the geodetic math once, extract it, and reuse everywhere.
- A universal runtime: one auditable engine; zero country‑specific code.
- Data‑driven configuration: country/region specifics are TOML profiles loaded at runtime.
- Verification plus validation: formal proofs paired with empirical tests and certification artifacts.

## Architecture

### Layer 1: Coq Kernel (Formal Correctness)

The trust layer formalizes ellipsoid algebra, ECEF↔geodetic, and 7‑parameter Helmert transformations in Rocq/Coq. We prove:

- Algorithmic correctness and convergence for ecef_to_geodetic with a fixed iteration bound
- Round‑trip invariants: A→B→A within ε
- Unit safety: types make illegal unit arithmetic unrepresentable

Extraction targets OCaml, exposing certified logic through a small OCaml/C surface. Key sources:

- [coq/ellipsoid.v](coq/ellipsoid.v)
- [coq/ecef_geodetic.v](coq/ecef_geodetic.v)
- [coq/helmert.v](coq/helmert.v)
- [coq/extraction.v](coq/extraction.v)
- [ocaml/include/c_api.h](ocaml/include/c_api.h)
- [ocaml/src/ffi_stubs.c](ocaml/src/ffi_stubs.c)
- [ocaml/src/geocert.ml](ocaml/src/geocert.ml)
- [ocaml/src/dune](ocaml/src/dune)

Example proved lemma reference: [ellipsoid.prime_vertical_pos()](coq/ellipsoid.v:66)

### Layer 2: Rust Runtime (Safe, High‑Performance Engine)

A memory‑safe, universal engine loads the verified OCaml/C library via a dynamic link (dl) when present, and can fall back to an explicit “unverified” path behind a feature flag for development. Interfaces and registry:

- [rust/kernel/src/lib.rs](rust/kernel/src/lib.rs)
- [rust/kernel/src/registry.rs](rust/kernel/src/registry.rs)
- [rust/kernel/src/ffi.rs](rust/kernel/src/ffi.rs)
- [rust/kernel/src/geom.rs](rust/kernel/src/geom.rs)
- [rust/kernel/tests/gcp_validation.rs](rust/kernel/tests/gcp_validation.rs:1)

Important entry points:

- Verified epsilon retrieval: [ffi.max_error()](rust/kernel/src/ffi.rs:150)
- Registry wiring to surface ε: [registry TransformHandle init](rust/kernel/src/registry.rs:256)

Features and policies:

- Verified‑first: dl to Coq‑extracted OCaml shared lib for max_error and core transforms
- Unverified path: Bowring ECEF↔geodetic and Bursa–Wolf Helmert behind feature "unverified" + env guard
- Identity safeguard: exact‑zero Helmert treated as identity to prevent accidental distortions
- Runtime policy: permitted frames and formal_only enforcement via [config/policy.toml](config/policy.toml)

### Layer 3: Python API (High‑Level Analyst Access)

A thin, typed API exposes the kernel to analysts for notebooks and pipelines. pyo3/maturin packaging and smoke tests:

- [python/pyproject.toml](python/pyproject.toml)
- [python/geodetic/__init__.py](python/geodetic/__init__.py)
- [python/src/lib.rs](python/src/lib.rs)
- [tests/python/smoke.py](tests/python/smoke.py:1)

Core methods (clickable to implementation):

- [python.GeodeticRegistry.get_transform()](python/src/lib.rs:107)
- [python.Transform.forward()](python/src/lib.rs:71)
- [python.Transform.inverse()](python/src/lib.rs:76)
- [python.Transform.max_error()](python/src/lib.rs:81)

## Data Governance: Code is universal; data is specific

All geography‑specific parameters live in TOML profiles that are human‑readable, version‑controlled, and auditable.

- Profiles index: [profiles/](profiles/)
- Example: [profiles/nad27_ucsc.toml](profiles/nad27_ucsc.toml)

Example profile (TOML):

```toml
[datum]
id = "LOCAL_PULKOVO_1942_EXT"
ellipsoid_semi_major_m = 6378245.0
flattening = 1.0 / 298.3

[helmert]
dx_m = 23.9
dy_m = -141.2
dz_m = -80.9
rx_arcsec = 0.0
ry_arcsec = 0.0
rz_arcsec = 0.0
scale_ppm = -3.0
```

## Validation Strategy (Four Classes)

- Class 1: Deterministic correctness (Coq). ε‑bounds, round‑trip invariants, convergence, unit safety. Proof artifacts in [coq/](coq/).
- Class 2: Empirical correctness (GCP pairs). Compare forward transforms to authoritative pairs loaded from CSV, e.g., [tests/data/gcps_nad27_ucsc.csv](tests/data/gcps_nad27_ucsc.csv). Validation test: [rust/kernel/tests/gcp_validation.rs](rust/kernel/tests/gcp_validation.rs:1).
- Class 3: Stress tests. Randomized sampling at poles, extreme altitudes, and projection boundaries to ensure stability.
- Class 4: Real‑world GNSS. Compare kernel outputs against surveyed “truth” (RINEX/NMEA) from benchmarks/IGS.

## Build and Install

Prerequisites:

- Rust toolchain (stable), cargo
- OCaml + opam + dune
- Rocq/Coq
- Python 3.10+ with pip; maturin for wheels/dev install
- C toolchain (for shared library build)

Steps:

1) Build Coq proofs and extracted OCaml library

- Initialize opam switch and install deps (once)
- Build Coq libraries and extracted OCaml artifacts
- Build shared library for dl

Example commands:

```sh
opam update
opam switch create . 5.2.1 --repositories=default
eval "$(opam env)"
dune build coq/ @all
dune build ocaml/
```

The OCaml shared library artifact is produced under dune’s build tree (platform‑specific name): libgeodetic_stub.{so|dylib|dll}. Point the runtime at it via GEODETIC_VERIFIED_LIB.

2) Build and test the Rust kernel

```sh
cargo build -p kernel
cargo test -p kernel
```

Use the verified dl path:

```sh
GEODETIC_VERIFIED_LIB=./ocaml/_build/default/src/libgeodetic_stub.{so|dylib} cargo test -p kernel --features dl
```

Enable the unverified math for development (guarded):

```sh
GEODETIC_ENABLE_UNVERIFIED=1 cargo test -p kernel --features unverified
```

3) Python package (local dev and wheels)

```sh
maturin develop -m python/pyproject.toml
python -c "import geodetic; print('ok', geodetic.__version__)"
```

Build release wheels:

```sh
maturin build -m python/pyproject.toml --release
```

## Quickstart

Rust (indicative):

```rust
use geodetic_kernel::{Registry, Geodetic, Degrees, Meters};

let mut registry = Registry::default();
registry.load_profile("profiles/nad27_ucsc.toml")?;

let t = registry.get_transform("NAD27_UCSC", "EPSG:4326")?;
let p = Geodetic { lat: Degrees(36.9741), lon: Degrees(-122.0308), h: Meters(15.0), crs: "NAD27_UCSC".into() };
let wgs84 = t.forward(&p);

println!("max ε (m): {}", t.max_error().0);
```

Python:

```python
from geodetic import GeodeticRegistry, Degrees, Meters, Geodetic

r = GeodeticRegistry()
r.load_profile("profiles/nad27_ucsc.toml")

t = r.get_transform("NAD27_UCSC", "EPSG:4326")
p = Geodetic(lat=Degrees(36.9741), lon=Degrees(-122.0308), h=Meters(15.0), crs="NAD27_UCSC")
wgs84 = t.forward(p)

print("max ε (m):", t.max_error().meters)
```

## Acceptance and Certification

The acceptance pipeline computes P50/P95 positional errors on holdout GCPs, enforces policy thresholds, and emits a versioned certificate bundling metrics, hashes, and provenance.

- Lint profiles and data: [tests/ci/lint_profiles.py](tests/ci/lint_profiles.py)
- Run acceptance: [rust/kernel/tests/gcp_validation.rs](rust/kernel/tests/gcp_validation.rs:1)
- Generate certificate: [tools/generate_certificate.py](tools/generate_certificate.py)

For strict sub‑meter targets across heterogeneous terrain, integrate grid‑shift models (e.g., NTv2/NADCON) or per‑region refinements.

## Repository Layout

- Coq proofs: [coq/](coq/)
- Extracted OCaml + C FFI: [ocaml/](ocaml/)
- Rust runtime and tests: [rust/kernel/](rust/kernel/)
- Python package: [python/](python/)
- Profiles (country/region configs): [profiles/](profiles/)
- Policy: [config/policy.toml](config/policy.toml)
- GCP data: [tests/data/](tests/data/)
- CI workflows: [.github/workflows/ci.yml](.github/workflows/ci.yml)
- Tools: [tools/](tools/)

## Status and Roadmap

Verified status: Core Rocq/Coq theorems for ellipsoid properties, ECEF↔geodetic convergence/ε‑bounds, and Helmert inverse ε‑bounds are proven and integrated via the dl path.

Outstanding administrative dependency:

- Obtain Santa Cruz County permission letter; archive license metadata.

Recommended enhancements:

- Grid‑shift plugin integration (NTv2/NADCON) under a formal/hybrid policy for sub‑meter strict acceptance.
- Per‑region parameter refinements where a single 7‑parameter Helmert underperforms.
- Export Coq‑derived ε into the OCaml module to replace any placeholders without API changes.

## Security and Responsible Disclosure

If you believe you’ve found a security or correctness issue, please report it privately. Do not open a public issue with sensitive details.

## Contributing

Contributions will be welcomed after the administrative licensing dependency is resolved. Until then, please open an issue to discuss proposed changes.

## License

Pending. Until finalized, all contents are shared for evaluation under a restricted review basis. Do not redistribute without written permission.

## Citation

A CITATION.cff file will be provided after the administrative dependency is resolved. For now, please cite this repository by its canonical URL and commit hash.

## Acknowledgments

This project builds on the Rocq/Coq ecosystem and the broader open‑source geodesy community. Thanks to data stewards publishing authoritative GCPs and survey benchmarks that make rigorous validation possible.

## Contact

For coordination and deployment requests, open an issue or contact the maintainers (to be listed after license finalization).