open BinInt
open BinNums
open BinPos
open ConstructiveCauchyAbs
open ConstructiveCauchyReals
open ConstructiveCauchyRealsMult
open ConstructiveExtra
open ConstructiveReals
open Datatypes
open Nat0
open QArith_base
open QExtra
open Qabs
open Specif

type seq_cv = positive -> nat

type coq_Un_cauchy_mod = positive -> nat

val coq_CReal_from_cauchy_cm : coq_Z -> positive

val coq_CReal_from_cauchy_seq :
  (nat -> coq_CReal) -> coq_Un_cauchy_mod -> coq_Z -> coq_Q

val coq_Rup_pos : coq_CReal -> (positive, coq_CRealLt) sigT

val coq_CReal_from_cauchy_scale :
  (nat -> coq_CReal) -> coq_Un_cauchy_mod -> coq_Z

val coq_CReal_from_cauchy :
  (nat -> coq_CReal) -> coq_Un_cauchy_mod -> coq_CReal

val coq_Rcauchy_complete :
  (nat -> coq_CReal) -> coq_Un_cauchy_mod -> (coq_CReal, seq_cv) sigT

val coq_CRealLtIsLinear : (coq_CReal, coq_CRealLt) isLinearOrder

val coq_CRealComplete :
  (nat -> coq_CReal) -> (positive -> nat) -> (coq_CReal, positive -> nat) sigT

val sumbool_or_not_or : sumbool -> sumbool -> sumbool

val coq_CRealLtDisjunctEpsilon :
  coq_CReal -> coq_CReal -> coq_CReal -> coq_CReal -> (coq_CRealLt,
  coq_CRealLt) sum

val coq_CRealConstructive : coq_ConstructiveReals
