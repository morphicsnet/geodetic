open BinNums
open Datatypes
open Raxioms
open Rbasic_fun
open Rdefinitions
open Rpow_def
open Specif

val coq_Alembert_C1 :
  (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R

val coq_Alembert_C2 :
  (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R

val coq_AlembertC3_step1 :
  (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R ->
  RbaseSymbolsImpl.coq_R

val coq_AlembertC3_step2 :
  (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R ->
  RbaseSymbolsImpl.coq_R

val coq_Alembert_C3 :
  (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R ->
  RbaseSymbolsImpl.coq_R
