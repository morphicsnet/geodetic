(* Universal Geodetic Kernel v0.1 — Coq bootstrap: extraction (scaffolding)
   This module configures extraction to OCaml for the geodetic kernel theories.
   It references definitions introduced in:
     - ellipsoid.v
     - ecef_geodetic.v
     - helmert.v

   Notes:
   - Formalization and computational content will be refined in P1.x.
   - Numeric mappings (e.g., R to OCaml float) and blacklists can be tuned later.
*)

From Coq Require Import Extraction.
From Coq Require Import Reals.
Open Scope R_scope.
Extraction Language OCaml.

(* Import bootstrap theories (same directory). *)
Require Import ellipsoid.
Require Import ecef_geodetic.
Require Import helmert.

(* Default meter-level epsilon that can be wired into OCaml via extraction if desired. *)
Definition epsilon_default_m : R := 0.25.

(* Basic blacklist examples (can be expanded as the project grows). *)
Extraction Blacklist String List Nat.

(* Directives to produce OCaml code for the key modules and constants. *)
Separate Extraction
  Units
  Ellipsoid
  ECEF
  Helmert
  epsilon_default_m.