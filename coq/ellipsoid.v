(*
   Universal Geodetic Kernel v0.1 — Coq bootstrap: ellipsoid and units
   This file defines strongly-typed units and basic ellipsoid definitions.
   P1.x will replace Admitted lemmas with Qed proofs.
*)

From Coq Require Import Reals.
From Coq Require Import Psatz.
Open Scope R_scope.

Module Units.

Record Degrees := { deg_val : R }.
Record Radians := { rad_val : R }.
Record Meters  := { m_val  : R }.

Definition deg2rad (d:Degrees) : Radians :=
  {| rad_val := (PI / 180)%R * d.(deg_val) |}.

Definition rad2deg (r:Radians) : Degrees :=
  {| deg_val := (180 / PI)%R * r.(rad_val) |}.

Definition meters_of (m:Meters) : R := m.(m_val).
Definition degrees_of (d:Degrees) : R := d.(deg_val).
Definition radians_of (r:Radians) : R := r.(rad_val).

End Units.

Module Ellipsoid.

Import Units.

Record Ellipsoid := {
  a : R;  (* semi-major axis (meters) *)
  f : R   (* flattening (unitless) *)
}.

Definition b (E:Ellipsoid) : R :=
  E.(a) * (1 - E.(f)).

Definition e2 (E:Ellipsoid) : R :=
  let f := E.(f) in f * (2 - f).

Definition ep2 (E:Ellipsoid) : R :=
  let e2' := e2 E in e2' / (1 - e2').

Definition valid (E:Ellipsoid) : Prop :=
  0 < E.(a) /\ 0 <= E.(f) < 1.

Definition sin_phi (phi:Radians) : R := sin (radians_of phi).
Definition cos_phi (phi:Radians) : R := cos (radians_of phi).

Definition prime_vertical (E:Ellipsoid) (phi:Radians) : R :=
  let e2' := e2 E in
  E.(a) / sqrt (1 - e2' * (sin_phi phi) * (sin_phi phi)).

Definition meridian_radius (E:Ellipsoid) (phi:Radians) : R :=
  let N := prime_vertical E phi in
  let e2' := e2 E in
  N * (1 - e2') / (1 - e2' * (sin_phi phi) * (sin_phi phi)).

(* Placeholder lemmas; to be proven in P1.x *)
Lemma e2_nonneg (E:Ellipsoid) :
  0 <= E.(f) -> E.(f) < 1 -> 0 <= e2 E < 1.
Proof.
  intros Hf0 Hf1.
  unfold e2.
  set (f0 := E.(f)) in *.
  change (0 <= f0 * (2 - f0) < 1).
  split.
  - (* non-negativity: f0 >= 0 and (2 - f0) >= 0.
       Since f0 < 1, we have 1 - f0 > 0, and 2 - f0 = (1 - f0) + 1 > 0. *)
    assert (Ht: 0 < 1 - f0) by nra.
    assert (Hpos: 0 <= 2 - f0) by (replace (2 - f0) with ((1 - f0) + 1) by nra; lra).
    apply Rmult_le_pos; [ exact Hf0 | exact Hpos ].
  - (* strict upper bound: e2 < 1 because 1 - e2 = (1 - f0)^2 > 0 for f0 < 1 *)
    assert (Ht: 0 < 1 - f0) by nra.
    assert (Hsq: 0 < (1 - f0) * (1 - f0)) by (apply Rmult_lt_0_compat; [ exact Ht | exact Ht ]).
    replace (1 - f0 * (2 - f0)) with ((1 - f0) * (1 - f0)) in Hsq by nra.
    nra.
Qed.

Lemma prime_vertical_pos (E:Ellipsoid) (phi:Radians) :
  valid E -> 0 <= phi.(rad_val) <= PI -> 0 < prime_vertical E phi.
Proof.
  intros Hvalid _.
  destruct Hvalid as [Ha [Hf0 Hf1]].
  unfold prime_vertical.
  remember (e2 E) as e eqn:Hee.
  pose proof (e2_nonneg E Hf0 Hf1) as He2.
  destruct He2 as [He2_ge0 He2_lt1].
  rewrite <- Hee in He2_ge0, He2_lt1.
  set (s := sin_phi phi).
  set (c := cos_phi phi).
  assert (Hc2_nonneg : 0 <= c * c) by apply Rle_0_sqr.
  assert (Hs2_le_1 : s * s <= 1).
  { (* s^2 <= 1 because s^2 + c^2 = 1 and c^2 >= 0 *)
    assert (Hiden : s * s + c * c = 1).
    { subst s c; unfold sin_phi, cos_phi; apply sin2_cos2. }
    assert (Hs2_le_sum : s * s <= s * s + c * c) by nra.
    rewrite Hiden in Hs2_le_sum; exact Hs2_le_sum.
  }
  assert (Hden_pos : 0 < 1 - e * (s * s)).
  { (* Since 0 <= s^2 <= 1 and 0 <= e < 1, we have e * s^2 <= e < 1, hence 0 < 1 - e * s^2. *)
    assert (Hmul_le0 : e * (s * s) <= e * 1) by
      (apply Rmult_le_compat_l; [exact He2_ge0 | exact Hs2_le_1]).
    assert (Hmul_le : e * (s * s) <= e) by
      (rewrite Rmult_1_r in Hmul_le0; exact Hmul_le0).
    assert (Hlt1 : e * (s * s) < 1) by
      (eapply Rle_lt_trans; [exact Hmul_le | exact He2_lt1]).
    nra.
  }
  (* a / sqrt(positive) is positive *)
  unfold Rdiv.
  apply Rmult_lt_0_compat.
  - exact Ha.
  - apply Rinv_0_lt_compat.
    (* sqrt(x) > 0 when x > 0. Normalize parentheses to match Hden_pos. *)
    replace (1 - e * s * s) with (1 - e * (s * s)) by nra.
    apply sqrt_lt_R0; exact Hden_pos.
Qed.

End Ellipsoid.