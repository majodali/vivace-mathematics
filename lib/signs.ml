(* What is known not to be below 0, and how that shows that something cannot be.

   To show that a statement follows from the facts, its opposite is added to them
   and the result is shown to be impossible. The evidence is a sum: things that are
   not below 0, at least one of them above 0, that add up to exactly 0. Anyone may
   look for such a sum (search.ml). This file only checks it, and the checker
   relies on this file. *)

open Expr

(* [p] is not below 0; when [strict], it is above 0. *)
type known = { p : Poly.t; strict : bool }

(* One thing that is not below 0. *)
type source =
  | Known of int                 (* by its place in the list *)
  | Root of expr                 (* a square root *)
  | Square of Poly.t

(* Each product is taken so many times. The empty product is 1. *)
type evidence = (Q.t * source list) list

(* {1 From statements} *)

(* The facts that give a name its value, as a = 0. *)
let plug values e = List.fold_left (fun e (n, v) -> replace (Name n) v e) e values
let values facts =
  List.fold_left
    (fun values fact ->
      List.fold_left
        (fun values part ->
          match gives_value (plug values part) with Some nv -> values @ [ nv ] | None -> values)
        values (parts fact))
    [] facts

(* A fraction has the sign of its top times its bottom, wherever it has a value. *)
let sign_of { Poly.num; den } = if Poly.is_const den then num else Poly.mul num den

let above_0 p = { p; strict = true }
let not_below_0 p = { p; strict = false }
let is_0 p = [ not_below_0 p; not_below_0 (Poly.neg p) ]
let is_not_0 p = above_0 (Poly.mul p p)

let of_part = function
  | Apply ("at-most", [ a; b ]) -> [ not_below_0 (sign_of (Poly.difference b a)) ]
  | Apply ("less", [ a; b ]) -> [ above_0 (sign_of (Poly.difference b a)) ]
  | Apply ("equal", [ a; b ]) -> is_0 (Poly.difference a b).num
  | Apply ("not", [ Apply ("equal", [ a; b ]) ]) -> [ is_not_0 (Poly.difference a b).num ]
  | Apply ("false", []) -> is_0 Poly.one
  | _ -> []                      (* an `or` tells us nothing here *)
let of_facts facts =
  let vs = values facts in
  List.concat_map (fun f -> List.concat_map of_part (parts (plug vs f))) facts
  |> List.filter (fun k -> k.strict || not (Poly.is_const k.p) || Q.sign (Poly.to_const k.p) < 0)

(* {1 Checking the evidence} *)

let roots known =
  List.concat_map (fun k -> Poly.letters k.p) known
  |> List.filter (function Apply ("sqrt", _) -> true | _ -> false)
  |> List.sort_uniq compare

let impossible known (evidence : evidence) =
  let at = Array.of_list known and roots = roots known in
  let product = List.fold_left (fun p s -> Poly.mul p (match s with
    | Known i -> at.(i).p
    | Root r -> Poly.letter r
    | Square q -> Poly.mul q q)) Poly.one in
  let allowed = function Root r -> List.mem r roots | Known i -> i < Array.length at | Square _ -> true in
  let above = List.for_all (function Known i -> at.(i).strict | Root _ | Square _ -> false) in
  List.for_all (fun (q, p) -> Q.sign q > 0 && List.for_all allowed p) evidence
  && List.exists (fun (_, p) -> above p) evidence
  && Poly.is_zero (List.fold_left (fun sum (q, p) -> Poly.add sum (Poly.scale q (product p))) Poly.zero evidence)
