open BinNums
open Datatypes
open QArith_base
open Specif

type __ = Obj.t

type ('x, 'xlt) isLinearOrder =
  ((__, 'x -> 'x -> 'x -> 'xlt -> 'xlt -> 'xlt) prod, 'x -> 'x -> 'x -> 'xlt
  -> ('xlt, 'xlt) sum) prod

type coq_ConstructiveReals = { coq_CRltLinear : (__, __) isLinearOrder;
                               coq_CRltEpsilon : (__ -> __ -> __ -> __);
                               coq_CRltDisjunctEpsilon : (__ -> __ -> __ ->
                                                         __ -> __ -> (__, __)
                                                         sum);
                               coq_CR_of_Q : (coq_Q -> __);
                               coq_CR_of_Q_lt : (coq_Q -> coq_Q -> __ -> __);
                               coq_CRplus : (__ -> __ -> __);
                               coq_CRopp : (__ -> __);
                               coq_CRmult : (__ -> __ -> __);
                               coq_CRzero_lt_one : __;
                               coq_CRplus_lt_compat_l : (__ -> __ -> __ -> __
                                                        -> __);
                               coq_CRplus_lt_reg_l : (__ -> __ -> __ -> __ ->
                                                     __);
                               coq_CRmult_lt_0_compat : (__ -> __ -> __ -> __
                                                        -> __);
                               coq_CRinv : (__ -> (__, __) sum -> __);
                               coq_CRinv_0_lt_compat : (__ -> (__, __) sum ->
                                                       __ -> __);
                               coq_CR_Q_dense : (__ -> __ -> __ -> (coq_Q,
                                                (__, __) prod) sigT);
                               coq_CR_archimedean : (__ -> (positive, __)
                                                    sigT);
                               coq_CRabs : (__ -> __);
                               coq_CR_complete : ((nat -> __) -> (positive ->
                                                 nat) -> (__, positive ->
                                                 nat) sigT) }

type coq_CRcarrier = __
