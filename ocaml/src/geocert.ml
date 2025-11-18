(*
  Universal Geodetic Kernel — certificate epsilon exposure
  Placeholder value routed through OCaml; replaceable by Coq extraction without ABI changes.
*)

(* Note: Coq extraction exposes `epsilon_default_m` (see coq/extraction.v: Definition).
   Wire it here in a future pass by initializing from the extracted module instead of 0.25. *)
let certificate_max_error_m = ref 0.25
let get_max_error_m () = !certificate_max_error_m

let () =
  Callback.register "geocert_get_max_error_m" get_max_error_m