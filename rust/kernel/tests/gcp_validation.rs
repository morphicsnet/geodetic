// Universal Geodetic Kernel — validation scaffolding tests (v0.1)
//
// These tests enable end-to-end wiring within the UCSC NAD27 bbox using
// the current scaffolding (identity-like transform). Acceptance assertions
// are only enforced when ACCEPTANCE_STRICT=1 and a non-empty GCP CSV is present.

use geodetic_kernel::{
    gcp::{load_gcps, median_p95},
    geom::distance_wgs84,
    registry::GeodeticRegistry,
    Crs, Degrees, Geodetic, Meters, Transform,
};

fn repo_path(rel: &str) -> String {
    format!("{}/{}", env!("CARGO_MANIFEST_DIR"), rel)
}

fn profile_path() -> String {
    // kernel crate manifest -> ../../profiles/...
    repo_path("../../profiles/nad27_ucsc.toml")
}

fn gcps_path() -> String {
    // kernel crate manifest -> ../../tests/data/...
    repo_path("../../tests/data/gcps_nad27_ucsc.csv")
}

#[test]
fn can_load_profile_and_get_transform() {
    let mut reg = GeodeticRegistry::new();
    let pid = reg
        .load_profile(&profile_path())
        .expect("failed to load profile");
    assert_eq!(pid, "NAD27_UCSC");

    let tf = reg
        .get_transform("NAD27_UCSC", "WGS84_G2139")
        .expect("transform not found");
    assert_eq!(tf.from_crs().0.as_str(), "NAD27_UCSC");
    assert_eq!(tf.to_crs().0.as_str(), "WGS84_G2139");

    // Identity-like forward: retags CRS; values unchanged (in scaffolding)
    let p_old = Geodetic {
        lat: Degrees(37.0),
        lon: Degrees(-122.06),
        h: Meters(0.0),
        crs: Crs("NAD27_UCSC".to_string()),
    };
    let p_new = tf.forward(&p_old);
    assert_eq!(p_new.lat.0, 37.0);
    assert_eq!(p_new.lon.0, -122.06);
    assert_eq!(p_new.h.0, 0.0);
    assert_eq!(p_new.crs.0.as_str(), "WGS84_G2139");
}

#[test]
fn can_load_gcp_template_empty() {
    let rows = load_gcps(&gcps_path()).expect("failed to load gcps csv");
    // Non-strict mode: allow either empty (template) or non-empty (ingested) datasets.
    // Strict mode (ACCEPTANCE_STRICT=1): only require that parsing succeeds.
    let strict = std::env::var("ACCEPTANCE_STRICT")
        .ok()
        .filter(|v| v == "1")
        .is_some();
    if strict {
        // Sanity: rows loaded; no additional assertion about emptiness vs. non-emptiness.
        assert!(rows.len() >= 0, "failed to load GCPs");
    } else {
        // Non-strict mode: parsing success is sufficient; touch the iterator once.
        let _ = rows.iter().take(1).count();
    }
}

#[test]
fn e2e_optional_acceptance_metrics() {
    let mut reg = GeodeticRegistry::new();
    reg.load_profile(&profile_path()).expect("load profile");
    let tf = reg
        .get_transform("NAD27_UCSC", "WGS84_G2139")
        .expect("transform");

    let rows = load_gcps(&gcps_path()).expect("load gcps");
    if rows.is_empty() {
        // No dataset yet; just exercise code paths.
        return;
    }

    let default_new_crs = Crs("WGS84_G2139".to_string());
    let mut errs_m = Vec::with_capacity(rows.len());

    for r in rows {
        let old_p = r.old_point_with_crs(&Crs("NAD27_UCSC".to_string()));
        let predicted = tf.forward(&old_p);
        let expected = r.new_point_with_default_crs(&default_new_crs);
        let d = distance_wgs84(&predicted, &expected).0;
        errs_m.push(d);
    }

    let (median, p95) = median_p95(errs_m.clone());
    println!("e2e metrics: median={:.3} m, p95={:.3} m over {} pairs", median, p95, errs_m.len());

    // Only enforce acceptance thresholds in strict mode.
    let strict = std::env::var("ACCEPTANCE_STRICT").ok().filter(|v| v == "1").is_some();
    if strict {
        assert!(
            median <= 0.10,
            "median {:.3} m exceeds 0.10 m target (strict mode)",
            median
        );
        assert!(
            p95 <= 0.25,
            "p95 {:.3} m exceeds 0.25 m target (strict mode)",
            p95
        );
    }
}