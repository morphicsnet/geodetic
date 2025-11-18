open BinNums
open Datatypes
open RIneq
open R_sqrt
open Ratan
open Rdefinitions
open Rtrigo1
open Rtrigo_def
open Specif

module ECEF :
 sig
  type coq_Cartesian = { x : RbaseSymbolsImpl.coq_R;
                         y : RbaseSymbolsImpl.coq_R;
                         z : RbaseSymbolsImpl.coq_R }

  val x : coq_Cartesian -> RbaseSymbolsImpl.coq_R

  val y : coq_Cartesian -> RbaseSymbolsImpl.coq_R

  val z : coq_Cartesian -> RbaseSymbolsImpl.coq_R

  type coq_Geodetic = { lat : Ellipsoid.Units.coq_Radians;
                        lon : Ellipsoid.Units.coq_Radians;
                        h : Ellipsoid.Units.coq_Meters }

  val lat : coq_Geodetic -> Ellipsoid.Units.coq_Radians

  val lon : coq_Geodetic -> Ellipsoid.Units.coq_Radians

  val h : coq_Geodetic -> Ellipsoid.Units.coq_Meters

  val sq : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R

  val norm : coq_Cartesian -> RbaseSymbolsImpl.coq_R

  val sub : coq_Cartesian -> coq_Cartesian -> coq_Cartesian

  val geodetic_to_ecef :
    Ellipsoid.Ellipsoid.coq_Ellipsoid -> coq_Geodetic -> coq_Cartesian

  val cube : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R

  val safe_div :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R

  val atan2_sur :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R

  val iterate_phi :
    nat -> Ellipsoid.Ellipsoid.coq_Ellipsoid -> RbaseSymbolsImpl.coq_R ->
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R

  val ecef_to_geodetic :
    Ellipsoid.Ellipsoid.coq_Ellipsoid -> coq_Cartesian -> coq_Geodetic

  val roundtrip_abs_error_m :
    Ellipsoid.Ellipsoid.coq_Ellipsoid -> coq_Geodetic ->
    RbaseSymbolsImpl.coq_R
 end
