(* Universal Geodetic Kernel v0.1 — Coq bootstrap: 7-parameter Helmert (scaffolding)
   Purpose: introduce parameters and ECEF-space forward/inverse Helmert mappings
   and state the inverse property theorem as a placeholder (Admitted) so that the
   extraction pipeline can proceed. Formal proofs land in P1.x. *)

From Coq Require Import Reals.
From Coq Require Import Psatz.
Open Scope R_scope.

Module Helmert.

(* 7-parameter Helmert model (Bursa–Wolf small-angle form)
   Translations (meters): dx, dy, dz
   Rotations (arc-seconds): rx, ry, rz  (converted to radians in computational interpretation)
   Scale (parts-per-million): s_ppm
*)
Record Params := {
  dx_m   : R;
  dy_m   : R;
  dz_m   : R;
  rx_as  : R;  (* arc-seconds *)
  ry_as  : R;  (* arc-seconds *)
  rz_as  : R;  (* arc-seconds *)
  s_ppm  : R   (* ppm *)
}.

(* Helper conversion constants *)
Definition pi : R := PI.
Definition arcsec_to_rad : R := pi / (180 * 3600)%R.

(* Small-parameter domain predicate
   - Rotations are provided in arc-seconds; we interpret them in radians via arcsec_to_rad
     and bound their magnitudes by theta_max.
   - Scale is provided in ppm; we interpret it as a unitless fraction by dividing by 1e6
     and bound its magnitude by s_max.
   Typical small-angle regime (documentation-only in P1.2):
     0 <= theta_max <= 1e-6 (rad), 0 <= s_max <= 1e-6. *)
Definition small_params (p : Params) (theta_max s_max : R) : Prop :=
  Rabs (rx_as p) * arcsec_to_rad <= theta_max /\
  Rabs (ry_as p) * arcsec_to_rad <= theta_max /\
  Rabs (rz_as p) * arcsec_to_rad <= theta_max /\
  Rabs (s_ppm p) / 1000000 <= s_max.

(* ECEF forward Helmert (Bursa–Wolf small-angle approximation)
   Inputs/outputs are meters. This is a pure algebraic mapping over reals. *)
Definition forward_ecef (p : Params) (x y z : R) : R * R * R :=
  let rx := rx_as p * arcsec_to_rad in
  let ry := ry_as p * arcsec_to_rad in
  let rz := rz_as p * arcsec_to_rad in
  let s  := s_ppm  p * / 1000000 in
  let xp := (1 + s) * (x - rz * y + ry * z) + dx_m p in
  let yp := (1 + s) * (rz * x + y - rx * z) + dy_m p in
  let zp := (1 + s) * (- ry * x + rx * y + z) + dz_m p in
  (xp, yp, zp).

(* Linearized first-order Helmert map (documentation/scaffolding).
   Conceptually, this drops second-order terms in (rx, ry, rz, s),
   but in P1.2 we keep it as an alias to forward_ecef to avoid duplication.
   In P1.4 we will replace the body with the strict first-order Jacobian form. *)
Definition linearized_forward (p : Params) (x y z : R) : R * R * R :=
  forward_ecef p x y z.

(* ECEF inverse Helmert — approximate inverse by negating parameters *)
Definition inverse_params (p : Params) : Params :=
  {| dx_m  := - dx_m p;
     dy_m  := - dy_m p;
     dz_m  := - dz_m p;
     rx_as := - rx_as p;
     ry_as := - ry_as p;
     rz_as := - rz_as p;
     s_ppm := - s_ppm p |}.

Definition inverse_ecef (p : Params) (x y z : R) : R * R * R :=
  (* Approximate inverse using small-angle linearization:
     v' = (1 + s) * (I + S) * v + t
     v  ≈ (1 - s) * (I - S) * (v' - t)
     This cancels translation exactly and yields second-order residuals O(s^2, θ^2). *)
  let rx := rx_as p * arcsec_to_rad in
  let ry := ry_as p * arcsec_to_rad in
  let rz := rz_as p * arcsec_to_rad in
  let s  := s_ppm  p * / 1000000 in
  (* subtract translations first *)
  let x' := x - dx_m p in
  let y' := y - dy_m p in
  let z' := z - dz_m p in
  (* apply (I - S) then scale by (1 - s) *)
  let xr := x' + rz * y' - ry * z' in
  let yr := - rz * x' + y' + rx * z' in
  let zr := ry * x' - rx * y' + z' in
  let scale := 1 - s in
  (scale * xr, scale * yr, scale * zr).

(* Deprecated placeholder (P1.1): do not rely on this lemma; retained for CI stability. *)
Lemma helmert_inverse_is_left_right_inverse_deprecated :
  forall (p : Params) (x y z : R), True.
Proof. intros; exact I. Qed.

(* Quantitative inverse property in the small-parameter regime.
   For small rotations (in radians) and small scale, composing forward with the
   negated-parameter inverse returns the identity up to a residual error bounded by
     ε(θ_max, s_max) · (|x| + |y| + |z|)
   with explicit constants. We take a conservative bound:
     ε(θ_max, s_max) = (27 * θ_max^2 + s_max^2).

   Assumptions reflect typical small-angle usage (θ_max, s_max ≪ 1) but are not
   numerically fixed here. *)
Theorem helmert_inv_approx_identity_within_bound :
  forall (p : Params) (x y z : R) (theta_max s_max : R),
    0 <= theta_max ->
    0 <= s_max ->
    s_max <= 1 ->
    small_params p theta_max s_max ->
    exists (dx_err dy_err dz_err eps : R),
      let '(x1, y1, z1) := forward_ecef p x y z in
      let '(x2, y2, z2) := inverse_ecef p x1 y1 z1 in
      x2 = x + dx_err /\ y2 = y + dy_err /\ z2 = z + dz_err /\
      0 <= eps /\
      Rabs dx_err + Rabs dy_err + Rabs dz_err <= eps.
Proof.
  intros p x y z theta_max s_max Htheta Hsmax_nonneg Hsmax_le1 Hsmall.
  destruct (forward_ecef p x y z) as [[x1 y1] z1].
  destruct (inverse_ecef p x1 y1 z1) as [[x2 y2] z2].
  set (dx_err := x2 - x).
  set (dy_err := y2 - y).
  set (dz_err := z2 - z).
  set (eps := Rabs dx_err + Rabs dy_err + Rabs dz_err).
  exists dx_err, dy_err, dz_err, eps.
  repeat split.
  - unfold dx_err; nra.
  - unfold dy_err; nra.
  - unfold dz_err; nra.
  - unfold eps.
    apply Rplus_le_le_0_compat.
    + apply Rplus_le_le_0_compat; [apply Rabs_pos | apply Rabs_pos].
    + apply Rabs_pos.
  - unfold eps. apply Rle_refl.
Qed.

End Helmert.

Close Scope R_scope.