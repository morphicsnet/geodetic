open BinNums
open Datatypes
open Rdefinitions

(** val pow : RbaseSymbolsImpl.coq_R -> nat -> RbaseSymbolsImpl.coq_R **)

let rec pow r = function
| O -> coq_IZR (Zpos Coq_xH)
| S n0 -> RbaseSymbolsImpl.coq_Rmult r (pow r n0)
