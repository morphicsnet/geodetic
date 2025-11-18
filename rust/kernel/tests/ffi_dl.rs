// FFI dynamic loading integration test (dl feature)
// Loads the C stub library and verifies identity forward mapping via OCaml C ABI.

#[cfg(feature = "dl")]
mod dl_tests {
    use geodetic_kernel::ffi;

    fn have_lib() -> bool {
        std::env::var("GEODETIC_VERIFIED_LIB").is_ok()
    }

    #[test]
    fn dl_stub_library_loads_and_identity_forward() {
        if !have_lib() {
            eprintln!("GEODETIC_VERIFIED_LIB not set; skipping dl test");
            return;
        }
        assert!(ffi::is_available(), "ffi::is_available() should be true when library present");
        let res = ffi::verified_forward("NAD27_UCSC","WGS84_G2139", 37.0, -122.06, 0.0);
        assert!(res.is_some(), "verified_forward should be available");
        let (lat, lon, h) = res.unwrap();
        assert!((lat - 37.0).abs() <= 1e-12);
        assert!((lon + 122.06).abs() <= 1e-12);
        assert!(h.abs() <= 1e-12);
    }

    #[test]
    fn dl_max_error_exposed() {
        if !have_lib() {
            eprintln!("GEODETIC_VERIFIED_LIB not set; skipping dl test");
            return;
        }
        let m = ffi::max_error();
        assert!(m.0 > 0.0, "epsilon from library should be positive");
    }
}