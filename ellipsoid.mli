open BinNums
open R_sqrt
open Rdefinitions
open Rtrigo1
open Rtrigo_def

module Units :
 sig
  type coq_Degrees =
    RbaseSymbolsImpl.coq_R
    (* singleton inductive, whose constructor was Build_Degrees *)

  val deg_val : coq_Degrees -> RbaseSymbolsImpl.coq_R

  type coq_Radians =
    RbaseSymbolsImpl.coq_R
    (* singleton inductive, whose constructor was Build_Radians *)

  val rad_val : coq_Radians -> RbaseSymbolsImpl.coq_R

  type coq_Meters =
    RbaseSymbolsImpl.coq_R
    (* singleton inductive, whose constructor was Build_Meters *)

  val m_val : coq_Meters -> RbaseSymbolsImpl.coq_R

  val deg2rad : coq_Degrees -> coq_Radians

  val rad2deg : coq_Radians -> coq_Degrees

  val meters_of : coq_Meters -> RbaseSymbolsImpl.coq_R

  val degrees_of : coq_Degrees -> RbaseSymbolsImpl.coq_R

  val radians_of : coq_Radians -> RbaseSymbolsImpl.coq_R
 end

module Ellipsoid :
 sig
  type coq_Ellipsoid = { a : RbaseSymbolsImpl.coq_R;
                         f : RbaseSymbolsImpl.coq_R }

  val a : coq_Ellipsoid -> RbaseSymbolsImpl.coq_R

  val f : coq_Ellipsoid -> RbaseSymbolsImpl.coq_R

  val b : coq_Ellipsoid -> RbaseSymbolsImpl.coq_R

  val e2 : coq_Ellipsoid -> RbaseSymbolsImpl.coq_R

  val ep2 : coq_Ellipsoid -> RbaseSymbolsImpl.coq_R

  val sin_phi : Units.coq_Radians -> RbaseSymbolsImpl.coq_R

  val cos_phi : Units.coq_Radians -> RbaseSymbolsImpl.coq_R

  val prime_vertical :
    coq_Ellipsoid -> Units.coq_Radians -> RbaseSymbolsImpl.coq_R

  val meridian_radius :
    coq_Ellipsoid -> Units.coq_Radians -> RbaseSymbolsImpl.coq_R
 end
