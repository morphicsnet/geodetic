open Datatypes
open Specif

val linear_search : (nat -> sumbool) -> nat -> nat

val constructive_indefinite_ground_description_nat : (nat -> sumbool) -> nat

val coq_P'_decidable : (nat -> 'a1) -> ('a1 -> sumbool) -> nat -> sumbool

val constructive_indefinite_ground_description :
  ('a1 -> nat) -> (nat -> 'a1) -> ('a1 -> sumbool) -> 'a1
