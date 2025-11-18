// Registry, profile loader, and policy resolution (v0.1 scaffolding)
//
// Goals in scaffolding:
// - Load region-specific TOML profiles (data only) without embedding any country logic.
// - Resolve a TransformHandle between a datum id and a target modern frame id.
// - Enforce minimal policy checks (permitted frames; formal_only placeholder) with precedence slots.
// - Provide signatures compatible with specs; real FFI-backed algorithms land later.
//
// Notes:
// - Transform behavior is identity-like in scaffolding (see TransformHandle in lib.rs).
// - Policy precedence (per-request > env > policy file) will be expanded incrementally.
// - Helmert parameters are parsed and stored but not yet applied in this phase.

use crate::{Crs, TransformHandle};
use crate::ffi;
#[cfg(feature = "unverified")]
use crate::{HelmertParams, AlgoData};
use anyhow::{anyhow, Result};
use serde::Deserialize;
use std::collections::HashMap;
use std::fs;

#[cfg(feature = "unverified")]
const WGS84_A: f64 = 6378137.0;
#[cfg(feature = "unverified")]
const WGS84_F: f64 = 1.0 / 298.257223563;

#[derive(Debug, Clone, Deserialize)]
pub struct DatumSection {
    pub id: String,
    pub ellipsoid_semi_major_m: f64,
    pub flattening: f64,
}

#[derive(Debug, Clone, Deserialize)]
pub struct ExtentBbox {
    pub west: f64,
    pub south: f64,
    pub east: f64,
    pub north: f64,
}

#[derive(Debug, Clone, Deserialize)]
pub struct Region {
    pub extent_bbox: ExtentBbox,
    pub description: Option<String>,
}

#[derive(Debug, Clone, Deserialize)]
pub struct Helmert {
    pub dx_m: f64,
    pub dy_m: f64,
    pub dz_m: f64,
    pub rx_arcsec: f64,
    pub ry_arcsec: f64,
    pub rz_arcsec: f64,
    pub scale_ppm: f64,
}

#[derive(Debug, Clone, Deserialize)]
pub struct Targets {
    pub frames: Vec<String>,
}

#[derive(Debug, Clone, Deserialize)]
pub struct Validation {
    pub gcp_csv: Option<String>,
    pub region_of_validity: Option<String>,
}

#[derive(Debug, Clone, Deserialize)]
pub struct Metadata {
    pub version: Option<String>,
    pub source: Option<String>,
    pub license: Option<String>,
    pub disclaimer: Option<String>,
}

#[derive(Debug, Clone, Deserialize)]
pub struct Profile {
    pub datum: DatumSection,
    pub region: Region,
    pub helmert: Helmert,
    pub targets: Targets,
    pub validation: Option<Validation>,
    pub metadata: Option<Metadata>,
}

// -------------------------
// Policy scaffolding
// -------------------------

#[derive(Debug, Clone, Default)]
pub struct Policy {
    pub permitted_frames: Option<Vec<String>>,
    pub enforce_formal_only: bool,
}

impl Policy {
    pub fn load() -> Self {
        // Load from file
        let file_policy = load_policy_from_toml("config/policy.toml").unwrap_or_default();

        // Load env override (JSON)
        let env_policy = load_policy_from_env_json().unwrap_or_default();

        // Precedence: env > file
        Policy {
            permitted_frames: env_policy
                .permitted_frames
                .or(file_policy.permitted_frames),
            enforce_formal_only: env_policy.enforce_formal_only || file_policy.enforce_formal_only,
        }
    }

    pub fn frame_permitted(&self, frame: &str) -> bool {
        match &self.permitted_frames {
            Some(list) => list.iter().any(|f| f == frame),
            None => true,
        }
    }
}

#[derive(Debug, Clone, Default, Deserialize)]
struct PolicyToml {
    policy: Option<PolicyTomlInner>,
}

#[derive(Debug, Clone, Default, Deserialize)]
struct PolicyTomlInner {
    permitted_frames: Option<Vec<String>>,
    compliance: Option<ComplianceSection>,
}

#[derive(Debug, Clone, Default, Deserialize)]
struct ComplianceSection {
    #[serde(default)]
    enforce_formal_only: bool,
}

fn load_policy_from_toml(path: &str) -> Result<Policy> {
    let s = fs::read_to_string(path)?;
    let parsed: PolicyToml = toml::from_str(&s)?;
    let mut result = Policy::default();
    if let Some(inner) = parsed.policy {
        result.permitted_frames = inner.permitted_frames;
        if let Some(c) = inner.compliance {
            result.enforce_formal_only = c.enforce_formal_only;
        }
    }
    Ok(result)
}

#[derive(Debug, Clone, Default, Deserialize)]
struct PolicyJson {
    policy: Option<PolicyJsonInner>,
}

#[derive(Debug, Clone, Default, Deserialize)]
struct PolicyJsonInner {
    permitted_frames: Option<Vec<String>>,
    compliance: Option<ComplianceJson>,
}

#[derive(Debug, Clone, Default, Deserialize)]
struct ComplianceJson {
    #[serde(default)]
    enforce_formal_only: bool,
}

fn load_policy_from_env_json() -> Result<Policy> {
    let v = std::env::var("GEODETIC_POLICY_JSON").ok();
    if v.is_none() {
        return Ok(Policy::default());
    }
    let parsed: PolicyJson = serde_json::from_str(&v.unwrap())?;
    let mut result = Policy::default();
    if let Some(inner) = parsed.policy {
        result.permitted_frames = inner.permitted_frames;
        if let Some(c) = inner.compliance {
            result.enforce_formal_only = c.enforce_formal_only;
        }
    }
    Ok(result)
}

#[cfg(feature = "unverified")]
fn unverified_enabled() -> bool {
    if let Ok(v) = std::env::var("GEODETIC_ENABLE_UNVERIFIED") {
        let v = v.to_ascii_lowercase();
        v == "1" || v == "true" || v == "yes"
    } else {
        false
    }
}

// -------------------------
// Registry
// -------------------------

pub struct GeodeticRegistry {
    profiles: HashMap<String, Profile>,
    policy: Policy,
}

impl Default for GeodeticRegistry {
    fn default() -> Self {
        Self::new()
    }
}

impl GeodeticRegistry {
    pub fn new() -> Self {
        Self {
            profiles: HashMap::new(),
            policy: Policy::load(),
        }
    }

    // Load a profile TOML file and register datum.id
    pub fn load_profile(&mut self, path: &str) -> Result<String> {
        let s = fs::read_to_string(path)?;
        let profile: Profile = toml::from_str(&s)?;
        let id = profile.datum.id.clone();
        self.profiles.insert(id.clone(), profile);
        Ok(id)
    }

    // Retrieve a transform handle between from_id and to_id if a profile supports it.
    // - from_id: datum id (e.g., "NAD27_UCSC") or a modern frame id if inverse is desired
    // - to_id:   target frame id (e.g., "WGS84_G2139") or the datum id if inverse is desired
    //
    // Policy checks:
    // - If a permitted_frames list exists, 'to_id' must be included.
    pub fn get_transform(&self, from_id: &str, to_id: &str) -> Result<TransformHandle> {
        if !self.policy.frame_permitted(to_id) {
            return Err(anyhow!(
                "Frame '{}' is not permitted by policy",
                to_id
            ));
        }

        let mut found: Option<&Profile> = None;

        for p in self.profiles.values() {
            // forward: datum -> one of targets.frames
            if from_id == p.datum.id && p.targets.frames.iter().any(|f| f == to_id) {
                found = Some(p);
                break;
            }
            // inverse: one of targets.frames -> datum
            if to_id == p.datum.id && p.targets.frames.iter().any(|f| f == from_id) {
                found = Some(p);
                break;
            }
        }

        let _profile = found.ok_or_else(|| {
            anyhow!(
                "No available transform mapping '{}' -> '{}' in loaded profiles",
                from_id,
                to_id
            )
        })?;

        // Prefer certificate epsilon when available; fallback to placeholder.
        let placeholder_epsilon = ffi::max_error();

        // When compiled with 'unverified' feature and policy allows,
        // attach algorithm parameters so the runtime can compute non-identity transforms.
        #[cfg(feature = "unverified")]
        {
            if !self.policy.enforce_formal_only && unverified_enabled() {
                let p = _profile;

                // Determine direction and select ellipsoids
                let datum_to_frame = from_id == p.datum.id;
                let (src_a, src_f, dst_a, dst_f) = if datum_to_frame {
                    (p.datum.ellipsoid_semi_major_m, p.datum.flattening, WGS84_A, WGS84_F)
                } else {
                    (WGS84_A, WGS84_F, p.datum.ellipsoid_semi_major_m, p.datum.flattening)
                };

                let helm = HelmertParams {
                    dx_m: p.helmert.dx_m,
                    dy_m: p.helmert.dy_m,
                    dz_m: p.helmert.dz_m,
                    rx_arcsec: p.helmert.rx_arcsec,
                    ry_arcsec: p.helmert.ry_arcsec,
                    rz_arcsec: p.helmert.rz_arcsec,
                    scale_ppm: p.helmert.scale_ppm,
                };

                let algo = AlgoData { src_a, src_f, dst_a, dst_f, helmert: helm, datum_to_frame };

                return Ok(TransformHandle::with_algo(
                    Crs(from_id.to_string()),
                    Crs(to_id.to_string()),
                    placeholder_epsilon,
                    algo,
                ));
            }
        }

        Ok(TransformHandle::new(
            Crs(from_id.to_string()),
            Crs(to_id.to_string()),
            placeholder_epsilon,
        ))
    }

    // Extended API per spec; parameters are accepted but not yet used in scaffolding.
    // trust_mode, epoch, vertical, and plugins will influence resolution later.
    pub fn get_transform_with(
        &self,
        from_id: &str,
        to_id: &str,
        _trust_mode: Option<&str>,
        _epoch: Option<f64>,
        _vertical_policy: Option<&str>,
        _plugins: Option<&[&str]>,
    ) -> Result<TransformHandle> {
        self.get_transform(from_id, to_id)
    }
}