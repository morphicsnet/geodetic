open BinInt
open BinNums
open CMorphisms
open ConstructiveCauchyReals
open Datatypes
open QArith_base
open Qround
open Specif

val coq_CReal_mult_seq : coq_CReal -> coq_CReal -> coq_Z -> coq_Q

val coq_CReal_mult_scale : coq_CReal -> coq_CReal -> coq_Z

val coq_CReal_mult : coq_CReal -> coq_CReal -> coq_CReal

val coq_CReal_mult_lt_0_compat :
  coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt -> coq_CRealLt

val coq_CRealArchimedean :
  coq_CReal -> (coq_Z, (coq_CRealLt, coq_CRealLt) prod) sigT

val coq_CRealLowerBound : coq_CReal -> coq_CRealLt -> coq_Z

val coq_CReal_inv_pos_cm : coq_CReal -> coq_CRealLt -> coq_Z -> coq_Z

val coq_CReal_inv_pos_seq : coq_CReal -> coq_CRealLt -> coq_Z -> coq_Q

val coq_CReal_inv_pos_scale : coq_CReal -> coq_CRealLt -> coq_Z

val coq_CReal_inv_pos : coq_CReal -> coq_CRealLt -> coq_CReal

val coq_CReal_neg_lt_pos : coq_CReal -> coq_CRealLt -> coq_CRealLt

val coq_CReal_inv : coq_CReal -> coq_CReal_appart -> coq_CReal

val coq_CReal_inv_0_lt_compat :
  coq_CReal -> coq_CReal_appart -> coq_CRealLt -> coq_CRealLt

val coq_CRealQ_dense :
  coq_CReal -> coq_CReal -> coq_CRealLt -> (coq_Q, (coq_CRealLt, coq_CRealLt)
  prod) sigT
