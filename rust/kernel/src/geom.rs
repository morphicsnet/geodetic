// Geodetic geometry helpers (v0.1 scaffolding)
// - Provides WGS84 geodesic distance via Vincenty inverse with Haversine fallback.
// - Adds an inherent convenience method on Geodetic for distance computation.
//
// NOTE: This is a utility for validation harnesses. Core transformation logic is elsewhere.

use crate::{Degrees, Geodetic, Meters};

const WGS84_A: f64 = 6378137.0; // semi-major axis (meters)
const WGS84_F: f64 = 1.0 / 298.257223563; // flattening
const WGS84_B: f64 = WGS84_A * (1.0 - WGS84_F); // semi-minor axis

#[inline]
fn to_rad(d: Degrees) -> f64 {
    d.0.to_radians()
}

#[inline]
fn haversine_distance_rad(lat1: f64, lon1: f64, lat2: f64, lon2: f64) -> f64 {
    // Spherical approximation as a fallback only
    const R: f64 = 6371008.8; // mean Earth radius (meters)
    let dlat = lat2 - lat1;
    let dlon = lon2 - lon1;
    let sin_dlat = (dlat * 0.5).sin();
    let sin_dlon = (dlon * 0.5).sin();
    let a = sin_dlat * sin_dlat + lat1.cos() * lat2.cos() * sin_dlon * sin_dlon;
    let c = 2.0 * a.sqrt().atan2((1.0 - a).sqrt());
    R * c
}

fn vincenty_inverse_rad(lat1: f64, lon1: f64, lat2: f64, lon2: f64) -> Option<f64> {
    // Vincenty inverse on WGS84 ellipsoid
    // Returns Some(distance_m) on convergence, else None
    // Reference: https://en.wikipedia.org/wiki/Vincenty%27s_formulae

    if (lat1 - lat2).abs() < f64::EPSILON && (lon1 - lon2).abs() < f64::EPSILON {
        return Some(0.0);
    }

    let u1 = ((1.0 - WGS84_F) * lat1.tan()).atan();
    let u2 = ((1.0 - WGS84_F) * lat2.tan()).atan();

    let sin_u1 = u1.sin();
    let cos_u1 = u1.cos();
    let sin_u2 = u2.sin();
    let cos_u2 = u2.cos();

    let l = lon2 - lon1;
    let mut lambda = l;
    let mut lambda_prev;
    let mut iter = 0usize;

    let mut sin_sigma;
    let mut cos_sigma;
    let mut sigma;
    let mut sin_alpha;
    let mut cos2_alpha;
    // cos2_sigma_m is computed per-iteration

    // Iteration
    loop {
        let sin_lambda = lambda.sin();
        let cos_lambda = lambda.cos();

        let t1 = cos_u2 * sin_lambda;
        let t2 = cos_u1 * sin_u2 - sin_u1 * cos_u2 * cos_lambda;
        sin_sigma = (t1 * t1 + t2 * t2).sqrt();

        if sin_sigma == 0.0 {
            // coincident points
            return Some(0.0);
        }

        cos_sigma = sin_u1 * sin_u2 + cos_u1 * cos_u2 * cos_lambda;
        sigma = sin_sigma.atan2(cos_sigma);

        sin_alpha = (cos_u1 * cos_u2 * sin_lambda) / sin_sigma;
        cos2_alpha = 1.0 - sin_alpha * sin_alpha;

        let cos2_sigma_m = if cos2_alpha != 0.0 {
            cos_sigma - (2.0 * sin_u1 * sin_u2) / cos2_alpha
        } else {
            0.0
        };

        let u_sq = cos2_alpha * (WGS84_A * WGS84_A - WGS84_B * WGS84_B) / (WGS84_B * WGS84_B);
        let a = 1.0
            + u_sq / 16384.0
                * (4096.0 + u_sq * (-768.0 + u_sq * (320.0 - 175.0 * u_sq)));
        let b = u_sq / 1024.0 * (256.0 + u_sq * (-128.0 + u_sq * (74.0 - 47.0 * u_sq)));
        let delta_sigma = b
            * sin_sigma
            * (cos2_sigma_m
                + b / 4.0
                    * (cos_sigma * (-1.0 + 2.0 * cos2_sigma_m * cos2_sigma_m)
                        - b / 6.0
                            * cos2_sigma_m
                            * (-3.0 + 4.0 * sin_sigma * sin_sigma)
                            * (-3.0 + 4.0 * cos2_sigma_m * cos2_sigma_m)));

        let c = WGS84_F / 16.0 * cos2_alpha * (4.0 + WGS84_F * (4.0 - 3.0 * cos2_alpha));

        lambda_prev = lambda;
        lambda = l
            + (1.0 - c)
                * WGS84_F
                * sin_alpha
                * (sigma
                    + c * sin_sigma
                        * (cos2_sigma_m
                            + c * cos_sigma * (-1.0 + 2.0 * cos2_sigma_m * cos2_sigma_m)));

        if (lambda - lambda_prev).abs() < 1e-12 {
            // Converged
            let s = WGS84_B * a * (sigma - delta_sigma);
            return Some(s);
        }

        iter += 1;
        if iter > 200 {
            // Non-convergence
            return None;
        }
    }
}

pub fn distance_wgs84(p1: &Geodetic, p2: &Geodetic) -> Meters {
    let lat1 = to_rad(p1.lat);
    let lon1 = to_rad(p1.lon);
    let lat2 = to_rad(p2.lat);
    let lon2 = to_rad(p2.lon);

    match vincenty_inverse_rad(lat1, lon1, lat2, lon2) {
        Some(m) => Meters(m),
        None => Meters(haversine_distance_rad(lat1, lon1, lat2, lon2)),
    }
}

impl Geodetic {
    pub fn distance_wgs84(&self, other: &Geodetic) -> Meters {
        distance_wgs84(self, other)
    }
}