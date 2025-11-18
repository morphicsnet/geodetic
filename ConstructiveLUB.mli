open BinInt
open BinNums
open BinPos
open ConstructiveEpsilon
open ConstructiveReals
open Datatypes
open QArith_base
open Specif

type __ = Obj.t

type sig_forall_dec_T = __ -> (nat -> sumbool) -> nat sumor

type sig_not_dec_T = __ -> sumbool

val is_upper_bound_dec :
  coq_ConstructiveReals -> coq_CRcarrier -> sig_forall_dec_T -> sig_not_dec_T
  -> sumbool

val is_upper_bound_epsilon :
  coq_ConstructiveReals -> sig_forall_dec_T -> sig_not_dec_T -> nat

val is_upper_bound_not_epsilon :
  coq_ConstructiveReals -> sig_forall_dec_T -> sig_not_dec_T -> nat

type coq_DedekindDecCut = { coq_DDlow : coq_Q; coq_DDhigh : coq_Q;
                            coq_DDdec : (coq_Q -> sumbool) }

val coq_DDcut_limit_fix : coq_DedekindDecCut -> coq_Q -> nat -> coq_Q

val coq_DDcut_limit : coq_DedekindDecCut -> coq_Q -> coq_Q

val glb_dec_Q : coq_ConstructiveReals -> coq_DedekindDecCut -> coq_CRcarrier

val is_upper_bound_glb :
  coq_ConstructiveReals -> sig_not_dec_T -> sig_forall_dec_T -> coq_CRcarrier

val sig_lub :
  coq_ConstructiveReals -> sig_forall_dec_T -> sig_not_dec_T -> coq_CRcarrier

val coq_CR_sig_lub :
  coq_ConstructiveReals -> sig_forall_dec_T -> sig_not_dec_T -> coq_CRcarrier
