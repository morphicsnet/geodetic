open BinInt
open BinNums
open CMorphisms
open ConstructiveCauchyReals
open Datatypes
open QArith_base
open Qround
open Specif

let __ = let rec f _ = Obj.repr f in Obj.repr f

(** val coq_CReal_mult_seq : coq_CReal -> coq_CReal -> coq_Z -> coq_Q **)

let coq_CReal_mult_seq x y n =
  coq_Qmult (x.seq (Z.sub (Z.sub n y.scale) (Zpos Coq_xH)))
    (y.seq (Z.sub (Z.sub n x.scale) (Zpos Coq_xH)))

(** val coq_CReal_mult_scale : coq_CReal -> coq_CReal -> coq_Z **)

let coq_CReal_mult_scale x y =
  Z.add x.scale y.scale

(** val coq_CReal_mult : coq_CReal -> coq_CReal -> coq_CReal **)

let coq_CReal_mult x y =
  { seq = (coq_CReal_mult_seq x y); scale = (coq_CReal_mult_scale x y) }

(** val coq_CReal_mult_lt_0_compat :
    coq_CReal -> coq_CReal -> coq_CRealLt -> coq_CRealLt -> coq_CRealLt **)

let coq_CReal_mult_lt_0_compat _ _ hx hy =
  Z.sub (Z.add hx hy) (Zpos Coq_xH)

(** val coq_CRealArchimedean :
    coq_CReal -> (coq_Z, (coq_CRealLt, coq_CRealLt) prod) sigT **)

let coq_CRealArchimedean x =
  let q =
    coq_Qplus (x.seq (Zneg (Coq_xI Coq_xH))) { coq_Qnum = (Zpos (Coq_xI
      Coq_xH)); coq_Qden = (Coq_xO Coq_xH) }
  in
  Coq_existT ((coq_Qfloor q), (Coq_pair ((Zneg (Coq_xI Coq_xH)), (Zneg
  (Coq_xI Coq_xH)))))

(** val coq_CRealLowerBound : coq_CReal -> coq_CRealLt -> coq_Z **)

let coq_CRealLowerBound _ xPos =
  xPos

(** val coq_CReal_inv_pos_cm : coq_CReal -> coq_CRealLt -> coq_Z -> coq_Z **)

let coq_CReal_inv_pos_cm x xPos n =
  Z.min (coq_CRealLowerBound x xPos)
    (Z.add n (Z.mul (Zpos (Coq_xO Coq_xH)) (coq_CRealLowerBound x xPos)))

(** val coq_CReal_inv_pos_seq : coq_CReal -> coq_CRealLt -> coq_Z -> coq_Q **)

let coq_CReal_inv_pos_seq x xPos n =
  coq_Qinv (x.seq (coq_CReal_inv_pos_cm x xPos n))

(** val coq_CReal_inv_pos_scale : coq_CReal -> coq_CRealLt -> coq_Z **)

let coq_CReal_inv_pos_scale x xPos =
  Z.opp (coq_CRealLowerBound x xPos)

(** val coq_CReal_inv_pos : coq_CReal -> coq_CRealLt -> coq_CReal **)

let coq_CReal_inv_pos x hxpos =
  { seq = (coq_CReal_inv_pos_seq x hxpos); scale =
    (coq_CReal_inv_pos_scale x hxpos) }

(** val coq_CReal_neg_lt_pos : coq_CReal -> coq_CRealLt -> coq_CRealLt **)

let coq_CReal_neg_lt_pos _ h =
  h

(** val coq_CReal_inv : coq_CReal -> coq_CReal_appart -> coq_CReal **)

let coq_CReal_inv x = function
| Coq_inl xNeg ->
  coq_CReal_opp
    (coq_CReal_inv_pos (coq_CReal_opp x) (coq_CReal_neg_lt_pos x xNeg))
| Coq_inr xPos -> coq_CReal_inv_pos x xPos

(** val coq_CReal_inv_0_lt_compat :
    coq_CReal -> coq_CReal_appart -> coq_CRealLt -> coq_CRealLt **)

let coq_CReal_inv_0_lt_compat r hrnz _ =
  match hrnz with
  | Coq_inl _ -> assert false (* absurd case *)
  | Coq_inr _ -> Z.sub (Z.opp r.scale) (Zpos Coq_xH)

(** val coq_CRealQ_dense :
    coq_CReal -> coq_CReal -> coq_CRealLt -> (coq_Q, (coq_CRealLt,
    coq_CRealLt) prod) sigT **)

let coq_CRealQ_dense a b h =
  Coq_existT
    ((coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum = (Zpos Coq_xH);
       coq_Qden = (Coq_xO Coq_xH) }), (Coq_pair
    ((coq_CReal_le_lt_trans a
       (inject_Q
         (coq_Qplus (a.seq h)
           (coq_Qpower { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden =
             Coq_xH } h)))
       (inject_Q
         (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum = (Zpos
           Coq_xH); coq_Qden = (Coq_xO Coq_xH) }))
       (inject_Q_lt
         (coq_Qplus (a.seq h)
           (coq_Qpower { coq_Qnum = (Zpos (Coq_xO Coq_xH)); coq_Qden =
             Coq_xH } h))
         (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum = (Zpos
           Coq_xH); coq_Qden = (Coq_xO Coq_xH) }))),
    (coq_CReal_plus_lt_reg_l (coq_CReal_opp b)
      (inject_Q
        (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum = (Zpos
          Coq_xH); coq_Qden = (Coq_xO Coq_xH) })) b
      (coq_Reflexive_partial_app_morphism (Obj.magic __)
        (subrelation_proper (Obj.magic __) (fun x x0 _ x1 x2 _ ->
          coq_CRealLt_morph x x0 x1 x2) Coq_tt
          (subrelation_respectful (Obj.magic __)
            (subrelation_respectful (Obj.magic __)
              (flip2 (fun _ _ -> iffT_flip_arrow_subrelation)))))
        (coq_CReal_plus (coq_CReal_opp b)
          (inject_Q
            (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum = (Zpos
              Coq_xH); coq_Qden = (Coq_xO Coq_xH) }))) __
        (coq_CReal_plus (coq_CReal_opp b) b)
        (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH }) __
        (coq_CReal_plus_lt_reg_r
          (coq_CReal_opp
            (inject_Q
              (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum = (Zpos
                Coq_xH); coq_Qden = (Coq_xO Coq_xH) })))
          (coq_CReal_plus (coq_CReal_opp b)
            (inject_Q
              (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum = (Zpos
                Coq_xH); coq_Qden = (Coq_xO Coq_xH) })))
          (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })
          (subrelation_proper (Obj.magic __) (fun x x0 _ x1 x2 _ ->
            coq_CRealLt_morph x x0 x1 x2) Coq_tt
            (subrelation_respectful (Obj.magic __)
              (subrelation_respectful (Obj.magic __)
                (flip2 (fun _ _ -> iffT_flip_arrow_subrelation))))
            (coq_CReal_plus
              (coq_CReal_plus (coq_CReal_opp b)
                (inject_Q
                  (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum =
                    (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) })))
              (coq_CReal_opp
                (inject_Q
                  (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum =
                    (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) }))))
            (coq_CReal_plus (coq_CReal_opp b)
              (coq_CReal_plus
                (inject_Q
                  (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum =
                    (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) }))
                (coq_CReal_opp
                  (inject_Q
                    (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum =
                      (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) }))))) __
            (coq_CReal_plus (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })
              (coq_CReal_opp
                (inject_Q
                  (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum =
                    (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) }))))
            (coq_CReal_plus (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })
              (coq_CReal_opp
                (inject_Q
                  (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum =
                    (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) })))) __
            (subrelation_proper (Obj.magic __) (fun x x0 _ x1 x2 _ ->
              coq_CRealLt_morph x x0 x1 x2) Coq_tt
              (subrelation_respectful (Obj.magic __)
                (subrelation_respectful (Obj.magic __)
                  (flip2 (fun _ _ -> iffT_flip_arrow_subrelation))))
              (coq_CReal_plus (coq_CReal_opp b)
                (coq_CReal_plus
                  (inject_Q
                    (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum =
                      (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) }))
                  (coq_CReal_opp
                    (inject_Q
                      (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum =
                        (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) })))))
              (coq_CReal_plus (coq_CReal_opp b)
                (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })) __
              (coq_CReal_plus (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })
                (coq_CReal_opp
                  (inject_Q
                    (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum =
                      (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) }))))
              (coq_CReal_plus (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })
                (coq_CReal_opp
                  (inject_Q
                    (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum =
                      (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) })))) __
              (subrelation_proper (Obj.magic __) (fun x x0 _ x1 x2 _ ->
                coq_CRealLt_morph x x0 x1 x2) Coq_tt
                (subrelation_respectful (Obj.magic __)
                  (subrelation_respectful (Obj.magic __)
                    (flip2 (fun _ _ -> iffT_flip_arrow_subrelation))))
                (coq_CReal_plus (coq_CReal_opp b)
                  (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH }))
                (coq_CReal_opp b) __
                (coq_CReal_plus
                  (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })
                  (coq_CReal_opp
                    (inject_Q
                      (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum =
                        (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) }))))
                (coq_CReal_plus
                  (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })
                  (coq_CReal_opp
                    (inject_Q
                      (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum =
                        (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) })))) __
                (coq_Reflexive_partial_app_morphism (Obj.magic __)
                  (subrelation_proper (Obj.magic __) (fun x x0 _ x1 x2 _ ->
                    coq_CRealLt_morph x x0 x1 x2) Coq_tt
                    (subrelation_respectful (Obj.magic __)
                      (subrelation_respectful (Obj.magic __)
                        (flip2 (fun _ _ -> iffT_flip_arrow_subrelation)))))
                  (coq_CReal_opp b) __
                  (coq_CReal_plus
                    (inject_Q { coq_Qnum = Z0; coq_Qden = Coq_xH })
                    (coq_CReal_opp
                      (inject_Q
                        (coq_Qmult (coq_Qplus (a.seq h) (b.seq h))
                          { coq_Qnum = (Zpos Coq_xH); coq_Qden = (Coq_xO
                          Coq_xH) }))))
                  (coq_CReal_opp
                    (inject_Q
                      (coq_Qmult (coq_Qplus (a.seq h) (b.seq h)) { coq_Qnum =
                        (Zpos Coq_xH); coq_Qden = (Coq_xO Coq_xH) }))) __
                  (coq_Reflexive_partial_app_morphism (Obj.magic __)
                    (subrelation_proper (Obj.magic __) (fun x x0 _ x1 x2 _ ->
                      coq_CRealLt_morph x x0 x1 x2) Coq_tt
                      (subrelation_respectful (Obj.magic __)
                        (subrelation_respectful (Obj.magic __)
                          (flip2 (fun _ _ -> iffT_flip_arrow_subrelation)))))
                    (coq_CReal_opp b) __
                    (coq_CReal_opp
                      (inject_Q
                        (coq_Qmult (coq_Qplus (a.seq h) (b.seq h))
                          { coq_Qnum = (Zpos Coq_xH); coq_Qden = (Coq_xO
                          Coq_xH) })))
                    (inject_Q
                      (coq_Qopp
                        (coq_Qmult (coq_Qplus (a.seq h) (b.seq h))
                          { coq_Qnum = (Zpos Coq_xH); coq_Qden = (Coq_xO
                          Coq_xH) }))) __
                    (coq_CReal_le_lt_trans (coq_CReal_opp b)
                      (inject_Q
                        (coq_Qplus ((coq_CReal_opp b).seq h)
                          (coq_Qpower { coq_Qnum = (Zpos (Coq_xO Coq_xH));
                            coq_Qden = Coq_xH } h)))
                      (inject_Q
                        (coq_Qopp
                          (coq_Qmult (coq_Qplus (a.seq h) (b.seq h))
                            { coq_Qnum = (Zpos Coq_xH); coq_Qden = (Coq_xO
                            Coq_xH) })))
                      (inject_Q_lt
                        (coq_Qplus ((coq_CReal_opp b).seq h)
                          (coq_Qpower { coq_Qnum = (Zpos (Coq_xO Coq_xH));
                            coq_Qden = Coq_xH } h))
                        (coq_Qopp
                          (coq_Qmult (coq_Qplus (a.seq h) (b.seq h))
                            { coq_Qnum = (Zpos Coq_xH); coq_Qden = (Coq_xO
                            Coq_xH) })))))))))))))))
