open Rdefinitions
open Rsqrt_def

(** val coq_IVT_interv :
    (RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R) ->
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
    RbaseSymbolsImpl.coq_R **)

let coq_IVT_interv f x y =
  dicho_up_cv x y (fun z -> cond_positivity (f z))
