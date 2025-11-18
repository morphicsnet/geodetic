pub mod gcp;
// Universal Geodetic Kernel - Rust runtime (v0.1 scaffolding)
//
// NOTE:
// - This is a compile-ready skeleton to unblock P0.4..P0.7 tasks.
// - No verified algorithms are implemented yet; forward/inverse currently act as an identity mapping
//   (lat/lon/h copied; CRS tag switched) to enable wiring, loaders, and tests to be authored.
// - Formal-only enforcement, FFI to OCaml, and certified epsilon exposure are added in later tasks.

pub mod geom;
pub mod registry;
pub mod ffi;
#[cfg(feature = "unverified")]
pub mod algo;

use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, Serialize, Deserialize, PartialEq, Eq)]
pub struct Crs(pub String);

#[derive(Clone, Copy, Debug, Serialize, Deserialize, PartialEq)]
pub struct Degrees(pub f64);

#[derive(Clone, Copy, Debug, Serialize, Deserialize, PartialEq)]
pub struct Meters(pub f64);

#[derive(Clone, Debug, Serialize, Deserialize, PartialEq)]
pub struct Geodetic {
    pub lat: Degrees,
    pub lon: Degrees,
    pub h: Meters,
    pub crs: Crs,
}

// 7-parameter Bursa–Wolf Helmert parameters (universal, small-angle)
#[allow(dead_code)]
#[derive(Clone, Debug, Serialize, Deserialize, PartialEq)]
pub struct HelmertParams {
    pub dx_m: f64,
    pub dy_m: f64,
    pub dz_m: f64,
    pub rx_arcsec: f64,
    pub ry_arcsec: f64,
    pub rz_arcsec: f64,
    pub scale_ppm: f64,
}

#[cfg(feature = "unverified")]
#[derive(Clone, Debug)]
pub struct AlgoData {
    pub src_a: f64,
    pub src_f: f64,
    pub dst_a: f64,
    pub dst_f: f64,
    pub helmert: HelmertParams,
    pub datum_to_frame: bool,
}

// Core transformation trait (to be backed by Coq-certified OCaml library via FFI in later steps)
pub trait Transform {
    fn from_crs(&self) -> &Crs;
    fn to_crs(&self) -> &Crs;

    // Placeholder behavior in scaffolding:
    // - forward: copy lat/lon/h; retag CRS to destination
    // - inverse: copy lat/lon/h; retag CRS to source
    // These will be replaced by calls into the extracted/verified kernel.
    fn forward(&self, p: &Geodetic) -> Geodetic;
    fn inverse(&self, p: &Geodetic) -> Geodetic;

    // Coq-certified round-trip bound to be exposed after integration
    fn max_error(&self) -> Meters;
}

// Minimal handle used by the registry until verified FFI is integrated.
// Provides identity-like mapping to enable end-to-end plumbing, loaders, and tests.
#[derive(Clone, Debug)]
pub struct TransformHandle {
    from: Crs,
    to: Crs,
    // Placeholder error bound; replaced with certificate-backed value later
    max_err: Meters,
    #[cfg(feature = "unverified")]
    algo: Option<AlgoData>,
}

impl TransformHandle {
    pub fn new(from: Crs, to: Crs, max_err: Meters) -> Self {
        Self {
            from,
            to,
            max_err,
            #[cfg(feature = "unverified")]
            algo: None,
        }
    }

    #[cfg(feature = "unverified")]
    pub fn with_algo(from: Crs, to: Crs, max_err: Meters, algo: AlgoData) -> Self {
        Self { from, to, max_err, algo: Some(algo) }
    }
}

impl Transform for TransformHandle {
    fn from_crs(&self) -> &Crs {
        &self.from
    }

    fn to_crs(&self) -> &Crs {
        &self.to
    }

    fn forward(&self, p: &Geodetic) -> Geodetic {
        // Prefer verified kernel if available
        if let Some((lat, lon, h)) = crate::ffi::verified_forward(
            &self.from.0,
            &self.to.0,
            p.lat.0,
            p.lon.0,
            p.h.0,
        ) {
            return Geodetic {
                lat: Degrees(lat),
                lon: Degrees(lon),
                h: Meters(h),
                crs: self.to.clone(),
            };
        }

        // Optional unverified path behind feature flag
        #[cfg(feature = "unverified")]
        if let Some(ad) = &self.algo {
            // If Helmert parameters are (near) zero, treat as identity retag to keep
            // placeholder profiles stable until calibration lands.
            let small = |x: f64| x.abs() <= 1e-12;
            if small(ad.helmert.dx_m)
                && small(ad.helmert.dy_m)
                && small(ad.helmert.dz_m)
                && small(ad.helmert.rx_arcsec)
                && small(ad.helmert.ry_arcsec)
                && small(ad.helmert.rz_arcsec)
                && small(ad.helmert.scale_ppm)
            {
                return Geodetic {
                    lat: p.lat,
                    lon: p.lon,
                    h: p.h,
                    crs: self.to.clone(),
                };
            }

            let src_e = algo::ellipsoid_from(ad.src_a, ad.src_f);
            let dst_e = algo::ellipsoid_from(ad.dst_a, ad.dst_f);

            if ad.datum_to_frame {
                let (lat, lon, h) = algo::geodetic_helmert_promote_demote(
                    p.lat.0,
                    p.lon.0,
                    p.h.0,
                    &src_e,
                    &dst_e,
                    ad.helmert.dx_m,
                    ad.helmert.dy_m,
                    ad.helmert.dz_m,
                    ad.helmert.rx_arcsec,
                    ad.helmert.ry_arcsec,
                    ad.helmert.rz_arcsec,
                    ad.helmert.scale_ppm,
                );
                return Geodetic {
                    lat: Degrees(lat),
                    lon: Degrees(lon),
                    h: Meters(h),
                    crs: self.to.clone(),
                };
            } else {
                // frame -> datum for forward path: apply inverse Helmert
                let (x, y, z) = algo::geodetic_to_ecef(p.lat.0, p.lon.0, p.h.0, &src_e);
                let (xp, yp, zp) = algo::helmert_inverse_ecef(
                    x,
                    y,
                    z,
                    ad.helmert.dx_m,
                    ad.helmert.dy_m,
                    ad.helmert.dz_m,
                    ad.helmert.rx_arcsec,
                    ad.helmert.ry_arcsec,
                    ad.helmert.rz_arcsec,
                    ad.helmert.scale_ppm,
                );
                let (lat, lon, h) = algo::ecef_to_geodetic(xp, yp, zp, &dst_e);
                return Geodetic {
                    lat: Degrees(lat),
                    lon: Degrees(lon),
                    h: Meters(h),
                    crs: self.to.clone(),
                };
            }
        }

        // Fallback: identity-like retag
        Geodetic {
            lat: p.lat,
            lon: p.lon,
            h: p.h,
            crs: self.to.clone(),
        }
    }

    fn inverse(&self, p: &Geodetic) -> Geodetic {
        // Prefer verified kernel if available
        if let Some((lat, lon, h)) = crate::ffi::verified_inverse(
            &self.from.0,
            &self.to.0,
            p.lat.0,
            p.lon.0,
            p.h.0,
        ) {
            return Geodetic {
                lat: Degrees(lat),
                lon: Degrees(lon),
                h: Meters(h),
                crs: self.from.clone(),
            };
        }

        // Optional unverified path behind feature flag
        #[cfg(feature = "unverified")]
        if let Some(ad) = &self.algo {
            // If Helmert parameters are (near) zero, treat as identity retag.
            let small = |x: f64| x.abs() <= 1e-12;
            if small(ad.helmert.dx_m)
                && small(ad.helmert.dy_m)
                && small(ad.helmert.dz_m)
                && small(ad.helmert.rx_arcsec)
                && small(ad.helmert.ry_arcsec)
                && small(ad.helmert.rz_arcsec)
                && small(ad.helmert.scale_ppm)
            {
                return Geodetic {
                    lat: p.lat,
                    lon: p.lon,
                    h: p.h,
                    crs: self.from.clone(),
                };
            }

            let src_e = algo::ellipsoid_from(ad.src_a, ad.src_f);
            let dst_e = algo::ellipsoid_from(ad.dst_a, ad.dst_f);

            if ad.datum_to_frame {
                // inverse of datum->frame: apply inverse Helmert (frame->datum)
                let (x, y, z) = algo::geodetic_to_ecef(p.lat.0, p.lon.0, p.h.0, &dst_e);
                let (xp, yp, zp) = algo::helmert_inverse_ecef(
                    x,
                    y,
                    z,
                    ad.helmert.dx_m,
                    ad.helmert.dy_m,
                    ad.helmert.dz_m,
                    ad.helmert.rx_arcsec,
                    ad.helmert.ry_arcsec,
                    ad.helmert.rz_arcsec,
                    ad.helmert.scale_ppm,
                );
                let (lat, lon, h) = algo::ecef_to_geodetic(xp, yp, zp, &src_e);
                return Geodetic {
                    lat: Degrees(lat),
                    lon: Degrees(lon),
                    h: Meters(h),
                    crs: self.from.clone(),
                };
            } else {
                // inverse of frame->datum: apply forward Helmert (datum<-frame)
                let (lat, lon, h) = algo::geodetic_helmert_promote_demote(
                    p.lat.0,
                    p.lon.0,
                    p.h.0,
                    &dst_e,
                    &src_e,
                    ad.helmert.dx_m,
                    ad.helmert.dy_m,
                    ad.helmert.dz_m,
                    ad.helmert.rx_arcsec,
                    ad.helmert.ry_arcsec,
                    ad.helmert.rz_arcsec,
                    ad.helmert.scale_ppm,
                );
                return Geodetic {
                    lat: Degrees(lat),
                    lon: Degrees(lon),
                    h: Meters(h),
                    crs: self.from.clone(),
                };
            }
        }

        // Fallback: identity-like retag
        Geodetic {
            lat: p.lat,
            lon: p.lon,
            h: p.h,
            crs: self.from.clone(),
        }
    }

    fn max_error(&self) -> Meters {
        self.max_err
    }
}