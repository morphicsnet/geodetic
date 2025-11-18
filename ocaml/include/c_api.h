#ifndef GEODETIC_C_API_H
#define GEODETIC_C_API_H

#ifdef __cplusplus
extern "C" {
#endif

// Universal Geodetic Kernel v0.1 — C ABI (SCHEMA ONLY, scaffolding)
//
// This header defines the stable C entry points that the Rust kernel will link
// against once Coq extraction to OCaml and C stubs are in place.
// Implementations are provided in ocaml/src/ffi_stubs.c (scaffolding) and will
// later be replaced by Coq-extracted, verified logic.
//
// Conventions:
// - All functions return 0 on success, non-zero on failure.
// - Angles are in degrees. Heights in meters. ECEF in meters.
// - out* pointers must be non-null on success paths.
// - Strings are UTF-8, zero-terminated.
// - The "from_crs" and "to_crs" ids are logical identifiers (e.g., "NAD27_UCSC", "WGS84_G2139").
//
// Formal certificate exposure (epsilon) is provided via geodetic_get_max_error_m.

// Initialize the verified kernel runtime (no-op in scaffolding).
// Returns 0 on success, non-zero on error.
int geodetic_init_verified_kernel(void);

// Geodetic (lat_deg, lon_deg, h_m) -> ECEF (x, y, z) using the verified algorithm.
// Returns 0 on success.
int geodetic_geodetic_to_ecef(double lat_deg, double lon_deg, double h_m,
                              double* out_x_m, double* out_y_m, double* out_z_m);

// ECEF (x, y, z) -> Geodetic (lat_deg, lon_deg, h_m) using the verified algorithm.
// Returns 0 on success.
int geodetic_ecef_to_geodetic(double x_m, double y_m, double z_m,
                              double* out_lat_deg, double* out_lon_deg, double* out_h_m);

// 7-parameter Helmert forward transformation between logical CRSs.
// The implementation will resolve parameters from the loaded profile in OCaml.
// Returns 0 on success.
int geodetic_helmert_forward(const char* from_crs,
                             const char* to_crs,
                             double in_lat_deg, double in_lon_deg, double in_h_m,
                             double* out_lat_deg, double* out_lon_deg, double* out_h_m);

// 7-parameter Helmert inverse transformation.
// Returns 0 on success.
int geodetic_helmert_inverse(const char* from_crs,
                             const char* to_crs,
                             double in_lat_deg, double in_lon_deg, double in_h_m,
                             double* out_lat_deg, double* out_lon_deg, double* out_h_m);

// Return the formally certified round-trip error bound (meters) from the proof certificate.
// Scaffolding returns a placeholder (e.g., 0.25 m).
double geodetic_get_max_error_m(void);

#ifdef __cplusplus
} // extern "C"
#endif

#endif // GEODETIC_C_API_H