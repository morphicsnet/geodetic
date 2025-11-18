open BinNums
open Ranalysis5
open Rbasic_fun
open Rdefinitions
open Rtrigo1
open Specif

(** val exists_atan_in_frame :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let exists_atan_in_frame lb ub y =
  coq_IVT_interv (fun x -> coq_Rminus (tan x) y) lb ub

(** val frame_tan : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let frame_tan y =
  let s = total_order_T (coq_Rabs y) (coq_IZR (Zpos Coq_xH)) in
  (match s with
   | Coq_inleft _ -> coq_IZR (Zpos Coq_xH)
   | Coq_inright ->
     let u =
       RbaseSymbolsImpl.coq_Rmult
         (RinvImpl.coq_Rinv (coq_IZR (Zpos (Coq_xO Coq_xH))))
         (RinvImpl.coq_Rinv
           (RbaseSymbolsImpl.coq_Rplus (coq_Rabs y) (coq_IZR (Zpos Coq_xH))))
     in
     coq_Rminus (coq_Rdiv coq_PI (coq_IZR (Zpos (Coq_xO Coq_xH)))) u)

(** val pre_atan : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let pre_atan y =
  let s = frame_tan y in
  exists_atan_in_frame (RbaseSymbolsImpl.coq_Ropp s) s y

(** val atan : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let atan =
  pre_atan
