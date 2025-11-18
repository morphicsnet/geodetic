open BinNums
open BinPos
open ConstructiveEpsilon
open Datatypes
open Specif

(** val coq_Z_inj_nat : coq_Z -> nat **)

let coq_Z_inj_nat = function
| Z0 -> O
| Zpos p -> Pos.to_nat (Coq_xO p)
| Zneg p -> Pos.to_nat (Pos.pred_double p)

(** val coq_Z_inj_nat_rev : nat -> coq_Z **)

let coq_Z_inj_nat_rev n = match n with
| O -> Z0
| S _ ->
  (match Pos.of_nat n with
   | Coq_xI p -> Zneg (Pos.succ p)
   | Coq_xO p -> Zpos p
   | Coq_xH -> Zneg Coq_xH)

(** val constructive_indefinite_ground_description_Z :
    (coq_Z -> sumbool) -> coq_Z **)

let constructive_indefinite_ground_description_Z x =
  constructive_indefinite_ground_description coq_Z_inj_nat coq_Z_inj_nat_rev x
