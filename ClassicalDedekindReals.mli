open BinInt
open BinNums
open BinPos
open ConstructiveCauchyReals
open Datatypes
open Nat0
open PeanoNat
open QArith_base
open QExtra
open Qabs
open Specif

val sig_forall_dec : (nat -> sumbool) -> nat sumor

val sig_not_dec : sumbool

val lowerCutBelow : (coq_Q -> bool) -> coq_Q

val lowerCutAbove : (coq_Q -> bool) -> coq_Q

type coq_DReal = (coq_Q -> bool)

val coq_DRealQlim_rec : (coq_Q -> bool) -> nat -> nat -> coq_Q

val coq_DRealAbstr : coq_CReal -> coq_DReal

val coq_DRealQlim : coq_DReal -> nat -> coq_Q

val coq_DRealQlimExp2 : coq_DReal -> nat -> coq_Q

val coq_CReal_of_DReal_seq : coq_DReal -> coq_Z -> coq_Q

val coq_CReal_of_DReal_scale : coq_DReal -> coq_Z

val coq_DRealRepr : coq_DReal -> coq_CReal
