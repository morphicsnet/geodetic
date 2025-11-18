open BinNums
open Datatypes
open Rdefinitions
open Rtrigo1

module Helmert :
 sig
  type coq_Params = { dx_m : RbaseSymbolsImpl.coq_R;
                      dy_m : RbaseSymbolsImpl.coq_R;
                      dz_m : RbaseSymbolsImpl.coq_R;
                      rx_as : RbaseSymbolsImpl.coq_R;
                      ry_as : RbaseSymbolsImpl.coq_R;
                      rz_as : RbaseSymbolsImpl.coq_R;
                      s_ppm : RbaseSymbolsImpl.coq_R }

  val dx_m : coq_Params -> RbaseSymbolsImpl.coq_R

  val dy_m : coq_Params -> RbaseSymbolsImpl.coq_R

  val dz_m : coq_Params -> RbaseSymbolsImpl.coq_R

  val rx_as : coq_Params -> RbaseSymbolsImpl.coq_R

  val ry_as : coq_Params -> RbaseSymbolsImpl.coq_R

  val rz_as : coq_Params -> RbaseSymbolsImpl.coq_R

  val s_ppm : coq_Params -> RbaseSymbolsImpl.coq_R

  val pi : RbaseSymbolsImpl.coq_R

  val arcsec_to_rad : RbaseSymbolsImpl.coq_R

  val forward_ecef :
    coq_Params -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
    RbaseSymbolsImpl.coq_R -> ((RbaseSymbolsImpl.coq_R,
    RbaseSymbolsImpl.coq_R) prod, RbaseSymbolsImpl.coq_R) prod

  val linearized_forward :
    coq_Params -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
    RbaseSymbolsImpl.coq_R -> ((RbaseSymbolsImpl.coq_R,
    RbaseSymbolsImpl.coq_R) prod, RbaseSymbolsImpl.coq_R) prod

  val inverse_params : coq_Params -> coq_Params

  val inverse_ecef :
    coq_Params -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
    RbaseSymbolsImpl.coq_R -> ((RbaseSymbolsImpl.coq_R,
    RbaseSymbolsImpl.coq_R) prod, RbaseSymbolsImpl.coq_R) prod
 end
