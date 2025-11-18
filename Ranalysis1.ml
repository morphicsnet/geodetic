open Rdefinitions

(** val opp_fct :
    (RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R) ->
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let opp_fct f x =
  RbaseSymbolsImpl.coq_Ropp (f x)
