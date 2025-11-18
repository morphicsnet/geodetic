open Rdefinitions
open Specif

(** val coq_Rlt_dec :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> sumbool **)

let coq_Rlt_dec r1 r2 =
  let h = total_order_T r1 r2 in
  (match h with
   | Coq_inleft x -> x
   | Coq_inright -> Coq_right)

(** val coq_Rle_dec :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> sumbool **)

let coq_Rle_dec r1 r2 =
  let h = total_order_T r1 r2 in
  (match h with
   | Coq_inleft _ -> Coq_left
   | Coq_inright -> Coq_right)

(** val coq_Rsqr : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let coq_Rsqr r =
  RbaseSymbolsImpl.coq_Rmult r r

(** val coq_Req_EM_T :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> sumbool **)

let coq_Req_EM_T r1 r2 =
  let s = total_order_T r1 r2 in
  (match s with
   | Coq_inleft s0 ->
     (match s0 with
      | Coq_left -> Coq_right
      | Coq_right -> Coq_left)
   | Coq_inright -> Coq_right)

type nonnegreal =
  RbaseSymbolsImpl.coq_R
  (* singleton inductive, whose constructor was mknonnegreal *)

(** val nonneg : nonnegreal -> RbaseSymbolsImpl.coq_R **)

let nonneg n =
  n
