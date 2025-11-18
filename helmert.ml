open BinNums
open Datatypes
open Rdefinitions
open Rtrigo1

module Helmert =
 struct
  type coq_Params = { dx_m : RbaseSymbolsImpl.coq_R;
                      dy_m : RbaseSymbolsImpl.coq_R;
                      dz_m : RbaseSymbolsImpl.coq_R;
                      rx_as : RbaseSymbolsImpl.coq_R;
                      ry_as : RbaseSymbolsImpl.coq_R;
                      rz_as : RbaseSymbolsImpl.coq_R;
                      s_ppm : RbaseSymbolsImpl.coq_R }

  (** val dx_m : coq_Params -> RbaseSymbolsImpl.coq_R **)

  let dx_m p =
    p.dx_m

  (** val dy_m : coq_Params -> RbaseSymbolsImpl.coq_R **)

  let dy_m p =
    p.dy_m

  (** val dz_m : coq_Params -> RbaseSymbolsImpl.coq_R **)

  let dz_m p =
    p.dz_m

  (** val rx_as : coq_Params -> RbaseSymbolsImpl.coq_R **)

  let rx_as p =
    p.rx_as

  (** val ry_as : coq_Params -> RbaseSymbolsImpl.coq_R **)

  let ry_as p =
    p.ry_as

  (** val rz_as : coq_Params -> RbaseSymbolsImpl.coq_R **)

  let rz_as p =
    p.rz_as

  (** val s_ppm : coq_Params -> RbaseSymbolsImpl.coq_R **)

  let s_ppm p =
    p.s_ppm

  (** val pi : RbaseSymbolsImpl.coq_R **)

  let pi =
    coq_PI

  (** val arcsec_to_rad : RbaseSymbolsImpl.coq_R **)

  let arcsec_to_rad =
    coq_Rdiv pi
      (RbaseSymbolsImpl.coq_Rmult
        (coq_IZR (Zpos (Coq_xO (Coq_xO (Coq_xI (Coq_xO (Coq_xI (Coq_xI
          (Coq_xO Coq_xH)))))))))
        (coq_IZR (Zpos (Coq_xO (Coq_xO (Coq_xO (Coq_xO (Coq_xI (Coq_xO
          (Coq_xO (Coq_xO (Coq_xO (Coq_xI (Coq_xI Coq_xH))))))))))))))

  (** val forward_ecef :
      coq_Params -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
      RbaseSymbolsImpl.coq_R -> ((RbaseSymbolsImpl.coq_R,
      RbaseSymbolsImpl.coq_R) prod, RbaseSymbolsImpl.coq_R) prod **)

  let forward_ecef p x y z =
    let rx = RbaseSymbolsImpl.coq_Rmult p.rx_as arcsec_to_rad in
    let ry = RbaseSymbolsImpl.coq_Rmult p.ry_as arcsec_to_rad in
    let rz = RbaseSymbolsImpl.coq_Rmult p.rz_as arcsec_to_rad in
    let s =
      RbaseSymbolsImpl.coq_Rmult p.s_ppm
        (RinvImpl.coq_Rinv
          (coq_IZR (Zpos (Coq_xO (Coq_xO (Coq_xO (Coq_xO (Coq_xO (Coq_xO
            (Coq_xI (Coq_xO (Coq_xO (Coq_xI (Coq_xO (Coq_xO (Coq_xO (Coq_xO
            (Coq_xI (Coq_xO (Coq_xI (Coq_xI (Coq_xI
            Coq_xH))))))))))))))))))))))
    in
    let xp =
      RbaseSymbolsImpl.coq_Rplus
        (RbaseSymbolsImpl.coq_Rmult
          (RbaseSymbolsImpl.coq_Rplus (coq_IZR (Zpos Coq_xH)) s)
          (RbaseSymbolsImpl.coq_Rplus
            (coq_Rminus x (RbaseSymbolsImpl.coq_Rmult rz y))
            (RbaseSymbolsImpl.coq_Rmult ry z))) p.dx_m
    in
    let yp =
      RbaseSymbolsImpl.coq_Rplus
        (RbaseSymbolsImpl.coq_Rmult
          (RbaseSymbolsImpl.coq_Rplus (coq_IZR (Zpos Coq_xH)) s)
          (coq_Rminus
            (RbaseSymbolsImpl.coq_Rplus (RbaseSymbolsImpl.coq_Rmult rz x) y)
            (RbaseSymbolsImpl.coq_Rmult rx z))) p.dy_m
    in
    let zp =
      RbaseSymbolsImpl.coq_Rplus
        (RbaseSymbolsImpl.coq_Rmult
          (RbaseSymbolsImpl.coq_Rplus (coq_IZR (Zpos Coq_xH)) s)
          (RbaseSymbolsImpl.coq_Rplus
            (RbaseSymbolsImpl.coq_Rplus
              (RbaseSymbolsImpl.coq_Rmult (RbaseSymbolsImpl.coq_Ropp ry) x)
              (RbaseSymbolsImpl.coq_Rmult rx y)) z)) p.dz_m
    in
    Coq_pair ((Coq_pair (xp, yp)), zp)

  (** val linearized_forward :
      coq_Params -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
      RbaseSymbolsImpl.coq_R -> ((RbaseSymbolsImpl.coq_R,
      RbaseSymbolsImpl.coq_R) prod, RbaseSymbolsImpl.coq_R) prod **)

  let linearized_forward =
    forward_ecef

  (** val inverse_params : coq_Params -> coq_Params **)

  let inverse_params p =
    { dx_m = (RbaseSymbolsImpl.coq_Ropp p.dx_m); dy_m =
      (RbaseSymbolsImpl.coq_Ropp p.dy_m); dz_m =
      (RbaseSymbolsImpl.coq_Ropp p.dz_m); rx_as =
      (RbaseSymbolsImpl.coq_Ropp p.rx_as); ry_as =
      (RbaseSymbolsImpl.coq_Ropp p.ry_as); rz_as =
      (RbaseSymbolsImpl.coq_Ropp p.rz_as); s_ppm =
      (RbaseSymbolsImpl.coq_Ropp p.s_ppm) }

  (** val inverse_ecef :
      coq_Params -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
      RbaseSymbolsImpl.coq_R -> ((RbaseSymbolsImpl.coq_R,
      RbaseSymbolsImpl.coq_R) prod, RbaseSymbolsImpl.coq_R) prod **)

  let inverse_ecef p x y z =
    let rx = RbaseSymbolsImpl.coq_Rmult p.rx_as arcsec_to_rad in
    let ry = RbaseSymbolsImpl.coq_Rmult p.ry_as arcsec_to_rad in
    let rz = RbaseSymbolsImpl.coq_Rmult p.rz_as arcsec_to_rad in
    let s =
      RbaseSymbolsImpl.coq_Rmult p.s_ppm
        (RinvImpl.coq_Rinv
          (coq_IZR (Zpos (Coq_xO (Coq_xO (Coq_xO (Coq_xO (Coq_xO (Coq_xO
            (Coq_xI (Coq_xO (Coq_xO (Coq_xI (Coq_xO (Coq_xO (Coq_xO (Coq_xO
            (Coq_xI (Coq_xO (Coq_xI (Coq_xI (Coq_xI
            Coq_xH))))))))))))))))))))))
    in
    let x' = coq_Rminus x p.dx_m in
    let y' = coq_Rminus y p.dy_m in
    let z' = coq_Rminus z p.dz_m in
    let xr =
      coq_Rminus
        (RbaseSymbolsImpl.coq_Rplus x' (RbaseSymbolsImpl.coq_Rmult rz y'))
        (RbaseSymbolsImpl.coq_Rmult ry z')
    in
    let yr =
      RbaseSymbolsImpl.coq_Rplus
        (RbaseSymbolsImpl.coq_Rplus
          (RbaseSymbolsImpl.coq_Rmult (RbaseSymbolsImpl.coq_Ropp rz) x') y')
        (RbaseSymbolsImpl.coq_Rmult rx z')
    in
    let zr =
      RbaseSymbolsImpl.coq_Rplus
        (coq_Rminus (RbaseSymbolsImpl.coq_Rmult ry x')
          (RbaseSymbolsImpl.coq_Rmult rx y')) z'
    in
    let scale = coq_Rminus (coq_IZR (Zpos Coq_xH)) s in
    Coq_pair ((Coq_pair ((RbaseSymbolsImpl.coq_Rmult scale xr),
    (RbaseSymbolsImpl.coq_Rmult scale yr))),
    (RbaseSymbolsImpl.coq_Rmult scale zr))
 end
