open Rdefinitions
open Specif

val coq_Rlt_dec : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> sumbool

val coq_Rle_dec : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> sumbool

val coq_Rsqr : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R

val coq_Req_EM_T : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> sumbool

type nonnegreal =
  RbaseSymbolsImpl.coq_R
  (* singleton inductive, whose constructor was mknonnegreal *)

val nonneg : nonnegreal -> RbaseSymbolsImpl.coq_R
