open BinInt
open BinNums
open BinPos
open ConstructiveCauchyAbs
open ConstructiveCauchyReals
open ConstructiveCauchyRealsMult
open ConstructiveExtra
open ConstructiveReals
open Datatypes
open Nat0
open QArith_base
open QExtra
open Qabs
open Specif

let __ = let rec f _ = Obj.repr f in Obj.repr f

type seq_cv = positive -> nat

type coq_Un_cauchy_mod = positive -> nat

(** val coq_CReal_from_cauchy_cm : coq_Z -> positive **)

let coq_CReal_from_cauchy_cm = function
| Zneg p -> p
| _ -> Coq_xH

(** val coq_CReal_from_cauchy_seq :
    (nat -> coq_CReal) -> coq_Un_cauchy_mod -> coq_Z -> coq_Q **)

let coq_CReal_from_cauchy_seq xn xcau n =
  let p = coq_CReal_from_cauchy_cm n in
  (xn (xcau (Pos.mul (Coq_xO (Coq_xO Coq_xH)) (Pos.pow (Coq_xO Coq_xH) p)))).seq
    (Z.sub (Zneg p) (Zpos (Coq_xO Coq_xH)))

(** val coq_Rup_pos : coq_CReal -> (positive, coq_CRealLt) sigT **)

let coq_Rup_pos x =
  let s = coq_CRealArchimedean x in
  let Coq_existT (p, p0) = s in
  let Coq_pair (maj, _) = p0 in
  (match p with
   | Z0 ->
     Coq_existT (Coq_xH,
       (coq_CReal_lt_trans x (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })
         (inject_Q { coq_Qnum = (Zpos Coq_xH); coq_Qden = Coq_xH }) maj
         coq_CRealLt_0_1))
   | Zpos p1 -> Coq_existT (p1, maj)
   | Zneg p1 ->
     Coq_existT (Coq_xH,
       (coq_CReal_lt_trans x
         (inject_Q { coq_Qnum = (Zneg p1); coq_Qden = Coq_xH })
         (inject_Q { coq_Qnum = (Zpos Coq_xH); coq_Qden = Coq_xH }) maj
         (coq_CReal_lt_trans
           (inject_Q { coq_Qnum = (Zneg p1); coq_Qden = Coq_xH })
           (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })
           (inject_Q { coq_Qnum = (Zpos Coq_xH); coq_Qden = Coq_xH })
           (inject_Q_lt { coq_Qnum = (Zneg p1); coq_Qden = Coq_xH }
             { coq_Qnum = Z0; coq_Qden = Coq_xH }) coq_CRealLt_0_1))))

(** val coq_CReal_from_cauchy_scale :
    (nat -> coq_CReal) -> coq_Un_cauchy_mod -> coq_Z **)

let coq_CReal_from_cauchy_scale xn xcau =
  coq_Qbound_lt_ZExp2
    (coq_Qplus (coq_Qabs (coq_CReal_from_cauchy_seq xn xcau (Zneg Coq_xH)))
      { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden = Coq_xH })

(** val coq_CReal_from_cauchy :
    (nat -> coq_CReal) -> coq_Un_cauchy_mod -> coq_CReal **)

let coq_CReal_from_cauchy xn xcau =
  { seq = (coq_CReal_from_cauchy_seq xn xcau); scale =
    (coq_CReal_from_cauchy_scale xn xcau) }

(** val coq_Rcauchy_complete :
    (nat -> coq_CReal) -> coq_Un_cauchy_mod -> (coq_CReal, seq_cv) sigT **)

let coq_Rcauchy_complete xn cau =
  Coq_existT ((coq_CReal_from_cauchy xn cau), (fun p ->
    let h0 = cau (Pos.mul (Coq_xO Coq_xH) p) in
    let i' = coq_CReal_from_cauchy_cm (Z.sub (Zneg p) (Zpos Coq_xH)) in
    let s =
      cau (Pos.mul (Coq_xO (Coq_xO Coq_xH)) (Pos.pow (Coq_xO Coq_xH) i'))
    in
    max h0 s))

(** val coq_CRealLtIsLinear : (coq_CReal, coq_CRealLt) isLinearOrder **)

let coq_CRealLtIsLinear =
  Coq_pair ((Coq_pair (__, coq_CReal_lt_trans)), (fun x y z h ->
    coq_CRealLt_dec x z y h))

(** val coq_CRealComplete :
    (nat -> coq_CReal) -> (positive -> nat) -> (coq_CReal, positive -> nat)
    sigT **)

let coq_CRealComplete =
  coq_Rcauchy_complete

(** val sumbool_or_not_or : sumbool -> sumbool -> sumbool **)

let sumbool_or_not_or h1 h2 =
  match h1 with
  | Coq_left ->
    (match h2 with
     | Coq_left ->
       (match h1 with
        | Coq_left ->
          (match h2 with
           | Coq_left -> Coq_left
           | Coq_right -> assert false (* absurd case *))
        | Coq_right -> assert false (* absurd case *))
     | Coq_right ->
       (match h1 with
        | Coq_left ->
          (match h2 with
           | Coq_left -> assert false (* absurd case *)
           | Coq_right -> Coq_left)
        | Coq_right -> assert false (* absurd case *)))
  | Coq_right ->
    (match h2 with
     | Coq_left ->
       (match h1 with
        | Coq_left -> assert false (* absurd case *)
        | Coq_right ->
          (match h2 with
           | Coq_left -> Coq_left
           | Coq_right -> assert false (* absurd case *)))
     | Coq_right ->
       (match h1 with
        | Coq_left -> assert false (* absurd case *)
        | Coq_right ->
          (match h2 with
           | Coq_left -> assert false (* absurd case *)
           | Coq_right -> Coq_right)))

(** val coq_CRealLtDisjunctEpsilon :
    coq_CReal -> coq_CReal -> coq_CReal -> coq_CReal -> (coq_CRealLt,
    coq_CRealLt) sum **)

let coq_CRealLtDisjunctEpsilon a b c d =
  let h0 =
    constructive_indefinite_ground_description_Z (fun n ->
      sumbool_or_not_or
        (coq_Qlt_le_dec
          (coq_Qmult { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden = Coq_xH }
            (coq_Qpower { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden =
              Coq_xH } n)) (coq_Qminus (b.seq n) (a.seq n)))
        (coq_Qlt_le_dec
          (coq_Qmult { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden = Coq_xH }
            (coq_Qpower { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden =
              Coq_xH } n)) (coq_Qminus (d.seq n) (c.seq n))))
  in
  let s =
    coq_Qlt_le_dec
      (coq_Qmult { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden = Coq_xH }
        (coq_Qpower { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden = Coq_xH }
          h0)) (coq_Qminus (b.seq h0) (a.seq h0))
  in
  (match s with
   | Coq_left -> Coq_inl h0
   | Coq_right -> Coq_inr h0)

(** val coq_CRealConstructive : coq_ConstructiveReals **)

let coq_CRealConstructive =
  { coq_CRltLinear = (Obj.magic coq_CRealLtIsLinear); coq_CRltEpsilon =
    (Obj.magic (fun x x0 _ -> coq_CRealLtEpsilon x x0));
    coq_CRltDisjunctEpsilon =
    (Obj.magic (fun x x0 x1 x2 _ -> coq_CRealLtDisjunctEpsilon x x0 x1 x2));
    coq_CR_of_Q = (Obj.magic inject_Q); coq_CR_of_Q_lt =
    (Obj.magic (fun x x0 _ -> inject_Q_lt x x0)); coq_CRplus =
    (Obj.magic coq_CReal_plus); coq_CRopp = (Obj.magic coq_CReal_opp);
    coq_CRmult = (Obj.magic coq_CReal_mult); coq_CRzero_lt_one =
    (Obj.magic coq_CRealLt_0_1); coq_CRplus_lt_compat_l =
    (Obj.magic coq_CReal_plus_lt_compat_l); coq_CRplus_lt_reg_l =
    (Obj.magic coq_CReal_plus_lt_reg_l); coq_CRmult_lt_0_compat =
    (Obj.magic coq_CReal_mult_lt_0_compat); coq_CRinv =
    (Obj.magic coq_CReal_inv); coq_CRinv_0_lt_compat =
    (Obj.magic coq_CReal_inv_0_lt_compat); coq_CR_Q_dense =
    (Obj.magic coq_CRealQ_dense); coq_CR_archimedean =
    (Obj.magic coq_Rup_pos); coq_CRabs = (Obj.magic coq_CReal_abs);
    coq_CR_complete = (Obj.magic coq_CRealComplete) }
