Acceptance Criteria v0.1 — Universal Geodetic Kernel

Scope and defaults
- Region of validity: NAD27 UCSC bounding box west=-122.31, south=36.75, east=-121.81, north=37.25.
- Source datum: NAD27 (single 7-parameter Helmert; region-limited).
- Target frames (menu defaults): WGS84 G2139, ITRF2014.
- Default trust mode: formal_only; hybrid selectable with explicit opt-in.
- Vertical default: horizontal_only; heights_passthrough is exposed but not part of accuracy acceptance.
- Epoch policy: per-frame mapping (WGS84 G2139 → 2020.0; ITRF2014 → 2010.0) with global fallback 2022.0 and free numeric override.
- Grid-shift surfaces (NADCON, NTV2): visible toggle, default OFF, labeled empirical; disabled under formal_only if compliance enforces it.

Formal proof artifacts
- Coq theorems compile and Qed:
  - [coq.Theorem ecef_geodetic_converges()](coq/ecef_geodetic.v:1)
  - [coq.Theorem ecef_geodetic_inverse_within_epsilon()](coq/ecef_geodetic.v:1)
  - [coq.Theorem helmert_inverse_is_left_right_inverse()](coq/helmert.v:1)
- Extraction entry:
  - [coq.Definition ocaml_extracted_kernel()](coq/extraction.v:1)

Policy and selection acceptance
- Precedence enforced: per-request override > env GEODETIC_POLICY_JSON > org policy file [config/policy.toml](config/policy.toml).
- Certificates reflect epoch_source and policy_source_chain as one of: per_request, env, policy_file, fallback.
- Hybrid mode may enable empirical plugins; formal_only rejects them when compliance.enforce_formal_only = true.

Data and provenance acceptance
- GCP sources: NGS datasheets + Santa Cruz County survey control (public domain + county permission).
- Permission letter retained; provenance metadata recorded with dataset id and license note.
- GCP CSV schema [tests/data/gcps_nad27_ucsc.csv](tests/data/gcps_nad27_ucsc.csv) includes:
  - Required: old_lat, old_lon, old_h, new_lat, new_lon, new_h, frame_id, epoch, source_id, source_accuracy_m, point_id.
  - Optional: capture_date, method, remarks.
- Dataset split: 70% training (parameter calibration), 30% holdout (acceptance); random seed reported.

Accuracy acceptance (formal_only, grid-shift off)
- Horizontal error on holdout measured as geodesic distance on WGS84 ellipsoid; vertical excluded.
- Targets within UCSC bbox:
  - Median horizontal error ≤ 0.10 m.
  - 95th percentile horizontal error ≤ 0.25 m.
  - No single outlier > 0.75 m; any outlier must be flagged with provenance and reason or excluded by documented policy.
- Round-trip invariant:
  - For any valid point p in bbox, p → modern → back to NAD27 returns within 0.15 m horizontal of p.
- Convergence and stability:
  - No divergence for 1e6 random points within bbox and altitude -500 m to +5000 m.

Stress testing acceptance
- Boundary-adjacent and high-altitude points pass without instability.
- Polar/extreme-altitude tests converge without NaN or panic; not subject to UCSC accuracy targets.

Determinism, performance, packaging
- Determinism: identical outputs across macOS and Linux reference toolchains for identical inputs and policy (angles within 1e-12 rad).
- Throughput baselines (reference hardware):
  - Rust kernel ≥ 50k forward transforms/sec single-thread within UCSC bbox.
  - Python API (pyo3) ≥ 10k forward transforms/sec for batch size ≥ 1e5.
- Packaging:
  - Rust kernel builds on macOS aarch64/x86_64 and manylinux x86_64.
  - Python wheels for macOS aarch64/x86_64 and manylinux x86_64; smoke tests import and run.
- Reproducible build:
  - Locked toolchains; manifest records OCaml, Rust, Python versions and hashes.

API-level acceptance
- Rust:
  - [rust.GeodeticRegistry::get_transform_with()](rust/kernel/src/registry.rs:1) enforces policy precedence and epoch resolution.
  - [rust.Transform::forward()](rust/kernel/src/lib.rs:1), [rust.Transform::inverse()](rust/kernel/src/lib.rs:1), [rust.Transform::max_error()](rust/kernel/src/lib.rs:1) satisfy certified bounds.
  - Types [rust.Crs()](rust/kernel/src/lib.rs:1), [rust.Degrees()](rust/kernel/src/lib.rs:1), [rust.Meters()](rust/kernel/src/lib.rs:1), [rust.Geodetic()](rust/kernel/src/lib.rs:1) tag units/CRS.
- Python:
  - [python.GeodeticRegistry.get_transform()](python/geodetic/__init__.py:1) kwargs trust_mode, frame, epoch, vertical, plugins respected; policy violations refused.
  - Numerical outcomes match Rust within 1e-12 tolerance.
- Certificates:
  - identity, trust, formal_bounds, frame_epoch, vertical_policy, empirical_plugins, region_of_validity, disclaimers populated consistently.

Audit and documentation acceptance
- Acceptance report includes:
  - Error histograms; P50/P95/P99 over holdout GCPs.
  - List of excluded GCPs (if any) with reasons.
  - Hashes: profile [profiles/nad27_ucsc.toml](profiles/nad27_ucsc.toml) and GCP dataset.
  - Theorem commit SHAs and build environment hashes.

Go/No-Go gate
- Go if all accuracy, determinism, packaging, and proof criteria pass; otherwise enumerate blocks and remediation (e.g., subregion restriction or hybrid grid-shift activation).

Referenced interfaces
- [coq.Theorem ecef_geodetic_converges()](coq/ecef_geodetic.v:1)
- [coq.Theorem ecef_geodetic_inverse_within_epsilon()](coq/ecef_geodetic.v:1)
- [coq.Theorem helmert_inverse_is_left_right_inverse()](coq/helmert.v:1)
- [coq.Definition ocaml_extracted_kernel()](coq/extraction.v:1)
- [rust.TrustMode::FormalOnly()](rust/kernel/src/lib.rs:1), [rust.TrustMode::Hybrid()](rust/kernel/src/lib.rs:1)
- [rust.GeodeticRegistry::get_transform_with()](rust/kernel/src/registry.rs:1)
- [rust.Transform::forward()](rust/kernel/src/lib.rs:1), [rust.Transform::inverse()](rust/kernel/src/lib.rs:1), [rust.Transform::max_error()](rust/kernel/src/lib.rs:1)
- [python.GeodeticRegistry.get_transform()](python/geodetic/__init__.py:1)