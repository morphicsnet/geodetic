open BinNums

(** val pow_pos : ('a1 -> 'a1 -> 'a1) -> 'a1 -> positive -> 'a1 **)

let rec pow_pos rmul x = function
| Coq_xI i0 -> let p = pow_pos rmul x i0 in rmul x (rmul p p)
| Coq_xO i0 -> let p = pow_pos rmul x i0 in rmul p p
| Coq_xH -> x
