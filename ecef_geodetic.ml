open BinNums
open Datatypes
open RIneq
open R_sqrt
open Ratan
open Rdefinitions
open Rtrigo1
open Rtrigo_def
open Specif

module ECEF =
 struct
  type coq_Cartesian = { x : RbaseSymbolsImpl.coq_R;
                         y : RbaseSymbolsImpl.coq_R;
                         z : RbaseSymbolsImpl.coq_R }

  (** val x : coq_Cartesian -> RbaseSymbolsImpl.coq_R **)

  let x c =
    c.x

  (** val y : coq_Cartesian -> RbaseSymbolsImpl.coq_R **)

  let y c =
    c.y

  (** val z : coq_Cartesian -> RbaseSymbolsImpl.coq_R **)

  let z c =
    c.z

  type coq_Geodetic = { lat : Ellipsoid.Units.coq_Radians;
                        lon : Ellipsoid.Units.coq_Radians;
                        h : Ellipsoid.Units.coq_Meters }

  (** val lat : coq_Geodetic -> Ellipsoid.Units.coq_Radians **)

  let lat g =
    g.lat

  (** val lon : coq_Geodetic -> Ellipsoid.Units.coq_Radians **)

  let lon g =
    g.lon

  (** val h : coq_Geodetic -> Ellipsoid.Units.coq_Meters **)

  let h g =
    g.h

  (** val sq : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

  let sq t =
    RbaseSymbolsImpl.coq_Rmult t t

  (** val norm : coq_Cartesian -> RbaseSymbolsImpl.coq_R **)

  let norm c =
    sqrt
      (RbaseSymbolsImpl.coq_Rplus
        (RbaseSymbolsImpl.coq_Rplus (sq c.x) (sq c.y)) (sq c.z))

  (** val sub : coq_Cartesian -> coq_Cartesian -> coq_Cartesian **)

  let sub a0 b0 =
    { x = (coq_Rminus a0.x b0.x); y = (coq_Rminus a0.y b0.y); z =
      (coq_Rminus a0.z b0.z) }

  (** val geodetic_to_ecef :
      Ellipsoid.Ellipsoid.coq_Ellipsoid -> coq_Geodetic -> coq_Cartesian **)

  let geodetic_to_ecef e g =
    let phi = Ellipsoid.Units.radians_of g.lat in
    let lam = Ellipsoid.Units.radians_of g.lon in
    let h_m = Ellipsoid.Units.meters_of g.h in
    let n = Ellipsoid.Ellipsoid.prime_vertical e g.lat in
    let cosphi = cos phi in
    let sinphi = sin phi in
    let coslam = cos lam in
    let sinlam = sin lam in
    let x0 =
      RbaseSymbolsImpl.coq_Rmult
        (RbaseSymbolsImpl.coq_Rmult (RbaseSymbolsImpl.coq_Rplus n h_m) cosphi)
        coslam
    in
    let y0 =
      RbaseSymbolsImpl.coq_Rmult
        (RbaseSymbolsImpl.coq_Rmult (RbaseSymbolsImpl.coq_Rplus n h_m) cosphi)
        sinlam
    in
    let z0 =
      RbaseSymbolsImpl.coq_Rmult
        (RbaseSymbolsImpl.coq_Rplus
          (RbaseSymbolsImpl.coq_Rmult n
            (coq_Rminus (coq_IZR (Zpos Coq_xH)) (Ellipsoid.Ellipsoid.e2 e)))
          h_m) sinphi
    in
    { x = x0; y = y0; z = z0 }

  (** val cube : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

  let cube t =
    RbaseSymbolsImpl.coq_Rmult (RbaseSymbolsImpl.coq_Rmult t t) t

  (** val safe_div :
      RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
      RbaseSymbolsImpl.coq_R **)

  let safe_div num den =
    match coq_Req_EM_T den (coq_IZR Z0) with
    | Coq_left -> coq_IZR Z0
    | Coq_right -> coq_Rdiv num den

  (** val atan2_sur :
      RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
      RbaseSymbolsImpl.coq_R **)

  let atan2_sur y0 x0 =
    match coq_Rlt_dec x0 (coq_IZR Z0) with
    | Coq_left ->
      (match coq_Rlt_dec y0 (coq_IZR Z0) with
       | Coq_left -> coq_Rminus (atan (safe_div y0 x0)) coq_PI
       | Coq_right ->
         RbaseSymbolsImpl.coq_Rplus (atan (safe_div y0 x0)) coq_PI)
    | Coq_right ->
      (match coq_Req_EM_T x0 (coq_IZR Z0) with
       | Coq_left ->
         (match coq_Rlt_dec y0 (coq_IZR Z0) with
          | Coq_left ->
            RbaseSymbolsImpl.coq_Ropp
              (coq_Rdiv coq_PI (coq_IZR (Zpos (Coq_xO Coq_xH))))
          | Coq_right -> coq_Rdiv coq_PI (coq_IZR (Zpos (Coq_xO Coq_xH))))
       | Coq_right -> atan (safe_div y0 x0))

  (** val iterate_phi :
      nat -> Ellipsoid.Ellipsoid.coq_Ellipsoid -> RbaseSymbolsImpl.coq_R ->
      RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
      RbaseSymbolsImpl.coq_R **)

  let rec iterate_phi n e pxy z0 phi =
    match n with
    | O -> phi
    | S k ->
      let a0 = e.Ellipsoid.Ellipsoid.a in
      let b' = Ellipsoid.Ellipsoid.b e in
      let e2' = Ellipsoid.Ellipsoid.e2 e in
      let ep2' = Ellipsoid.Ellipsoid.ep2 e in
      let s = sin phi in
      let c = cos phi in
      let next =
        atan
          (safe_div
            (RbaseSymbolsImpl.coq_Rplus z0
              (RbaseSymbolsImpl.coq_Rmult
                (RbaseSymbolsImpl.coq_Rmult ep2' b') (cube s)))
            (coq_Rminus pxy
              (RbaseSymbolsImpl.coq_Rmult (RbaseSymbolsImpl.coq_Rmult e2' a0)
                (cube c))))
      in
      iterate_phi k e pxy z0 next

  (** val ecef_to_geodetic :
      Ellipsoid.Ellipsoid.coq_Ellipsoid -> coq_Cartesian -> coq_Geodetic **)

  let ecef_to_geodetic e c =
    let a0 = e.Ellipsoid.Ellipsoid.a in
    let b' = Ellipsoid.Ellipsoid.b e in
    let x0 = c.x in
    let y0 = c.y in
    let z0 = c.z in
    let pxy = sqrt (RbaseSymbolsImpl.coq_Rplus (sq x0) (sq y0)) in
    let lam = atan2_sur y0 x0 in
    let phi0 =
      atan
        (safe_div (RbaseSymbolsImpl.coq_Rmult z0 a0)
          (RbaseSymbolsImpl.coq_Rmult pxy b'))
    in
    let phi = iterate_phi (S (S (S (S (S O))))) e pxy z0 phi0 in
    let n = Ellipsoid.Ellipsoid.prime_vertical e phi in
    let h0 = coq_Rminus (safe_div pxy (cos phi)) n in
    { lat = phi; lon = lam; h = h0 }

  (** val roundtrip_abs_error_m :
      Ellipsoid.Ellipsoid.coq_Ellipsoid -> coq_Geodetic ->
      RbaseSymbolsImpl.coq_R **)

  let roundtrip_abs_error_m e g =
    let p = geodetic_to_ecef e g in
    let g' = ecef_to_geodetic e p in
    let p' = geodetic_to_ecef e g' in norm (sub p p')
 end
