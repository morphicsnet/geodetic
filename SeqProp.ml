open Datatypes
open Raxioms
open Rdefinitions

let __ = let rec f _ = Obj.repr f in Obj.repr f

(** val opp_seq :
    (nat -> RbaseSymbolsImpl.coq_R) -> nat -> RbaseSymbolsImpl.coq_R **)

let opp_seq un n =
  RbaseSymbolsImpl.coq_Ropp (un n)

(** val growing_cv :
    (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R **)

let growing_cv _ =
  completeness __

(** val decreasing_cv :
    (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R **)

let decreasing_cv un =
  let h1 = growing_cv (opp_seq un) in RbaseSymbolsImpl.coq_Ropp h1
