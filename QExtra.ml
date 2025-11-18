open BinInt
open BinNums
open BinPos
open QArith_base
open Qabs

(** val coq_Pos_log2floor_plus1 : positive -> positive **)

let rec coq_Pos_log2floor_plus1 = function
| Coq_xI p' -> Pos.succ (coq_Pos_log2floor_plus1 p')
| Coq_xO p' -> Pos.succ (coq_Pos_log2floor_plus1 p')
| Coq_xH -> Coq_xH

(** val coq_Qbound_lt_ZExp2 : coq_Q -> coq_Z **)

let coq_Qbound_lt_ZExp2 q =
  match q.coq_Qnum with
  | Z0 ->
    Zneg (Coq_xO (Coq_xO (Coq_xO (Coq_xI (Coq_xO (Coq_xI (Coq_xI (Coq_xI
      (Coq_xI Coq_xH)))))))))
  | Zpos p ->
    Z.pos_sub (Pos.succ (coq_Pos_log2floor_plus1 p))
      (coq_Pos_log2floor_plus1 q.coq_Qden)
  | Zneg _ -> Z0

(** val coq_Qbound_ltabs_ZExp2 : coq_Q -> coq_Z **)

let coq_Qbound_ltabs_ZExp2 q =
  coq_Qbound_lt_ZExp2 (coq_Qabs q)

(** val coq_QarchimedeanExp2_Z : coq_Q -> coq_Z **)

let coq_QarchimedeanExp2_Z =
  coq_Qbound_lt_ZExp2
