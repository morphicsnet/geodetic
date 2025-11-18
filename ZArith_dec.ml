open BinInt
open BinNums
open Datatypes
open Specif

(** val coq_Z_lt_dec : coq_Z -> coq_Z -> sumbool **)

let coq_Z_lt_dec x y =
  match Z.compare x y with
  | Lt -> Coq_left
  | _ -> Coq_right

(** val coq_Z_lt_ge_dec : coq_Z -> coq_Z -> sumbool **)

let coq_Z_lt_ge_dec =
  coq_Z_lt_dec

(** val coq_Z_lt_le_dec : coq_Z -> coq_Z -> sumbool **)

let coq_Z_lt_le_dec =
  coq_Z_lt_ge_dec
