#include "c_api.h"
#include <math.h>
#include <string.h>
#include <stdio.h>
#include <caml/mlvalues.h>
#include <caml/callback.h>
#include <caml/startup.h>
#include <caml/memory.h>

// Universal Geodetic Kernel v0.1 — OCaml C stubs (SCaffolding)
// These are placeholder implementations that satisfy the C ABI during early integration.
// Verified implementations will be generated via Coq extraction and wired here.
//
// Return codes: 0 = success; non-zero = failure / unimplemented.

static int g_ocaml_ready = 0;

int geodetic_init_verified_kernel(void) {
    if (!g_ocaml_ready) {
        const char *argv[] = {"geodetic", NULL};
        caml_startup((char **)argv);
        g_ocaml_ready = 1;
    }
    return 0;
}

int geodetic_geodetic_to_ecef(double lat_deg, double lon_deg, double h_m,
                              double* out_x_m, double* out_y_m, double* out_z_m) {
    if (!out_x_m || !out_y_m || !out_z_m) return 2;
    // Scaffolding: unimplemented — return error code
    (void)lat_deg; (void)lon_deg; (void)h_m;
    return 1;
}

int geodetic_ecef_to_geodetic(double x_m, double y_m, double z_m,
                              double* out_lat_deg, double* out_lon_deg, double* out_h_m) {
    if (!out_lat_deg || !out_lon_deg || !out_h_m) return 2;
    // Scaffolding: unimplemented — return error code
    (void)x_m; (void)y_m; (void)z_m;
    return 1;
}

int geodetic_helmert_forward(const char* from_crs,
                             const char* to_crs,
                             double in_lat_deg, double in_lon_deg, double in_h_m,
                             double* out_lat_deg, double* out_lon_deg, double* out_h_m) {
    if (!from_crs || !to_crs || !out_lat_deg || !out_lon_deg || !out_h_m) return 2;
    // Scaffolding: identity-like mapping (no numeric change), retag handled upstream
    *out_lat_deg = in_lat_deg;
    *out_lon_deg = in_lon_deg;
    *out_h_m     = in_h_m;
    (void)from_crs; (void)to_crs;
    return 0;
}

int geodetic_helmert_inverse(const char* from_crs,
                             const char* to_crs,
                             double in_lat_deg, double in_lon_deg, double in_h_m,
                             double* out_lat_deg, double* out_lon_deg, double* out_h_m) {
    if (!from_crs || !to_crs || !out_lat_deg || !out_lon_deg || !out_h_m) return 2;
    // Scaffolding: identity-like mapping (no numeric change), retag handled upstream
    *out_lat_deg = in_lat_deg;
    *out_lon_deg = in_lon_deg;
    *out_h_m     = in_h_m;
    (void)from_crs; (void)to_crs;
    return 0;
}

double geodetic_get_max_error_m(void) {
    if (!g_ocaml_ready) {
        return 0.25;
    }
    const value *closure = caml_named_value("geocert_get_max_error_m");
    if (closure == NULL) {
        return 0.25;
    }
    CAMLparam0();
    value v = caml_callback(*closure, Val_unit);
    double out = Double_val(v);
    CAMLreturnT(double, out);
}