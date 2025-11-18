open BinNums
open Rbasic_fun
open Rdefinitions
open Rsqrt_def
open Specif

(** val sqrt : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let sqrt x =
  match coq_Rcase_abs x with
  | Coq_left -> coq_IZR Z0
  | Coq_right -> coq_Rsqrt x
