Hybrid Selection Specification v0.1

Purpose
- Define how users select trust mode, modern frame, epoch, vertical policy, and empirical plugins at runtime while preserving a formal-only pathway.

Scope
- Region of validity (MVP): NAD27 UCSC bounding box west=-122.31, south=36.75, east=-121.81, north=37.25.
- Source datum: NAD27 (single 7-parameter Helmert; region-limited).
- Modern frames offered by default: WGS84 G2139, ITRF2014.
- Default trust mode: formal_only.
- Vertical options exposed: horizontal_only, heights_passthrough (default horizontal_only).
- Grid-shift surfaces: visible in UI but off by default; clearly labeled empirical; disabled in formal_only if compliance requires.
- Epoch policy: per-frame mapping with global fallback and free numeric override.

User-facing selection model
- trust_mode: formal_only or hybrid.
- frame: one of the configured modern frames (menus include WGS84 G2139, ITRF2014).
- epoch:
  - If per-frame default exists, use it (WGS84 G2139 -> 2020.0; ITRF2014 -> 2010.0).
  - Else use global fallback 2022.0.
  - Analysts may override with any numeric epoch (free override).
- vertical_policy: horizontal_only (default) or heights_passthrough.
- plugins:
  - grid_shift: toggle visible; default off; enabling requires hybrid trust mode; provenance displayed.
  - future geoid models reserved for v0.1.x+; hidden by default.

Compliance and governance
- Compliance mode can enforce formal_only and hide or disable empirical toggles.
- Organization policy restricts permitted_frames and default modes; analysts may override per precedence rules unless compliance forbids.

Policy precedence and resolution
- Precedence order:
  1) Per-request override
  2) Environment variable GEODETIC_POLICY_JSON
  3) Organization policy file config/policy.toml
- Missing keys fall through to the next source.
- Higher-precedence constraints cannot be relaxed by lower-precedence sources.
- Effective policy is recorded in the certificate with epoch_source and policy_source_chain.

Certificate and audit metadata (returned with each Transform)
- identity: certificate_id, kernel_version, profile_hash.
- trust: trust_mode, references to formal proofs [coq.ecef_geodetic_converges()](coq/ecef_geodetic.v:1), [coq.ecef_geodetic_inverse_within_epsilon()](coq/ecef_geodetic.v:1), [coq.helmert_inverse_is_left_right_inverse()](coq/helmert.v:1).
- formal_bounds: epsilon_horizontal_m, epsilon_vertical_m (if used), convergence_tolerance, algorithm_id (ecef_geodetic_bowring).
- frame_epoch: frame_id, epoch_applied, epoch_source (per_request, env, policy_file, fallback).
- vertical_policy: horizontal_only or heights_passthrough.
- empirical_plugins: list of {plugin_name, version, dataset_id, region_of_validity, empirical_residual_stats}.
- region_of_validity: bbox identifier; optional polygon id.
- disclaimers: single Helmert scope, region limitations, and plugin trust-tier.

API surface (spec)
- Rust:
  - [rust.TrustMode::FormalOnly()](rust/kernel/src/lib.rs:1), [rust.TrustMode::Hybrid()](rust/kernel/src/lib.rs:1).
  - [rust.GeodeticRegistry::get_transform_with()](rust/kernel/src/registry.rs:1) parameters: trust_mode, frame_id, epoch_opt, vertical_policy, plugins.
  - [rust.Transform::forward()](rust/kernel/src/lib.rs:1), [rust.Transform::inverse()](rust/kernel/src/lib.rs:1), [rust.Transform::max_error()](rust/kernel/src/lib.rs:1).
- Python:
  - [python.GeodeticRegistry.get_transform()](python/geodetic/__init__.py:1) kwargs: trust_mode, frame, epoch, vertical, plugins.
  - Returns Transform with forward, inverse, max_error, and certificate.

Validation alignment (v0.1)
- Acceptance focuses on horizontal-only validation with grid-shift off in the UCSC NAD27 bbox.
- Median error ≤ 0.10 m; P95 ≤ 0.25 m; no outlier > 0.75 m unless justified.
- Round-trip NAD27→modern→NAD27 ≤ 0.15 m horizontal.

Determinism and packaging notes
- Deterministic results for identical inputs and policy across supported OS targets.
- Certificates must include policy resolution details for audit reproducibility.

Non-goals in v0.1
- Deep floating-point error proofs (deferred to v0.2).
- Grid-shift default-on behavior.
- Geoid-based orthometric heights.

Policy precedence flow (mermaid)
```mermaid
flowchart TD
A[Per request override] -->|if present| R[Resolved policy]
A -->|if missing| B[Env GEODETIC_POLICY_JSON]
B -->|if present| R
B -->|if missing| C[Org policy file config policy toml]
C -->|if present| R
C -->|if missing| E[Error policy not found]