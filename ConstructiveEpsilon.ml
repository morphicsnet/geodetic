open Datatypes
open Specif

(** val linear_search : (nat -> sumbool) -> nat -> nat **)

let rec linear_search p_dec m =
  match p_dec m with
  | Coq_left -> m
  | Coq_right -> linear_search p_dec (S m)

(** val constructive_indefinite_ground_description_nat :
    (nat -> sumbool) -> nat **)

let constructive_indefinite_ground_description_nat p_dec =
  linear_search p_dec O

(** val coq_P'_decidable :
    (nat -> 'a1) -> ('a1 -> sumbool) -> nat -> sumbool **)

let coq_P'_decidable g p_decidable n =
  p_decidable (g n)

(** val constructive_indefinite_ground_description :
    ('a1 -> nat) -> (nat -> 'a1) -> ('a1 -> sumbool) -> 'a1 **)

let constructive_indefinite_ground_description _ g p_decidable =
  let h1 =
    constructive_indefinite_ground_description_nat
      (coq_P'_decidable g p_decidable)
  in
  g h1
