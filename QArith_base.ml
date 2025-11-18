open BinInt
open BinNums
open BinPos
open Ring_theory
open Specif
open ZArith_dec

type coq_Q = { coq_Qnum : coq_Z; coq_Qden : positive }

(** val coq_Qplus : coq_Q -> coq_Q -> coq_Q **)

let coq_Qplus x y =
  { coq_Qnum =
    (Z.add (Z.mul x.coq_Qnum (Zpos y.coq_Qden))
      (Z.mul y.coq_Qnum (Zpos x.coq_Qden))); coq_Qden =
    (Pos.mul x.coq_Qden y.coq_Qden) }

(** val coq_Qmult : coq_Q -> coq_Q -> coq_Q **)

let coq_Qmult x y =
  { coq_Qnum = (Z.mul x.coq_Qnum y.coq_Qnum); coq_Qden =
    (Pos.mul x.coq_Qden y.coq_Qden) }

(** val coq_Qopp : coq_Q -> coq_Q **)

let coq_Qopp x =
  { coq_Qnum = (Z.opp x.coq_Qnum); coq_Qden = x.coq_Qden }

(** val coq_Qminus : coq_Q -> coq_Q -> coq_Q **)

let coq_Qminus x y =
  coq_Qplus x (coq_Qopp y)

(** val coq_Qinv : coq_Q -> coq_Q **)

let coq_Qinv x =
  match x.coq_Qnum with
  | Z0 -> { coq_Qnum = Z0; coq_Qden = Coq_xH }
  | Zpos p -> { coq_Qnum = (Zpos x.coq_Qden); coq_Qden = p }
  | Zneg p -> { coq_Qnum = (Zneg x.coq_Qden); coq_Qden = p }

(** val coq_Qdiv : coq_Q -> coq_Q -> coq_Q **)

let coq_Qdiv x y =
  coq_Qmult x (coq_Qinv y)

(** val coq_Qlt_le_dec : coq_Q -> coq_Q -> sumbool **)

let coq_Qlt_le_dec x y =
  coq_Z_lt_le_dec (Z.mul x.coq_Qnum (Zpos y.coq_Qden))
    (Z.mul y.coq_Qnum (Zpos x.coq_Qden))

(** val coq_Qarchimedean : coq_Q -> positive **)

let coq_Qarchimedean q =
  let { coq_Qnum = a; coq_Qden = _ } = q in
  (match a with
   | Zpos p -> Pos.add p Coq_xH
   | _ -> Coq_xH)

(** val coq_Qpower_positive : coq_Q -> positive -> coq_Q **)

let coq_Qpower_positive =
  pow_pos coq_Qmult

(** val coq_Qpower : coq_Q -> coq_Z -> coq_Q **)

let coq_Qpower q = function
| Z0 -> { coq_Qnum = (Zpos Coq_xH); coq_Qden = Coq_xH }
| Zpos p -> coq_Qpower_positive q p
| Zneg p -> coq_Qinv (coq_Qpower_positive q p)
