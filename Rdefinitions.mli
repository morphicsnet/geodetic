open BinNums
open ClassicalDedekindReals
open ConstructiveCauchyReals
open ConstructiveCauchyRealsMult
open ConstructiveRcomplete
open Datatypes
open QArith_base
open Specif

type __ = Obj.t

module type RbaseSymbolsSig =
 sig
  type coq_R

  val coq_Rabst : coq_CReal -> coq_R

  val coq_Rrepr : coq_R -> coq_CReal

  val coq_R0 : coq_R

  val coq_R1 : coq_R

  val coq_Rplus : coq_R -> coq_R -> coq_R

  val coq_Rmult : coq_R -> coq_R -> coq_R

  val coq_Ropp : coq_R -> coq_R
 end

module RbaseSymbolsImpl :
 RbaseSymbolsSig

val coq_Rminus :
  RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R

val coq_IPR_2 : positive -> RbaseSymbolsImpl.coq_R

val coq_IPR : positive -> RbaseSymbolsImpl.coq_R

val coq_IZR : coq_Z -> RbaseSymbolsImpl.coq_R

val total_order_T :
  RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> sumbool sumor

val coq_Req_appart_dec :
  RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> sumbool

val coq_Rrepr_appart_0 : RbaseSymbolsImpl.coq_R -> coq_CReal_appart

module type RinvSig =
 sig
  val coq_Rinv : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R
 end

module RinvImpl :
 RinvSig

val coq_Rdiv :
  RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R

val coq_Q2R : coq_Q -> RbaseSymbolsImpl.coq_R
