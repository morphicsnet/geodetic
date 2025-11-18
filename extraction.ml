open BinNums
open QArith_base
open Rdefinitions

(** val epsilon_default_m : RbaseSymbolsImpl.coq_R **)

let epsilon_default_m =
  coq_Q2R { coq_Qnum = (Zpos (Coq_xI (Coq_xO (Coq_xO (Coq_xI Coq_xH)))));
    coq_Qden = (Coq_xO (Coq_xO (Coq_xI (Coq_xO (Coq_xO (Coq_xI Coq_xH)))))) }
