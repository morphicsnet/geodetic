open BinNums
open ClassicalDedekindReals
open ConstructiveLUB
open ConstructiveRcomplete
open Datatypes
open Rdefinitions

type __ = Obj.t

(** val coq_INR : nat -> RbaseSymbolsImpl.coq_R **)

let rec coq_INR = function
| O -> coq_IZR Z0
| S n0 ->
  (match n0 with
   | O -> coq_IZR (Zpos Coq_xH)
   | S _ -> RbaseSymbolsImpl.coq_Rplus (coq_INR n0) (coq_IZR (Zpos Coq_xH)))

(** val completeness : __ -> RbaseSymbolsImpl.coq_R **)

let completeness _ =
  let s =
    coq_CR_sig_lub coq_CRealConstructive (fun _ -> sig_forall_dec) (fun _ ->
      sig_not_dec)
  in
  RbaseSymbolsImpl.coq_Rabst (Obj.magic s)
