(*
  Universal Geodetic Kernel v0.1 — OCaml facade (scaffolding)
  This module will be replaced by extracted, verified implementations (P1.x).
*)

type geodetic = { lat_deg: float; lon_deg: float; h_m: float }
type ecef     = { x_m: float; y_m: float; z_m: float }

let init_verified_kernel () : int = 0

let geodetic_to_ecef (_:geodetic) : ecef =
  failwith "geodetic_to_ecef: unimplemented (scaffolding)"

let ecef_to_geodetic (_:ecef) : geodetic =
  failwith "ecef_to_geodetic: unimplemented (scaffolding)"

let helmert_forward ~from_crs:_ ~to_crs:_ (g:geodetic) : geodetic =
  let _ = g in
  failwith "helmert_forward: unimplemented (scaffolding)"

let helmert_inverse ~from_crs:_ ~to_crs:_ (g:geodetic) : geodetic =
  let _ = g in
  failwith "helmert_inverse: unimplemented (scaffolding)"

let max_error_m () : float = 0.25