open BinNums
open BinPos
open ConstructiveEpsilon
open Datatypes
open Specif

val coq_Z_inj_nat : coq_Z -> nat

val coq_Z_inj_nat_rev : nat -> coq_Z

val constructive_indefinite_ground_description_Z : (coq_Z -> sumbool) -> coq_Z
