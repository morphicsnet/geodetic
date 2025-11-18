open BinNums
open ClassicalDedekindReals
open ConstructiveLUB
open ConstructiveRcomplete
open Datatypes
open Rdefinitions

type __ = Obj.t

val coq_INR : nat -> RbaseSymbolsImpl.coq_R

val completeness : __ -> RbaseSymbolsImpl.coq_R
