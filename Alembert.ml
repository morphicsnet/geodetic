open BinNums
open Datatypes
open Raxioms
open Rbasic_fun
open Rdefinitions
open Rpow_def
open Specif

let __ = let rec f _ = Obj.repr f in Obj.repr f

(** val coq_Alembert_C1 :
    (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R **)

let coq_Alembert_C1 _ =
  completeness __

(** val coq_Alembert_C2 :
    (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R **)

let coq_Alembert_C2 an =
  let vn = fun i ->
    coq_Rdiv
      (RbaseSymbolsImpl.coq_Rplus
        (RbaseSymbolsImpl.coq_Rmult (coq_IZR (Zpos (Coq_xO Coq_xH)))
          (coq_Rabs (an i))) (an i)) (coq_IZR (Zpos (Coq_xO Coq_xH)))
  in
  let wn = fun i ->
    coq_Rdiv
      (coq_Rminus
        (RbaseSymbolsImpl.coq_Rmult (coq_IZR (Zpos (Coq_xO Coq_xH)))
          (coq_Rabs (an i))) (an i)) (coq_IZR (Zpos (Coq_xO Coq_xH)))
  in
  let h5 = coq_Alembert_C1 vn in
  let h6 = coq_Alembert_C1 wn in coq_Rminus h5 h6

(** val coq_AlembertC3_step1 :
    (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R ->
    RbaseSymbolsImpl.coq_R **)

let coq_AlembertC3_step1 an x =
  let bn = fun i -> RbaseSymbolsImpl.coq_Rmult (an i) (pow x i) in
  coq_Alembert_C2 bn

(** val coq_AlembertC3_step2 :
    (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R ->
    RbaseSymbolsImpl.coq_R **)

let coq_AlembertC3_step2 an _ =
  an O

(** val coq_Alembert_C3 :
    (nat -> RbaseSymbolsImpl.coq_R) -> RbaseSymbolsImpl.coq_R ->
    RbaseSymbolsImpl.coq_R **)

let coq_Alembert_C3 an x =
  let s = total_order_T x (coq_IZR Z0) in
  (match s with
   | Coq_inleft s0 ->
     (match s0 with
      | Coq_left -> coq_AlembertC3_step1 an x
      | Coq_right -> coq_AlembertC3_step2 an x)
   | Coq_inright -> coq_AlembertC3_step1 an x)
