Hybrid Policy Specification v0.1

Purpose
- Define sources, schema, precedence, and resolution for runtime policy that governs trust mode, frame menu, epoch defaults, vertical policy, and plugin visibility.

Scope and decisions (v0.1)
- Default frames offered: WGS84 G2139, ITRF2014.
- Default trust mode: formal_only.
- Vertical default: horizontal_only (heights_passthrough optional).
- Grid-shift plugins: visible, default off; empirical label; disabled under compliance formal_only.
- Epoch policy: per-frame defaults with global fallback = 2022.0; free numeric override allowed.

Policy sources
1) Per-request override (highest precedence).
2) Environment variable GEODETIC_POLICY_JSON (JSON).
3) Organization policy file config/policy.toml (TOML).

Precedence rules
- Per-request override > env GEODETIC_POLICY_JSON > config/policy.toml.
- Missing keys fall through to the next source.
- Higher-precedence constraints cannot be relaxed by lower precedence.
- Compliance flags set at any source restrict lower levels.

Keys (canonical)
- trust_mode_default: "formal_only" | "hybrid"
- permitted_frames: ["WGS84_G2139", "ITRF2014", ...]
- default_epoch:
  - per_frame: map { "WGS84_G2139" = 2020.0, "ITRF2014" = 2010.0, ... }
  - global_fallback: 2022.0
- vertical_default: "horizontal_only" | "heights_passthrough"
- plugins.grid_shift.visible: bool
- plugins.grid_shift.enabled_default: bool
- compliance.enforce_formal_only: bool
- compliance.allow_epoch_override: bool
- region_policies (optional): array of region configs with allowed frames, epoch windows, plugin visibility

Schema: config/policy.toml (TOML)

[policy]
trust_mode_default = "formal_only"
vertical_default   = "horizontal_only"

permitted_frames = ["WGS84_G2139", "ITRF2014"]

[policy.default_epoch.per_frame]
WGS84_G2139 = 2020.0
ITRF2014    = 2010.0

[policy.default_epoch]
global_fallback = 2022.0

[policy.plugins.grid_shift]
visible = true
enabled_default = false

[policy.compliance]
enforce_formal_only   = false
allow_epoch_override  = true

# Optional per-region constraints (illustrative only)
[[policy.region_policies]]
id = "UCSC_NAD27_BBOX"
bbox = { west=-122.31, south=36.75, east=-121.81, north=37.25 }
permitted_frames = ["WGS84_G2139","ITRF2014"]
grid_shift_visible = true

Schema: GEODETIC_POLICY_JSON (JSON)

{
  "policy": {
    "trust_mode_default": "formal_only",
    "vertical_default": "horizontal_only",
    "permitted_frames": ["WGS84_G2139", "ITRF2014"],
    "default_epoch": {
      "per_frame": { "WGS84_G2139": 2020.0, "ITRF2014": 2010.0 },
      "global_fallback": 2022.0
    },
    "plugins": { "grid_shift": { "visible": true, "enabled_default": false } },
    "compliance": { "enforce_formal_only": false, "allow_epoch_override": true }
  }
}

Per-request override (spec)
- Rust call: [rust.GeodeticRegistry::get_transform_with()](rust/kernel/src/registry.rs:1)
  - Params: trust_mode, frame_id, epoch_opt, vertical_policy, plugins.
- Python call: [python.GeodeticRegistry.get_transform()](python/geodetic/__init__.py:1)
  - Kwargs: trust_mode, frame, epoch, vertical, plugins.
- Both calls may include a policy_override object mirroring keys above; any provided fields take precedence and are recorded in the certificate.

Resolution algorithm (informal)
1) Initialize effective policy from config/policy.toml if present.
2) Merge GEODETIC_POLICY_JSON on top.
3) Merge per-request override on top.
4) Apply compliance restrictions (e.g., enforce_formal_only hides or refuses empirical plugins).
5) If epoch not provided, choose per-frame default else global_fallback; if still missing, return policy resolution error.
6) Validate selected frame is allowed by permitted_frames; else error.
7) Emit policy_source_chain into certificate.

Compliance behavior
- If enforce_formal_only = true:
  - trust_mode is forced to formal_only.
  - plugins list must be empty; else policy violation.
- If allow_epoch_override = false:
  - Per-request epoch is ignored; use resolved default.

Interaction with Hybrid selection
- The selection UX and runtime behavior are defined in [docs/hybrid_spec.md](docs/hybrid_spec.md).
- Certificates must include epoch_source and policy_source_chain, see hybrid spec.

Certificate fields touched by policy
- trust.trust_mode
- frame_epoch.frame_id
- frame_epoch.epoch_applied
- frame_epoch.epoch_source (per_request | env | policy_file | fallback)
- empirical_plugins[*] visibility and enabled state
- region_of_validity (if region policy applied)

Auditability requirements
- Log the effective policy and its source chain at INFO level when a registry is constructed in debug or test modes.
- Include content hash of policy sources in the certificate: policy_file_hash and env_json_hash when present.

Error handling
- PolicyNotFound: no policy sources present and no per-request override.
- PolicyViolation: request conflicts with compliance or permitted_frames.
- EpochResolutionError: no epoch could be resolved for the chosen frame and no global fallback provided.

References to code interfaces (spec only)
- [rust.TrustMode::FormalOnly()](rust/kernel/src/lib.rs:1), [rust.TrustMode::Hybrid()](rust/kernel/src/lib.rs:1)
- [rust.GeodeticRegistry::get_transform_with()](rust/kernel/src/registry.rs:1)
- [python.GeodeticRegistry.get_transform()](python/geodetic/__init__.py:1)
- [coq.ecef_geodetic_converges()](coq/ecef_geodetic.v:1), [coq.ecef_geodetic_inverse_within_epsilon()](coq/ecef_geodetic.v:1), [coq.helmert_inverse_is_left_right_inverse()](coq/helmert.v:1)

Versioning
- This spec targets v0.1 and may evolve without backward-incompatible changes in 0.1.x; breaking changes will be called out in 0.2.0.