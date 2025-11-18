open BinNums
open Rdefinitions
open Rsqrt_def
open Rtrigo_def

(** val coq_PI_2_aux : RbaseSymbolsImpl.coq_R **)

let coq_PI_2_aux =
  coq_IVT (fun z -> RbaseSymbolsImpl.coq_Ropp (cos z))
    (coq_Rdiv (coq_IZR (Zpos (Coq_xI (Coq_xI Coq_xH))))
      (coq_IZR (Zpos (Coq_xO (Coq_xO (Coq_xO Coq_xH))))))
    (coq_Rdiv (coq_IZR (Zpos (Coq_xI (Coq_xI Coq_xH))))
      (coq_IZR (Zpos (Coq_xO (Coq_xO Coq_xH)))))

(** val coq_PI2 : RbaseSymbolsImpl.coq_R **)

let coq_PI2 =
  coq_PI_2_aux

(** val coq_PI : RbaseSymbolsImpl.coq_R **)

let coq_PI =
  RbaseSymbolsImpl.coq_Rmult (coq_IZR (Zpos (Coq_xO Coq_xH))) coq_PI2

(** val tan : RbaseSymbolsImpl.coq_R -> RbaseSymbolsImpl.coq_R **)

let tan x =
  coq_Rdiv (sin x) (cos x)
