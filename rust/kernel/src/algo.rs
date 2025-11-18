// Core unverified math primitives (v0.1 scaffolding)
// - Bowring-style geodetic↔ECEF on a biaxial ellipsoid
// - 7-parameter Helmert transform in ECEF
// All angles are in degrees for geodetic inputs/outputs and radians internally.
// This module is not used by default; it will be wired behind the "unverified" feature
// in a later step to keep the formal_only path clean.

use std::f64::consts::PI;

const ARCSEC_TO_RAD: f64 = PI / (180.0 * 3600.0);

#[derive(Clone, Copy, Debug)]
pub struct Ellipsoid {
    pub a: f64,   // semi-major axis (meters)
    pub f: f64,   // flattening (unitless)
    pub b: f64,   // semi-minor axis (meters)
    pub e2: f64,  // first eccentricity squared
    pub ep2: f64, // second eccentricity squared
}

pub fn ellipsoid_from(a: f64, f: f64) -> Ellipsoid {
    let b = a * (1.0 - f);
    let e2 = 2.0 * f - f * f;
    let ep2 = (a * a - b * b) / (b * b);
    Ellipsoid { a, f, b, e2, ep2 }
}

#[inline]
fn d2r(deg: f64) -> f64 {
    deg.to_radians()
}
#[inline]
fn r2d(rad: f64) -> f64 {
    rad.to_degrees()
}

// Geodetic (lat, lon in degrees; h in meters) -> ECEF (meters)
pub fn geodetic_to_ecef(lat_deg: f64, lon_deg: f64, h_m: f64, e: &Ellipsoid) -> (f64, f64, f64) {
    let lat = d2r(lat_deg);
    let lon = d2r(lon_deg);
    let sin_lat = lat.sin();
    let cos_lat = lat.cos();
    let sin_lon = lon.sin();
    let cos_lon = lon.cos();

    let n = e.a / (1.0 - e.e2 * sin_lat * sin_lat).sqrt();
    let x = (n + h_m) * cos_lat * cos_lon;
    let y = (n + h_m) * cos_lat * sin_lon;
    let z = (n * (1.0 - e.e2) + h_m) * sin_lat;
    (x, y, z)
}

// ECEF (meters) -> Geodetic (lat, lon in degrees; h in meters), Bowring closed-form
pub fn ecef_to_geodetic(x: f64, y: f64, z: f64, e: &Ellipsoid) -> (f64, f64, f64) {
    // Longitude
    let lon = y.atan2(x);

    // Bowring approach
    let p = (x * x + y * y).sqrt();
    let theta = (z * e.a).atan2(p * e.b);

    let sin_theta = theta.sin();
    let cos_theta = theta.cos();

    let sin_theta3 = sin_theta * sin_theta * sin_theta;
    let cos_theta3 = cos_theta * cos_theta * cos_theta;

    let lat = (z + e.ep2 * e.b * sin_theta3).atan2(p - e.e2 * e.a * cos_theta3);

    let sin_lat = lat.sin();
    let n = e.a / (1.0 - e.e2 * sin_lat * sin_lat).sqrt();
    let h = p / lat.cos() - n;

    (r2d(lat), r2d(lon), h)
}

// 7-parameter Helmert forward (ECEF meters) using Bursa-Wolf small-angle approximation
// dx,dy,dz: meters; rx,ry,rz: arc-seconds; scale_ppm: parts-per-million
pub fn helmert_forward_ecef(
    x: f64,
    y: f64,
    z: f64,
    dx_m: f64,
    dy_m: f64,
    dz_m: f64,
    rx_arcsec: f64,
    ry_arcsec: f64,
    rz_arcsec: f64,
    scale_ppm: f64,
) -> (f64, f64, f64) {
    let rx = rx_arcsec * ARCSEC_TO_RAD;
    let ry = ry_arcsec * ARCSEC_TO_RAD;
    let rz = rz_arcsec * ARCSEC_TO_RAD;
    let s = scale_ppm * 1.0e-6;

    // X' = (1+s) * (X - rz*Y + ry*Z) + dx
    // Y' = (1+s) * (rz*X + Y - rx*Z) + dy
    // Z' = (1+s) * (-ry*X + rx*Y + Z) + dz
    let xp = (1.0 + s) * (x - rz * y + ry * z) + dx_m;
    let yp = (1.0 + s) * (rz * x + y - rx * z) + dy_m;
    let zp = (1.0 + s) * (-ry * x + rx * y + z) + dz_m;
    (xp, yp, zp)
}

// 7-parameter Helmert inverse (ECEF meters)
// Inverse parameters are approximately: -dx,-dy,-dz,-rx,-ry,-rz,-scale
pub fn helmert_inverse_ecef(
    x: f64,
    y: f64,
    z: f64,
    dx_m: f64,
    dy_m: f64,
    dz_m: f64,
    rx_arcsec: f64,
    ry_arcsec: f64,
    rz_arcsec: f64,
    scale_ppm: f64,
) -> (f64, f64, f64) {
    helmert_forward_ecef(
        x,
        y,
        z,
        -dx_m,
        -dy_m,
        -dz_m,
        -rx_arcsec,
        -ry_arcsec,
        -rz_arcsec,
        -scale_ppm,
    )
}

// Convenience: apply datum->frame Helmert on geodetic by promote to ECEF and demote back.
// - src_e: source ellipsoid (datum)
// - dst_e: destination ellipsoid (frame)
// Returns (lat_deg, lon_deg, h_m) in destination frame ellipsoid model.
// This function is unverified and provided for early empirical checks only.
pub fn geodetic_helmert_promote_demote(
    lat_deg: f64,
    lon_deg: f64,
    h_m: f64,
    src_e: &Ellipsoid,
    dst_e: &Ellipsoid,
    dx_m: f64,
    dy_m: f64,
    dz_m: f64,
    rx_arcsec: f64,
    ry_arcsec: f64,
    rz_arcsec: f64,
    scale_ppm: f64,
) -> (f64, f64, f64) {
    let (x, y, z) = geodetic_to_ecef(lat_deg, lon_deg, h_m, src_e);
    let (xp, yp, zp) = helmert_forward_ecef(x, y, z, dx_m, dy_m, dz_m, rx_arcsec, ry_arcsec, rz_arcsec, scale_ppm);
    ecef_to_geodetic(xp, yp, zp, dst_e)
}