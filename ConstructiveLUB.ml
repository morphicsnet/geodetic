open BinInt
open BinNums
open BinPos
open ConstructiveEpsilon
open ConstructiveReals
open Datatypes
open QArith_base
open Specif

type __ = Obj.t
let __ = let rec f _ = Obj.repr f in Obj.repr f

type sig_forall_dec_T = __ -> (nat -> sumbool) -> nat sumor

type sig_not_dec_T = __ -> sumbool

(** val is_upper_bound_dec :
    coq_ConstructiveReals -> coq_CRcarrier -> sig_forall_dec_T ->
    sig_not_dec_T -> sumbool **)

let is_upper_bound_dec _ _ _ sig_not_dec =
  sig_not_dec __

(** val is_upper_bound_epsilon :
    coq_ConstructiveReals -> sig_forall_dec_T -> sig_not_dec_T -> nat **)

let is_upper_bound_epsilon r lpo sig_not_dec =
  constructive_indefinite_ground_description_nat (fun n ->
    is_upper_bound_dec r
      (r.coq_CR_of_Q { coq_Qnum = (Z.of_nat n); coq_Qden = Coq_xH }) lpo
      sig_not_dec)

(** val is_upper_bound_not_epsilon :
    coq_ConstructiveReals -> sig_forall_dec_T -> sig_not_dec_T -> nat **)

let is_upper_bound_not_epsilon r lpo sig_not_dec =
  constructive_indefinite_ground_description_nat (fun n ->
    let s =
      is_upper_bound_dec r
        (r.coq_CRopp
          (r.coq_CR_of_Q { coq_Qnum = (Z.of_nat n); coq_Qden = Coq_xH })) lpo
        sig_not_dec
    in
    (match s with
     | Coq_left -> Coq_right
     | Coq_right -> Coq_left))

type coq_DedekindDecCut = { coq_DDlow : coq_Q; coq_DDhigh : coq_Q;
                            coq_DDdec : (coq_Q -> sumbool) }

(** val coq_DDcut_limit_fix : coq_DedekindDecCut -> coq_Q -> nat -> coq_Q **)

let rec coq_DDcut_limit_fix upcut r = function
| O -> assert false (* absurd case *)
| S n0 ->
  let s =
    upcut.coq_DDdec
      (coq_Qplus upcut.coq_DDlow
        (coq_Qmult { coq_Qnum = (Z.of_nat n0); coq_Qden = Coq_xH } r))
  in
  (match s with
   | Coq_left -> coq_DDcut_limit_fix upcut r n0
   | Coq_right ->
     coq_Qplus upcut.coq_DDlow
       (coq_Qmult { coq_Qnum = (Z.of_nat (S n0)); coq_Qden = Coq_xH } r))

(** val coq_DDcut_limit : coq_DedekindDecCut -> coq_Q -> coq_Q **)

let coq_DDcut_limit upcut r =
  let s =
    coq_Qarchimedean
      (coq_Qdiv (coq_Qminus upcut.coq_DDhigh upcut.coq_DDlow) r)
  in
  coq_DDcut_limit_fix upcut r (Pos.to_nat s)

(** val glb_dec_Q :
    coq_ConstructiveReals -> coq_DedekindDecCut -> coq_CRcarrier **)

let glb_dec_Q r upcut =
  let h0 =
    r.coq_CR_complete (fun n ->
      r.coq_CR_of_Q
        (coq_DDcut_limit upcut { coq_Qnum = (Zpos Coq_xH); coq_Qden =
          (Pos.of_nat n) })) Pos.to_nat
  in
  let Coq_existT (l, _) = h0 in l

(** val is_upper_bound_glb :
    coq_ConstructiveReals -> sig_not_dec_T -> sig_forall_dec_T ->
    coq_CRcarrier **)

let is_upper_bound_glb r sig_not_dec lpo =
  let s = is_upper_bound_epsilon r lpo sig_not_dec in
  let s0 = is_upper_bound_not_epsilon r lpo sig_not_dec in
  let h = fun q -> is_upper_bound_dec r (r.coq_CR_of_Q q) lpo sig_not_dec in
  glb_dec_Q r { coq_DDlow = { coq_Qnum = (Z.opp (Z.of_nat s0)); coq_Qden =
    Coq_xH }; coq_DDhigh = { coq_Qnum = (Z.of_nat s); coq_Qden = Coq_xH };
    coq_DDdec = h }

(** val sig_lub :
    coq_ConstructiveReals -> sig_forall_dec_T -> sig_not_dec_T ->
    coq_CRcarrier **)

let sig_lub r sig_forall_dec sig_not_dec =
  is_upper_bound_glb r sig_not_dec sig_forall_dec

(** val coq_CR_sig_lub :
    coq_ConstructiveReals -> sig_forall_dec_T -> sig_not_dec_T ->
    coq_CRcarrier **)

let coq_CR_sig_lub =
  sig_lub
