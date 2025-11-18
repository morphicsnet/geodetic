Scope v0.1 — Universal Geodetic Kernel

Purpose
- Establish the explicit in-scope and out-of-scope items for the Fastest MVP (10 cm target) to ensure consistent interpretation across engineering, validation, and governance.

Principles
- Code is universal; data is specific. Country- or region-specific parameters live in TOML profiles, not in the kernel code.
- Formal-first. The operational default is mathematically proven transformations; empirical aids are opt-in and clearly labeled.
- Region-limited. Single 7-parameter Helmert is only valid inside the declared region of validity.

Region of validity (MVP)
- NAD27 UCSC bounding box west=-122.31, south=36.75, east=-121.81, north=37.25 (see [profiles/nad27_ucsc.toml](profiles/nad27_ucsc.toml)).

In scope (v0.1)
- Formalized math (Coq) for ellipsoid, ECEF↔geodetic (Bowring-style iterative), and 7-parameter Helmert with convergence and left/right inverse proofs
  - [coq.ecef_geodetic_converges()](coq/ecef_geodetic.v:1)
  - [coq.ecef_geodetic_inverse_within_epsilon()](coq/ecef_geodetic.v:1)
  - [coq.helmert_inverse_is_left_right_inverse()](coq/helmert.v:1)
- Extraction plan to OCaml with C ABI; Rust safe engine and Python analyst API specs (interfaces only in this phase)
  - [rust.GeodeticRegistry::get_transform_with()](rust/kernel/src/registry.rs:1)
  - [rust.Transform::forward()](rust/kernel/src/lib.rs:1), [rust.Transform::inverse()](rust/kernel/src/lib.rs:1), [rust.Transform::max_error()](rust/kernel/src/lib.rs:1)
  - [python.GeodeticRegistry.get_transform()](python/geodetic/__init__.py:1)
- Hybrid selection policy with formal_only default and hybrid opt-in (see [docs/hybrid_spec.md](docs/hybrid_spec.md))
- Organization policy and precedence (per-request > env GEODETIC_POLICY_JSON > org policy file) (see [docs/policy_spec.md](docs/policy_spec.md), [config/policy.toml](config/policy.toml))
- Acceptance criteria targeting horizontal-only validation within UCSC bbox (see [docs/acceptance_criteria.md](docs/acceptance_criteria.md))
- GCP governance: NGS datasheets + Santa Cruz County survey control; template schema at [tests/data/gcps_nad27_ucsc.csv](tests/data/gcps_nad27_ucsc.csv)

Explicit default-off empirical aids
- Grid-shift surfaces (e.g., NADCON, NTV2)
  - Visible in UI but OFF by default.
  - Labeled as empirical (non-formal).
  - Disabled entirely when trust mode is formal_only and compliance.enforce_formal_only = true.
  - Enabling requires hybrid mode and updates the returned certificate with empirical residuals (see [docs/hybrid_spec.md](docs/hybrid_spec.md)).
- Geoid models (orthometric height conversions)
  - Hidden in v0.1; may be considered in v0.1.x or v0.2.

Out of scope (v0.1)
- Deep floating-point roundoff proofs (Flocq/Coq-Interval) — deferred to v0.2.
- National/global NAD27 coverage with single Helmert — MVP restricts to UCSC bbox.
- Default-on grid-shift behavior — off by default and never auto-enabled.
- Vertical accuracy acceptance — v0.1 acceptance is horizontal-only.
- Production CI packaging of empirical datasets — only formal kernel and configuration governance are targeted in v0.1.

Disclaimers and governance
- Single Helmert is region-limited: do not apply beyond declared bbox in [profiles/nad27_ucsc.toml](profiles/nad27_ucsc.toml).
- All runs produce a certificate including trust_mode, epoch_source, policy_source_chain, and region_of_validity (see [docs/hybrid_spec.md](docs/hybrid_spec.md)).
- Policy changes must be auditable; include content hashes for [config/policy.toml](config/policy.toml) and GEODETIC_POLICY_JSON in certificates (see [docs/policy_spec.md](docs/policy_spec.md)).

Roadmap pointers
- v0.1.1: optional empirical grid-shift plugin enablement under hybrid, expanded stress harness reporting.
- v0.2: floating-point error bounds (Flocq/Coq-Interval), additional frames/profiles, geoid integration under hybrid, broader regions.

References
- [docs/hybrid_spec.md](docs/hybrid_spec.md)
- [docs/policy_spec.md](docs/policy_spec.md)
- [docs/acceptance_criteria.md](docs/acceptance_criteria.md)
- [profiles/nad27_ucsc.toml](profiles/nad27_ucsc.toml)
- [tests/data/gcps_nad27_ucsc.csv](tests/data/gcps_nad27_ucsc.csv)