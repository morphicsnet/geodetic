open Alembert
open BinNums
open Datatypes
open Factorial
open Nat0
open RIneq
open Raxioms
open Rdefinitions
open Rpow_def

(** val cos_n : nat -> RbaseSymbolsImpl.coq_R **)

let cos_n n =
  coq_Rdiv (pow (coq_IZR (Zneg Coq_xH)) n) (coq_INR (fact (mul (S (S O)) n)))

(** val exist_cos : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let exist_cos x =
  coq_Alembert_C3 cos_n x

(** val cos : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let cos x =
  exist_cos (coq_Rsqr x)

(** val sin_n : nat -> RbaseSymbolsImpl.coq_R **)

let sin_n n =
  coq_Rdiv (pow (coq_IZR (Zneg Coq_xH)) n)
    (coq_INR (fact (add (mul (S (S O)) n) (S O))))

(** val exist_sin : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let exist_sin x =
  coq_Alembert_C3 sin_n x

(** val sin : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let sin x =
  RbaseSymbolsImpl.coq_Rmult x (exist_sin (coq_Rsqr x))
