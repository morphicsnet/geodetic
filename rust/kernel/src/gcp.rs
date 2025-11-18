// GCP CSV loader and helpers (v0.1 scaffolding)
//
// Reads Ground Control Point pairs used for validation and calibration.
// Schema corresponds to tests/data/gcps_nad27_ucsc.csv header defined in docs/acceptance_criteria.md.
//
// Note:
// - This module is for validation harnesses; it does not embed any region-specific logic.
// - All region specifics remain in TOML profiles or external datasets.

use crate::{Crs, Degrees, Geodetic, Meters};
use anyhow::{anyhow, Context, Result};
use serde::Deserialize;

#[derive(Debug, Clone, Deserialize)]
pub struct RawGcpRow {
    pub old_lat: f64,
    pub old_lon: f64,
    pub old_h: f64,
    pub new_lat: f64,
    pub new_lon: f64,
    pub new_h: f64,

    // Modern frame metadata
    #[serde(default)]
    pub frame_id: Option<String>,
    #[serde(default)]
    pub epoch: Option<f64>,

    // Provenance
    #[serde(default)]
    pub source_id: Option<String>,
    #[serde(default)]
    pub source_accuracy_m: Option<f64>,
    #[serde(default)]
    pub point_id: Option<String>,

    // Optional metadata
    #[serde(default)]
    pub capture_date: Option<String>,
    #[serde(default)]
    pub method: Option<String>,
    #[serde(default)]
    pub remarks: Option<String>,
}

impl RawGcpRow {
    pub fn old_point_with_crs(&self, old_crs: &Crs) -> Geodetic {
        Geodetic {
            lat: Degrees(self.old_lat),
            lon: Degrees(self.old_lon),
            h: Meters(self.old_h),
            crs: old_crs.clone(),
        }
    }

    pub fn new_point_with_default_crs(&self, default_new_crs: &Crs) -> Geodetic {
        let crs = match &self.frame_id {
            Some(fid) if !fid.is_empty() => Crs(fid.clone()),
            _ => default_new_crs.clone(),
        };
        Geodetic {
            lat: Degrees(self.new_lat),
            lon: Degrees(self.new_lon),
            h: Meters(self.new_h),
            crs,
        }
    }
}

/// Load GCP rows from a CSV file path.
/// - Returns Ok(vec) on success; empty vec if file exists but only contains header/no rows.
/// - Errors if file cannot be read or parsed.
pub fn load_gcps(path: &str) -> Result<Vec<RawGcpRow>> {
    let mut rdr = csv::ReaderBuilder::new()
        .has_headers(true)
        .flexible(true) // allow optional trailing fields
        .from_path(path)
        .with_context(|| format!("Failed to open GCP CSV '{}'", path))?;

    let mut out = Vec::new();
    for rec in rdr.deserialize() {
        let row: RawGcpRow = rec.with_context(|| "Failed to parse GCP CSV row")?;
        out.push(row);
    }
    Ok(out)
}

/// Compute simple statistics (median and p95) for a slice of values (meters).
/// Returns (median, p95). For empty input, returns (0.0, 0.0).
pub fn median_p95(mut values: Vec<f64>) -> (f64, f64) {
    if values.is_empty() {
        return (0.0, 0.0);
    }
    values.sort_by(|a, b| a.partial_cmp(b).unwrap_or(std::cmp::Ordering::Equal));
    let n = values.len();
    let median = if n % 2 == 1 {
        values[n / 2]
    } else {
        (values[n / 2 - 1] + values[n / 2]) * 0.5
    };
    let p95_index = ((n as f64) * 0.95).ceil().clamp(1.0, n as f64) as usize - 1;
    let p95 = values[p95_index];
    (median, p95)
}

/// Validate that a CRS id is non-empty and plausible (basic check only).
pub fn validate_crs_id(id: &str) -> Result<()> {
    if id.trim().is_empty() {
        return Err(anyhow!("CRS id must not be empty"));
    }
    Ok(())
}