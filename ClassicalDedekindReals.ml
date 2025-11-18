open BinInt
open BinNums
open BinPos
open ConstructiveCauchyReals
open Datatypes
open Nat0
open PeanoNat
open QArith_base
open QExtra
open Qabs
open Specif

(** val sig_forall_dec : (nat -> sumbool) -> nat sumor **)

let sig_forall_dec =
  failwith "AXIOM TO BE REALIZED"

(** val sig_not_dec : sumbool **)

let sig_not_dec =
  failwith "AXIOM TO BE REALIZED"

(** val lowerCutBelow : (coq_Q -> bool) -> coq_Q **)

let lowerCutBelow f =
  let s =
    sig_forall_dec (fun n ->
      let b = f (coq_Qopp { coq_Qnum = (Z.of_nat n); coq_Qden = Coq_xH }) in
      (match b with
       | Coq_true -> Coq_right
       | Coq_false -> Coq_left))
  in
  (match s with
   | Coq_inleft s0 -> coq_Qopp { coq_Qnum = (Z.of_nat s0); coq_Qden = Coq_xH }
   | Coq_inright -> assert false (* absurd case *))

(** val lowerCutAbove : (coq_Q -> bool) -> coq_Q **)

let lowerCutAbove f =
  let s =
    sig_forall_dec (fun n ->
      let b = f { coq_Qnum = (Z.of_nat n); coq_Qden = Coq_xH } in
      (match b with
       | Coq_true -> Coq_left
       | Coq_false -> Coq_right))
  in
  (match s with
   | Coq_inleft s0 -> { coq_Qnum = (Z.of_nat s0); coq_Qden = Coq_xH }
   | Coq_inright -> assert false (* absurd case *))

type coq_DReal = (coq_Q -> bool)

(** val coq_DRealQlim_rec : (coq_Q -> bool) -> nat -> nat -> coq_Q **)

let rec coq_DRealQlim_rec f n = function
| O -> assert false (* absurd case *)
| S p0 ->
  let b =
    f
      (coq_Qplus (lowerCutBelow f) { coq_Qnum = (Z.of_nat p0); coq_Qden =
        (Pos.of_nat (S n)) })
  in
  (match b with
   | Coq_true ->
     coq_Qplus (lowerCutBelow f) { coq_Qnum = (Z.of_nat p0); coq_Qden =
       (Pos.of_nat (S n)) }
   | Coq_false -> coq_DRealQlim_rec f n p0)

(** val coq_DRealAbstr : coq_CReal -> coq_DReal **)

let coq_DRealAbstr x =
  let h = fun q n ->
    let s =
      coq_Qlt_le_dec
        (coq_Qplus q
          (coq_Qpower { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden =
            Coq_xH } (Z.opp (Z.of_nat n)))) (x.seq (Z.opp (Z.of_nat n)))
    in
    (match s with
     | Coq_left -> Coq_right
     | Coq_right -> Coq_left)
  in
  (fun q ->
  match sig_forall_dec (h q) with
  | Coq_inleft _ -> Coq_true
  | Coq_inright -> Coq_false)

(** val coq_DRealQlim : coq_DReal -> nat -> coq_Q **)

let coq_DRealQlim x n =
  let s = lowerCutAbove x in
  let s0 = coq_Qarchimedean (coq_Qminus s (lowerCutBelow x)) in
  coq_DRealQlim_rec x n (mul (S n) (Pos.to_nat s0))

(** val coq_DRealQlimExp2 : coq_DReal -> nat -> coq_Q **)

let coq_DRealQlimExp2 x n =
  coq_DRealQlim x (pred (Nat.pow (S (S O)) n))

(** val coq_CReal_of_DReal_seq : coq_DReal -> coq_Z -> coq_Q **)

let coq_CReal_of_DReal_seq x n =
  coq_DRealQlimExp2 x (Z.to_nat (Z.opp n))

(** val coq_CReal_of_DReal_scale : coq_DReal -> coq_Z **)

let coq_CReal_of_DReal_scale x =
  coq_Qbound_lt_ZExp2
    (coq_Qplus (coq_Qabs (coq_CReal_of_DReal_seq x (Zneg Coq_xH)))
      { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden = Coq_xH })

(** val coq_DRealRepr : coq_DReal -> coq_CReal **)

let coq_DRealRepr x =
  { seq = (coq_CReal_of_DReal_seq x); scale = (coq_CReal_of_DReal_scale x) }
