open BinInt
open BinNums
open CMorphisms
open CRelationClasses
open ConstructiveExtra
open Datatypes
open QArith_base
open QExtra
open Qreduction
open Specif

type __ = Obj.t

type coq_CReal = { seq : (coq_Z -> coq_Q); scale : coq_Z }

type coq_CRealLt = coq_Z

type coq_CReal_appart = (coq_CRealLt, coq_CRealLt) sum

val coq_CRealLtEpsilon : coq_CReal -> coq_CReal -> coq_CRealLt

val coq_CRealLt_lpo_dec :
  coq_CReal -> coq_CReal -> (__ -> (nat -> sumbool) -> nat sumor) ->
  (coq_CRealLt, __) sum

val coq_CRealLt_above : coq_CReal -> coq_CReal -> coq_CRealLt -> coq_Z

val coq_CRealLt_dec :
  coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> (coq_CRealLt,
  coq_CRealLt) sum

val linear_order_T :
  coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> (coq_CRealLt,
  coq_CRealLt) sum

val coq_CReal_le_lt_trans :
  coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt

val coq_CReal_lt_le_trans :
  coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt

val coq_CReal_lt_trans :
  coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt ->
  coq_CRealLt

val coq_CRealLt_morph :
  coq_CReal -> coq_CReal -> coq_CReal -> coq_CReal -> (coq_CRealLt,
  coq_CRealLt) iffT

val inject_Q : coq_Q -> coq_CReal

val coq_CRealLt_0_1 : coq_CRealLt

val coq_CReal_plus_seq : coq_CReal -> coq_CReal -> coq_Z -> coq_Q

val coq_CReal_plus_scale : coq_CReal -> coq_CReal -> coq_Z

val coq_CReal_plus : coq_CReal -> coq_CReal -> coq_CReal

val coq_CReal_opp_seq : coq_CReal -> coq_Z -> coq_Q

val coq_CReal_opp_scale : coq_CReal -> coq_Z

val coq_CReal_opp : coq_CReal -> coq_CReal

val coq_CReal_plus_lt_compat_l :
  coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt

val coq_CReal_plus_lt_reg_l :
  coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt

val coq_CReal_plus_lt_reg_r :
  coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt

val inject_Q_lt : coq_Q -> coq_Q -> coq_CRealLt
