open BinInt
open BinNums
open BinPos
open Ring_theory
open Specif
open ZArith_dec

type coq_Q = { coq_Qnum : coq_Z; coq_Qden : positive }

val coq_Qplus : coq_Q -> coq_Q -> coq_Q

val coq_Qmult : coq_Q -> coq_Q -> coq_Q

val coq_Qopp : coq_Q -> coq_Q

val coq_Qminus : coq_Q -> coq_Q -> coq_Q

val coq_Qinv : coq_Q -> coq_Q

val coq_Qdiv : coq_Q -> coq_Q -> coq_Q

val coq_Qlt_le_dec : coq_Q -> coq_Q -> sumbool

val coq_Qarchimedean : coq_Q -> positive

val coq_Qpower_positive : coq_Q -> positive -> coq_Q

val coq_Qpower : coq_Q -> coq_Z -> coq_Q
