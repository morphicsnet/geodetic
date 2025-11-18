open BinNums
open ClassicalDedekindReals
open ConstructiveCauchyReals
open ConstructiveCauchyRealsMult
open ConstructiveRcomplete
open Datatypes
open QArith_base
open Specif

type __ = Obj.t
let __ = let rec f _ = Obj.repr f in Obj.repr f

module type RbaseSymbolsSig =
 sig
  type coq_R

  val coq_Rabst : coq_CReal -> coq_R

  val coq_Rrepr : coq_R -> coq_CReal

  val coq_R0 : coq_R

  val coq_R1 : coq_R

  val coq_Rplus : coq_R -> coq_R -> coq_R

  val coq_Rmult : coq_R -> coq_R -> coq_R

  val coq_Ropp : coq_R -> coq_R
 end

module RbaseSymbolsImpl =
 struct
  type coq_R = coq_DReal

  (** val coq_Rabst : coq_CReal -> coq_DReal **)

  let coq_Rabst =
    coq_DRealAbstr

  (** val coq_Rrepr : coq_DReal -> coq_CReal **)

  let coq_Rrepr =
    coq_DRealRepr

  (** val coq_Rquot1 : __ **)

  let coq_Rquot1 =
    __

  (** val coq_Rquot2 : __ **)

  let coq_Rquot2 =
    __

  (** val coq_R0 : coq_R **)

  let coq_R0 =
    coq_Rabst (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })

  (** val coq_R1 : coq_R **)

  let coq_R1 =
    coq_Rabst (inject_Q { coq_Qnum = (Zpos Coq_xH); coq_Qden = Coq_xH })

  (** val coq_Rplus : coq_R -> coq_R -> coq_R **)

  let coq_Rplus x y =
    coq_Rabst (coq_CReal_plus (coq_Rrepr x) (coq_Rrepr y))

  (** val coq_Rmult : coq_R -> coq_R -> coq_R **)

  let coq_Rmult x y =
    coq_Rabst (coq_CReal_mult (coq_Rrepr x) (coq_Rrepr y))

  (** val coq_Ropp : coq_R -> coq_R **)

  let coq_Ropp x =
    coq_Rabst (coq_CReal_opp (coq_Rrepr x))

  type coq_Rlt = __

  (** val coq_R0_def : __ **)

  let coq_R0_def =
    __

  (** val coq_R1_def : __ **)

  let coq_R1_def =
    __

  (** val coq_Rplus_def : __ **)

  let coq_Rplus_def =
    __

  (** val coq_Rmult_def : __ **)

  let coq_Rmult_def =
    __

  (** val coq_Ropp_def : __ **)

  let coq_Ropp_def =
    __

  (** val coq_Rlt_def : __ **)

  let coq_Rlt_def =
    __
 end

(** val coq_Rminus :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let coq_Rminus r1 r2 =
  RbaseSymbolsImpl.coq_Rplus r1 (RbaseSymbolsImpl.coq_Ropp r2)

(** val coq_IPR_2 : positive -> RbaseSymbolsImpl.coq_R **)

let rec coq_IPR_2 = function
| Coq_xI p0 ->
  RbaseSymbolsImpl.coq_Rmult
    (RbaseSymbolsImpl.coq_Rplus RbaseSymbolsImpl.coq_R1
      RbaseSymbolsImpl.coq_R1)
    (RbaseSymbolsImpl.coq_Rplus RbaseSymbolsImpl.coq_R1 (coq_IPR_2 p0))
| Coq_xO p0 ->
  RbaseSymbolsImpl.coq_Rmult
    (RbaseSymbolsImpl.coq_Rplus RbaseSymbolsImpl.coq_R1
      RbaseSymbolsImpl.coq_R1) (coq_IPR_2 p0)
| Coq_xH ->
  RbaseSymbolsImpl.coq_Rplus RbaseSymbolsImpl.coq_R1 RbaseSymbolsImpl.coq_R1

(** val coq_IPR : positive -> RbaseSymbolsImpl.coq_R **)

let coq_IPR = function
| Coq_xI p0 ->
  RbaseSymbolsImpl.coq_Rplus RbaseSymbolsImpl.coq_R1 (coq_IPR_2 p0)
| Coq_xO p0 -> coq_IPR_2 p0
| Coq_xH -> RbaseSymbolsImpl.coq_R1

(** val coq_IZR : coq_Z -> RbaseSymbolsImpl.coq_R **)

let coq_IZR = function
| Z0 -> RbaseSymbolsImpl.coq_R0
| Zpos n -> coq_IPR n
| Zneg n -> RbaseSymbolsImpl.coq_Ropp (coq_IPR n)

(** val total_order_T :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> sumbool sumor **)

let total_order_T r1 r2 =
  let s =
    coq_CRealLt_lpo_dec (RbaseSymbolsImpl.coq_Rrepr r1)
      (RbaseSymbolsImpl.coq_Rrepr r2) (fun _ -> sig_forall_dec)
  in
  (match s with
   | Coq_inl _ -> Coq_inleft Coq_left
   | Coq_inr _ ->
     let s0 =
       coq_CRealLt_lpo_dec (RbaseSymbolsImpl.coq_Rrepr r2)
         (RbaseSymbolsImpl.coq_Rrepr r1) (fun _ -> sig_forall_dec)
     in
     (match s0 with
      | Coq_inl _ -> Coq_inright
      | Coq_inr _ -> Coq_inleft Coq_right))

(** val coq_Req_appart_dec :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> sumbool **)

let coq_Req_appart_dec x y =
  let s = total_order_T x y in
  (match s with
   | Coq_inleft s0 ->
     (match s0 with
      | Coq_left -> Coq_right
      | Coq_right -> Coq_left)
   | Coq_inright -> Coq_right)

(** val coq_Rrepr_appart_0 : RbaseSymbolsImpl.coq_R -> coq_CReal_appart **)

let coq_Rrepr_appart_0 x =
  coq_CRealLtDisjunctEpsilon (RbaseSymbolsImpl.coq_Rrepr x)
    (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })
    (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })
    (RbaseSymbolsImpl.coq_Rrepr x)

module type RinvSig =
 sig
  val coq_Rinv : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R
 end

module RinvImpl =
 struct
  (** val coq_Rinv : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

  let coq_Rinv x =
    match coq_Req_appart_dec x RbaseSymbolsImpl.coq_R0 with
    | Coq_left -> RbaseSymbolsImpl.coq_R0
    | Coq_right ->
      RbaseSymbolsImpl.coq_Rabst
        (coq_CReal_inv (RbaseSymbolsImpl.coq_Rrepr x) (coq_Rrepr_appart_0 x))

  (** val coq_Rinv_def : __ **)

  let coq_Rinv_def =
    __
 end

(** val coq_Rdiv :
    RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let coq_Rdiv r1 r2 =
  RbaseSymbolsImpl.coq_Rmult r1 (RinvImpl.coq_Rinv r2)

(** val coq_Q2R : coq_Q -> RbaseSymbolsImpl.coq_R **)

let coq_Q2R x =
  RbaseSymbolsImpl.coq_Rmult (coq_IZR x.coq_Qnum)
    (RinvImpl.coq_Rinv (coq_IZR (Zpos x.coq_Qden)))
