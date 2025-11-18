use geodetic_kernel::Transform;
// Policy and profile precedence tests (v0.1 scaffolding)
use once_cell::sync::Lazy;
use std::sync::Mutex;

// Global lock to serialize environment variable mutations across tests.
static ENV_LOCK: Lazy<Mutex<()>> = Lazy::new(|| Mutex::new(()));
//
// These tests verify that:
// 1) Policy permitted_frames from GEODETIC_POLICY_JSON is enforced.
// 2) A transform to a disallowed frame is rejected by the registry.
// 3) A transform to an allowed frame succeeds, provided the profile supports it.
//
// Note: Tests set and clear GEODETIC_POLICY_JSON. Environment is process-global;
// running tests in parallel may introduce flakiness. If observed, run with:
//   cargo test -- --test-threads 1

use geodetic_kernel::registry::GeodeticRegistry;
use std::env;

fn repo_path(rel: &str) -> String {
    format!("{}/{}", env!("CARGO_MANIFEST_DIR"), rel)
}

fn profile_path() -> String {
    // kernel crate manifest -> ../../profiles/...
    repo_path("../../profiles/nad27_ucsc.toml")
}

#[test]
fn policy_disallows_wgs84_when_not_permitted() {
    let _guard = ENV_LOCK.lock().unwrap();
    // Permit only ITRF2014; disallow WGS84_G2139
    let policy_json = r#"
    {
      "policy": {
        "permitted_frames": ["ITRF2014"],
        "compliance": { "enforce_formal_only": false }
      }
    }
    "#;
    env::set_var("GEODETIC_POLICY_JSON", policy_json);

    let mut reg = GeodeticRegistry::new();
    reg.load_profile(&profile_path()).expect("load profile");

    // Transform to a disallowed frame must fail
    let err = reg
        .get_transform("NAD27_UCSC", "WGS84_G2139")
        .expect_err("expected disallowed frame to be rejected");
    assert!(
        err.to_string().contains("not permitted"),
        "unexpected error: {err}"
    );

    // Allowed frame must succeed
    let tf_ok = reg
        .get_transform("NAD27_UCSC", "ITRF2014")
        .expect("ITRF2014 should be permitted");
    assert_eq!(tf_ok.to_crs().0.as_str(), "ITRF2014");

    env::remove_var("GEODETIC_POLICY_JSON");
}

#[test]
fn policy_allows_wgs84_when_permitted() {
    let _guard = ENV_LOCK.lock().unwrap();
    // Rely on file policy (config/policy.toml) which permits both frames.
    // Ensure no env override is present.
    env::remove_var("GEODETIC_POLICY_JSON");

    let mut reg = GeodeticRegistry::new();
    reg.load_profile(&profile_path()).expect("load profile");

    // Both should succeed under file policy
    reg.get_transform("NAD27_UCSC", "WGS84_G2139")
        .expect("WGS84_G2139 should be permitted by file policy");
    reg.get_transform("NAD27_UCSC", "ITRF2014")
        .expect("ITRF2014 should be permitted by file policy");
}