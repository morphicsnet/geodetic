open BinNums
open ConstructiveCauchyReals
open QArith_base
open Qabs

(** val coq_CReal_abs_seq : coq_CReal -> coq_Z -> coq_Q **)

let coq_CReal_abs_seq x n =
  coq_Qabs (x.seq n)

(** val coq_CReal_abs_scale : coq_CReal -> coq_Z **)

let coq_CReal_abs_scale x =
  x.scale

(** val coq_CReal_abs : coq_CReal -> coq_CReal **)

let coq_CReal_abs x =
  { seq = (coq_CReal_abs_seq x); scale = (coq_CReal_abs_scale x) }
