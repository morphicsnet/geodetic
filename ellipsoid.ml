open BinNums
open R_sqrt
open Rdefinitions
open Rtrigo1
open Rtrigo_def

module Units =
 struct
  type coq_Degrees =
    RbaseSymbolsImpl.coq_R
    (* singleton inductive, whose constructor was Build_Degrees *)

  (** val deg_val : coq_Degrees -> RbaseSymbolsImpl.coq_R **)

  let deg_val d =
    d

  type coq_Radians =
    RbaseSymbolsImpl.coq_R
    (* singleton inductive, whose constructor was Build_Radians *)

  (** val rad_val : coq_Radians -> RbaseSymbolsImpl.coq_R **)

  let rad_val r =
    r

  type coq_Meters =
    RbaseSymbolsImpl.coq_R
    (* singleton inductive, whose constructor was Build_Meters *)

  (** val m_val : coq_Meters -> RbaseSymbolsImpl.coq_R **)

  let m_val m =
    m

  (** val deg2rad : coq_Degrees -> coq_Radians **)

  let deg2rad d =
    RbaseSymbolsImpl.coq_Rmult
      (coq_Rdiv coq_PI
        (coq_IZR (Zpos (Coq_xO (Coq_xO (Coq_xI (Coq_xO (Coq_xI (Coq_xI
          (Coq_xO Coq_xH)))))))))) (deg_val d)

  (** val rad2deg : coq_Radians -> coq_Degrees **)

  let rad2deg r =
    RbaseSymbolsImpl.coq_Rmult
      (coq_Rdiv
        (coq_IZR (Zpos (Coq_xO (Coq_xO (Coq_xI (Coq_xO (Coq_xI (Coq_xI
          (Coq_xO Coq_xH))))))))) coq_PI) (rad_val r)

  (** val meters_of : coq_Meters -> RbaseSymbolsImpl.coq_R **)

  let meters_of =
    m_val

  (** val degrees_of : coq_Degrees -> RbaseSymbolsImpl.coq_R **)

  let degrees_of =
    deg_val

  (** val radians_of : coq_Radians -> RbaseSymbolsImpl.coq_R **)

  let radians_of =
    rad_val
 end

module Ellipsoid =
 struct
  type coq_Ellipsoid = { a : RbaseSymbolsImpl.coq_R;
                         f : RbaseSymbolsImpl.coq_R }

  (** val a : coq_Ellipsoid -> RbaseSymbolsImpl.coq_R **)

  let a e =
    e.a

  (** val f : coq_Ellipsoid -> RbaseSymbolsImpl.coq_R **)

  let f e =
    e.f

  (** val b : coq_Ellipsoid -> RbaseSymbolsImpl.coq_R **)

  let b e =
    RbaseSymbolsImpl.coq_Rmult e.a (coq_Rminus (coq_IZR (Zpos Coq_xH)) e.f)

  (** val e2 : coq_Ellipsoid -> RbaseSymbolsImpl.coq_R **)

  let e2 e =
    let f0 = e.f in
    RbaseSymbolsImpl.coq_Rmult f0
      (coq_Rminus (coq_IZR (Zpos (Coq_xO Coq_xH))) f0)

  (** val ep2 : coq_Ellipsoid -> RbaseSymbolsImpl.coq_R **)

  let ep2 e =
    let e2' = e2 e in coq_Rdiv e2' (coq_Rminus (coq_IZR (Zpos Coq_xH)) e2')

  (** val sin_phi : Units.coq_Radians -> RbaseSymbolsImpl.coq_R **)

  let sin_phi phi =
    sin (Units.radians_of phi)

  (** val cos_phi : Units.coq_Radians -> RbaseSymbolsImpl.coq_R **)

  let cos_phi phi =
    cos (Units.radians_of phi)

  (** val prime_vertical :
      coq_Ellipsoid -> Units.coq_Radians -> RbaseSymbolsImpl.coq_R **)

  let prime_vertical e phi =
    let e2' = e2 e in
    coq_Rdiv e.a
      (sqrt
        (coq_Rminus (coq_IZR (Zpos Coq_xH))
          (RbaseSymbolsImpl.coq_Rmult
            (RbaseSymbolsImpl.coq_Rmult e2' (sin_phi phi)) (sin_phi phi))))

  (** val meridian_radius :
      coq_Ellipsoid -> Units.coq_Radians -> RbaseSymbolsImpl.coq_R **)

  let meridian_radius e phi =
    let n = prime_vertical e phi in
    let e2' = e2 e in
    coq_Rdiv
      (RbaseSymbolsImpl.coq_Rmult n (coq_Rminus (coq_IZR (Zpos Coq_xH)) e2'))
      (coq_Rminus (coq_IZR (Zpos Coq_xH))
        (RbaseSymbolsImpl.coq_Rmult
          (RbaseSymbolsImpl.coq_Rmult e2' (sin_phi phi)) (sin_phi phi)))
 end
