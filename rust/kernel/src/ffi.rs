// FFI scaffolding to the Coq-extracted OCaml kernel (v0.1)
//
// Intent:
// - Provide compile-ready placeholders so the kernel crate builds and tests can run.
// - Centralize future dynamic/static linking to the verified OCaml C ABI.
// - Expose helper functions that return placeholders until FFI is wired.
//
// Notes:
// - No external linking is performed in v0.1 scaffolding.
// - Verified epsilon and algorithm calls will be provided by OCaml C stubs later.

use crate::Meters;

#[cfg(feature = "dl")]
mod dl {
    use super::*;
    use libloading::{Library, Symbol};
    use std::env;
    use std::ffi::CString;
    use std::sync::Once;

    fn load_lib() -> Option<Library> {
        let path = env::var("GEODETIC_VERIFIED_LIB").ok()?;
        // Safety: path provided by operator; symbol lookups are fallible and guarded.
        unsafe { Library::new(path).ok() }
    }

    static INIT: Once = Once::new();

    fn try_init() {
        INIT.call_once(|| {
            if let Some(lib) = load_lib() {
                unsafe {
                    if let Ok(init) = lib.get::<unsafe extern "C" fn() -> i32>(b"geodetic_init_verified_kernel\0") {
                        let _ = init();
                    }
                }
            }
        });
    }

    pub fn max_error_if_available() -> Option<Meters> {
        try_init();
        let lib = load_lib()?;
        unsafe {
            let func: Symbol<unsafe extern "C" fn() -> f64> =
                lib.get(b"geodetic_get_max_error_m\0").ok()?;
            Some(Meters(func()))
        }
    }

    pub fn verified_forward(
        from_crs: &str,
        to_crs: &str,
        lat_deg: f64,
        lon_deg: f64,
        h_m: f64,
    ) -> Option<(f64, f64, f64)> {
        try_init();
        let lib = load_lib()?;
        unsafe {
            type FnType = unsafe extern "C" fn(
                *const i8,
                *const i8,
                f64,
                f64,
                f64,
                *mut f64,
                *mut f64,
                *mut f64,
            ) -> i32;
            let func: Symbol<FnType> = lib.get(b"geodetic_helmert_forward\0").ok()?;
            let c_from = CString::new(from_crs).ok()?;
            let c_to = CString::new(to_crs).ok()?;
            let mut out_lat = 0.0f64;
            let mut out_lon = 0.0f64;
            let mut out_h = 0.0f64;
            let rc = func(
                c_from.as_ptr(),
                c_to.as_ptr(),
                lat_deg,
                lon_deg,
                h_m,
                &mut out_lat,
                &mut out_lon,
                &mut out_h,
            );
            if rc == 0 {
                Some((out_lat, out_lon, out_h))
            } else {
                None
            }
        }
    }

    pub fn verified_inverse(
        from_crs: &str,
        to_crs: &str,
        lat_deg: f64,
        lon_deg: f64,
        h_m: f64,
    ) -> Option<(f64, f64, f64)> {
        try_init();
        let lib = load_lib()?;
        unsafe {
            type FnType = unsafe extern "C" fn(
                *const i8,
                *const i8,
                f64,
                f64,
                f64,
                *mut f64,
                *mut f64,
                *mut f64,
            ) -> i32;
            let func: Symbol<FnType> = lib.get(b"geodetic_helmert_inverse\0").ok()?;
            let c_from = CString::new(from_crs).ok()?;
            let c_to = CString::new(to_crs).ok()?;
            let mut out_lat = 0.0f64;
            let mut out_lon = 0.0f64;
            let mut out_h = 0.0f64;
            let rc = func(
                c_from.as_ptr(),
                c_to.as_ptr(),
                lat_deg,
                lon_deg,
                h_m,
                &mut out_lat,
                &mut out_lon,
                &mut out_h,
            );
            if rc == 0 {
                Some((out_lat, out_lon, out_h))
            } else {
                None
            }
        }
    }
}

#[cfg(not(feature = "dl"))]
mod dl {
    use super::*;
    pub fn max_error_if_available() -> Option<Meters> {
        None
    }
    pub fn verified_forward(
        _from_crs: &str,
        _to_crs: &str,
        _lat_deg: f64,
        _lon_deg: f64,
        _h_m: f64,
    ) -> Option<(f64, f64, f64)> {
        None
    }
    pub fn verified_inverse(
        _from_crs: &str,
        _to_crs: &str,
        _lat_deg: f64,
        _lon_deg: f64,
        _h_m: f64,
    ) -> Option<(f64, f64, f64)> {
        None
    }
}

/// Returns the certificate-backed epsilon when available, else the placeholder.
pub fn max_error() -> Meters {
    dl::max_error_if_available().unwrap_or_else(|| max_error_placeholder())
}
/// Returns whether the verified OCaml kernel is currently available (linked and loadable).
pub fn is_available() -> bool {
    dl::max_error_if_available().is_some()
}

/// Returns a placeholder for the formally certified round-trip error bound (epsilon).
/// Once FFI is integrated, this will query the certificate produced by the Coq/OCaml kernel.
pub fn max_error_placeholder() -> Meters {
    // Placeholder consistent with acceptance thresholds; replaced by certificate-backed value later.
    Meters(0.25)
}


/// Future: initialize/link the verified kernel (e.g., dlopen a shared library or call static symbols).
/// Returns true on successful initialization.
/// Scaffolding: no-op returning false.
pub fn init_verified_kernel() -> bool {
    false
}

/// Future: perform a verified forward transformation via OCaml C ABI if available.
#[allow(unused_variables)]
pub fn verified_forward(
    from_crs: &str,
    to_crs: &str,
    lat_deg: f64,
    lon_deg: f64,
    h_m: f64,
) -> Option<(f64, f64, f64)> {
    dl::verified_forward(from_crs, to_crs, lat_deg, lon_deg, h_m)
}

/// Future: perform a verified inverse transformation via OCaml C ABI if available.
#[allow(unused_variables)]
pub fn verified_inverse(
    from_crs: &str,
    to_crs: &str,
    lat_deg: f64,
    lon_deg: f64,
    h_m: f64,
) -> Option<(f64, f64, f64)> {
    dl::verified_inverse(from_crs, to_crs, lat_deg, lon_deg, h_m)
}