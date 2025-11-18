open CRelationClasses
open Datatypes
open Init

type ('a, 'r) coq_Proper = 'r

type ('a, 'r) coq_ProperProxy = 'r

type ('a, 'b, 'r, 'x) respectful = 'a -> 'a -> 'r -> 'x

val subrelation_respectful :
  ('a1, 'a2, 'a3) subrelation -> ('a4, 'a5, 'a6) subrelation -> ('a1 -> 'a4,
  ('a1, 'a4, 'a3, 'a5) respectful, ('a1, 'a4, 'a2, 'a6) respectful)
  subrelation

val subrelation_proper :
  'a1 -> ('a1, 'a2) coq_Proper -> 'a1 crelation coq_Unconvertible -> ('a1,
  'a2, 'a3) subrelation -> ('a1, 'a3) coq_Proper

val iffT_arrow_subrelation : ('a1, 'a2) iffT -> ('a1, 'a2) arrow

val iffT_flip_arrow_subrelation : ('a1, 'a2) iffT -> ('a2, 'a1) arrow

val coq_Reflexive_partial_app_morphism :
  ('a1 -> 'a2) -> ('a1 -> 'a2, ('a1, 'a2, 'a3, 'a4) respectful) coq_Proper ->
  'a1 -> ('a1, 'a3) coq_ProperProxy -> ('a2, 'a4) coq_Proper

val flip2 : ('a1, 'a2, 'a3) subrelation -> ('a1, 'a2, 'a3) subrelation
