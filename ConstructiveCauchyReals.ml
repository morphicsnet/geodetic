open BinInt
open BinNums
open CMorphisms
open CRelationClasses
open ConstructiveExtra
open Datatypes
open QArith_base
open QExtra
open Qreduction
open Specif

type __ = Obj.t
let __ = let rec f _ = Obj.repr f in Obj.repr f

type coq_CReal = { seq : (coq_Z -> coq_Q); scale : coq_Z }

type coq_CRealLt = coq_Z

type coq_CReal_appart = (coq_CRealLt, coq_CRealLt) sum

(** val coq_CRealLtEpsilon : coq_CReal -> coq_CReal -> coq_CRealLt **)

let coq_CRealLtEpsilon x y =
  constructive_indefinite_ground_description_Z (fun n ->
    coq_Qlt_le_dec
      (coq_Qmult { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden = Coq_xH }
        (coq_Qpower { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden = Coq_xH }
          n)) (coq_Qminus (y.seq n) (x.seq n)))

(** val coq_CRealLt_lpo_dec :
    coq_CReal -> coq_CReal -> (__ -> (nat -> sumbool) -> nat sumor) ->
    (coq_CRealLt, __) sum **)

let coq_CRealLt_lpo_dec x y lpo =
  let s =
    lpo __ (fun n ->
      let s =
        coq_Qlt_le_dec
          (coq_Qmult { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden = Coq_xH }
            (coq_Qpower { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden =
              Coq_xH } (coq_Z_inj_nat_rev n)))
          (coq_Qminus (y.seq (coq_Z_inj_nat_rev n))
            (x.seq (coq_Z_inj_nat_rev n)))
      in
      (match s with
       | Coq_left -> Coq_right
       | Coq_right -> Coq_left))
  in
  (match s with
   | Coq_inleft s0 -> Coq_inl (coq_Z_inj_nat_rev s0)
   | Coq_inright -> Coq_inr __)

(** val coq_CRealLt_above : coq_CReal -> coq_CReal -> coq_CRealLt -> coq_Z **)

let coq_CRealLt_above x y h =
  let s =
    coq_QarchimedeanExp2_Z
      (coq_Qinv
        (coq_Qminus (coq_Qminus (y.seq h) (x.seq h))
          (coq_Qmult { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden = Coq_xH }
            (coq_Qpower { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden =
              Coq_xH } h))))
  in
  Z.min (Z.sub (Z.opp s) (Zpos Coq_xH)) h

(** val coq_CRealLt_dec :
    coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> (coq_CRealLt,
    coq_CRealLt) sum **)

let coq_CRealLt_dec x y z h =
  let s =
    coq_QarchimedeanExp2_Z
      (coq_Qinv
        (coq_Qminus (coq_Qminus (y.seq h) (x.seq h))
          (coq_Qmult { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden = Coq_xH }
            (coq_Qpower { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden =
              Coq_xH } h))))
  in
  let s0 =
    coq_Qlt_le_dec
      (coq_Qmult { coq_Qnum = (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) }
        (coq_Qplus (y.seq h) (x.seq h)))
      (z.seq (Z.min h (Z.sub (Z.opp s) (Zpos (Coq_xO Coq_xH)))))
  in
  (match s0 with
   | Coq_left -> Coq_inl (Z.min h (Z.sub (Z.opp s) (Zpos (Coq_xO Coq_xH))))
   | Coq_right -> Coq_inr (Z.min h (Z.sub (Z.opp s) (Zpos (Coq_xO Coq_xH)))))

(** val linear_order_T :
    coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> (coq_CRealLt,
    coq_CRealLt) sum **)

let linear_order_T x y z =
  coq_CRealLt_dec x z y

(** val coq_CReal_le_lt_trans :
    coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt **)

let coq_CReal_le_lt_trans x y z hlt =
  let s = linear_order_T y x z hlt in
  (match s with
   | Coq_inl _ -> assert false (* absurd case *)
   | Coq_inr hxltz -> hxltz)

(** val coq_CReal_lt_le_trans :
    coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt **)

let coq_CReal_lt_le_trans x y z hlt =
  let s = linear_order_T x z y hlt in
  (match s with
   | Coq_inl hxltz -> hxltz
   | Coq_inr _ -> assert false (* absurd case *))

(** val coq_CReal_lt_trans :
    coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt ->
    coq_CRealLt **)

let coq_CReal_lt_trans x y z hxlty _ =
  coq_CReal_lt_le_trans x y z hxlty

(** val coq_CRealLt_morph :
    coq_CReal -> coq_CReal -> coq_CReal -> coq_CReal -> (coq_CRealLt,
    coq_CRealLt) iffT **)

let coq_CRealLt_morph x y x0 y0 =
  Coq_pair ((fun hxltx0 ->
    let s = coq_CRealLt_dec x x0 y hxltx0 in
    (match s with
     | Coq_inl _ -> assert false (* absurd case *)
     | Coq_inr c ->
       let s0 = coq_CRealLt_dec y x0 y0 c in
       (match s0 with
        | Coq_inl c0 -> c0
        | Coq_inr _ -> assert false (* absurd case *)))), (fun hylty0 ->
    let s = coq_CRealLt_dec y y0 x hylty0 in
    (match s with
     | Coq_inl _ -> assert false (* absurd case *)
     | Coq_inr c ->
       let s0 = coq_CRealLt_dec x y0 x0 c in
       (match s0 with
        | Coq_inl c0 -> c0
        | Coq_inr _ -> assert false (* absurd case *)))))

(** val inject_Q : coq_Q -> coq_CReal **)

let inject_Q q =
  { seq = (fun _ -> q); scale = (coq_Qbound_ltabs_ZExp2 q) }

(** val coq_CRealLt_0_1 : coq_CRealLt **)

let coq_CRealLt_0_1 =
  Zneg (Coq_xO Coq_xH)

(** val coq_CReal_plus_seq : coq_CReal -> coq_CReal -> coq_Z -> coq_Q **)

let coq_CReal_plus_seq x y n =
  coq_Qred
    (coq_Qplus (x.seq (Z.sub n (Zpos Coq_xH)))
      (y.seq (Z.sub n (Zpos Coq_xH))))

(** val coq_CReal_plus_scale : coq_CReal -> coq_CReal -> coq_Z **)

let coq_CReal_plus_scale x y =
  Z.add (Z.max x.scale y.scale) (Zpos Coq_xH)

(** val coq_CReal_plus : coq_CReal -> coq_CReal -> coq_CReal **)

let coq_CReal_plus x y =
  { seq = (coq_CReal_plus_seq x y); scale = (coq_CReal_plus_scale x y) }

(** val coq_CReal_opp_seq : coq_CReal -> coq_Z -> coq_Q **)

let coq_CReal_opp_seq x n =
  coq_Qopp (x.seq n)

(** val coq_CReal_opp_scale : coq_CReal -> coq_Z **)

let coq_CReal_opp_scale x =
  x.scale

(** val coq_CReal_opp : coq_CReal -> coq_CReal **)

let coq_CReal_opp x =
  { seq = (coq_CReal_opp_seq x); scale = (coq_CReal_opp_scale x) }

(** val coq_CReal_plus_lt_compat_l :
    coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt **)

let coq_CReal_plus_lt_compat_l _ =
  coq_CRealLt_above

(** val coq_CReal_plus_lt_reg_l :
    coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt **)

let coq_CReal_plus_lt_reg_l _ _ _ hlt =
  Z.sub hlt (Zpos Coq_xH)

(** val coq_CReal_plus_lt_reg_r :
    coq_CReal -> coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt **)

let coq_CReal_plus_lt_reg_r x y z hlt =
  coq_CReal_plus_lt_reg_l x y z
    (coq_Reflexive_partial_app_morphism (Obj.magic __)
      (subrelation_proper (Obj.magic __) (fun x0 x1 _ x2 x3 _ ->
        coq_CRealLt_morph x0 x1 x2 x3) Coq_tt
        (subrelation_respectful (Obj.magic __)
          (subrelation_respectful (Obj.magic __) (fun _ _ ->
            iffT_arrow_subrelation)))) (coq_CReal_plus x y) __
      (coq_CReal_plus z x) (coq_CReal_plus x z) __
      (subrelation_proper (Obj.magic __) (fun x0 x1 _ x2 x3 _ ->
        coq_CRealLt_morph x0 x1 x2 x3) Coq_tt
        (subrelation_respectful (Obj.magic __)
          (subrelation_respectful (Obj.magic __) (fun _ _ ->
            iffT_arrow_subrelation))) (coq_CReal_plus y x)
        (coq_CReal_plus x y) __ (coq_CReal_plus z x) (coq_CReal_plus z x) __
        hlt))

(** val inject_Q_lt : coq_Q -> coq_Q -> coq_CRealLt **)

let inject_Q_lt q r =
  let s = coq_QarchimedeanExp2_Z (coq_Qinv (coq_Qminus r q)) in
  Z.sub (Z.opp s) (Zpos Coq_xH)
