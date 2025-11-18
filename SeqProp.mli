open Datatypes
open Raxioms
open Rdefinitions

val opp_seq :
  (nat -> RbaseSymbolsImpl.coq_R) -> nat -> RbaseSymbolsImpl.coq_R

val growing_cv : (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R

val decreasing_cv : (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R
