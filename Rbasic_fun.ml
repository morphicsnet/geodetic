open BinNums
open RIneq
open Rdefinitions
open Specif

(** val coq_Rcase_abs : RbaseSymbolsImpl.coq_R -> sumbool **)

let coq_Rcase_abs r =
  let x = coq_Rle_dec (coq_IZR Z0) r in
  (match x with
   | Coq_left -> Coq_right
   | Coq_right -> Coq_left)

(** val coq_Rabs : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let coq_Rabs r =
  match coq_Rcase_abs r with
  | Coq_left -> RbaseSymbolsImpl.coq_Ropp r
  | Coq_right -> r
