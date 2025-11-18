open BinNums
open Datatypes
open RIneq
open Ranalysis1
open Rdefinitions
open SeqProp
open Specif

(** val coq_Dichotomy_lb :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
    (RbaseSymbolsImpl.coq_R -> bool) -> nat -> RbaseSymbolsImpl.coq_R **)

let rec coq_Dichotomy_lb x y p = function
| O -> x
| S n0 ->
  let down = coq_Dichotomy_lb x y p n0 in
  let up = coq_Dichotomy_ub x y p n0 in
  let z =
    coq_Rdiv (RbaseSymbolsImpl.coq_Rplus down up)
      (coq_IZR (Zpos (Coq_xO Coq_xH)))
  in
  (match p z with
   | Coq_true -> down
   | Coq_false -> z)

(** val coq_Dichotomy_ub :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
    (RbaseSymbolsImpl.coq_R -> bool) -> nat -> RbaseSymbolsImpl.coq_R **)

and coq_Dichotomy_ub x y p = function
| O -> y
| S n0 ->
  let down = coq_Dichotomy_lb x y p n0 in
  let up = coq_Dichotomy_ub x y p n0 in
  let z =
    coq_Rdiv (RbaseSymbolsImpl.coq_Rplus down up)
      (coq_IZR (Zpos (Coq_xO Coq_xH)))
  in
  (match p z with
   | Coq_true -> z
   | Coq_false -> up)

(** val dicho_up :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
    (RbaseSymbolsImpl.coq_R -> bool) -> nat -> RbaseSymbolsImpl.coq_R **)

let dicho_up =
  coq_Dichotomy_ub

(** val dicho_up_cv :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R ->
    (RbaseSymbolsImpl.coq_R -> bool) -> RbaseSymbolsImpl.coq_R **)

let dicho_up_cv x y p =
  decreasing_cv (dicho_up x y p)

(** val cond_positivity : RbaseSymbolsImpl.coq_R -> bool **)

let cond_positivity x =
  match coq_Rle_dec (coq_IZR Z0) x with
  | Coq_left -> Coq_true
  | Coq_right -> Coq_false

(** val coq_IVT :
    (RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R) ->
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let coq_IVT f x y =
  dicho_up_cv x y (fun z -> cond_positivity (f z))

(** val coq_IVT_cor :
    (RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R) ->
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let coq_IVT_cor f x y =
  let s = total_order_T (coq_IZR Z0) (f x) in
  (match s with
   | Coq_inleft s0 ->
     (match s0 with
      | Coq_left ->
        let s1 = total_order_T (coq_IZR Z0) (f y) in
        (match s1 with
         | Coq_inleft s2 ->
           (match s2 with
            | Coq_left -> assert false (* absurd case *)
            | Coq_right -> y)
         | Coq_inright -> coq_IVT (opp_fct f) x y)
      | Coq_right -> x)
   | Coq_inright ->
     let s0 = total_order_T (coq_IZR Z0) (f y) in
     (match s0 with
      | Coq_inleft s1 ->
        (match s1 with
         | Coq_left -> coq_IVT f x y
         | Coq_right -> y)
      | Coq_inright -> assert false (* absurd case *)))

(** val coq_Rsqrt_exists :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let coq_Rsqrt_exists y =
  let f = fun x -> coq_Rminus (coq_Rsqr x) y in
  let s = total_order_T y (coq_IZR (Zpos Coq_xH)) in
  (match s with
   | Coq_inleft s0 ->
     (match s0 with
      | Coq_left -> coq_IVT_cor f (coq_IZR Z0) (coq_IZR (Zpos Coq_xH))
      | Coq_right -> coq_IZR (Zpos Coq_xH))
   | Coq_inright -> coq_IVT_cor f (coq_IZR Z0) y)

(** val coq_Rsqrt : nonnegreal -> RbaseSymbolsImpl.coq_R **)

let coq_Rsqrt y =
  coq_Rsqrt_exists (nonneg y)
