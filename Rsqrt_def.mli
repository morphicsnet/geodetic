open BinNums
open Datatypes
open RIneq
open Ranalysis1
open Rdefinitions
open SeqProp
open Specif

val coq_Dichotomy_lb :
  RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> (RbaseSymbolsImpl.coq_R
  -> bool) -> nat -> RbaseSymbolsImpl.coq_R

val coq_Dichotomy_ub :
  RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> (RbaseSymbolsImpl.coq_R
  -> bool) -> nat -> RbaseSymbolsImpl.coq_R

val dicho_up :
  RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> (RbaseSymbolsImpl.coq_R
  -> bool) -> nat -> RbaseSymbolsImpl.coq_R

val dicho_up_cv :
  RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> (RbaseSymbolsImpl.coq_R
  -> bool) -> RbaseSymbolsImpl.coq_R

val cond_positivity : RbaseSymbolsImpl.coq_R -> bool

val coq_IVT :
  (RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R) ->
  RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R

val coq_IVT_cor :
  (RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R) ->
  RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R

val coq_Rsqrt_exists : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R

val coq_Rsqrt : nonnegreal -> RbaseSymbolsImpl.coq_R
