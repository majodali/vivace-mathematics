(* What could be done next, for the whole statement or for one part of it that was
   picked. These are only guesses at what is useful: each is then tried, and is shown
   with what came of it (web/engine.ml). *)

open Expr

let rec part e = function
  | [] -> Some e
  | i :: r -> (match e with
      | Apply ("real", [ e ]) -> part e (i :: r)
      | Apply (_, args) when i >= 0 && i < List.length args -> part (List.nth args i) r
      | _ -> None)

(* How the part stands in its side: as a term that is added or taken away, as a factor
   of the whole side, or under a fraction line. *)
type place = Term of bool | Factor | Under | Inside

let rec place side path =
  match side, path with
  | _, [] -> Term true
  | Apply ("add", _), _ :: r -> under_sum true side path r
  | Apply ("subtract", _), i :: r -> under_sum (i = 0) side path r
  | Apply ("negate", _), _ :: r -> under_sum false side path r
  | _ -> factor side path
and under_sum plus side path r =
  match place (Option.get (part side [ List.hd path ])) r with
  | Term p -> Term (p = plus)
  | Under -> Under
  | Factor | Inside -> Inside
and factor side path =
  match side, path with
  | _, [] -> Factor
  | Apply ("multiply", _), i :: r -> factor (Option.get (part side [ i ])) r
  | Apply ("divide", _), 0 :: r -> factor (Option.get (part side [ 0 ])) r
  | Apply ("divide", _), [ 1 ] -> Under
  | _ -> Inside

let is_root = function Apply ("sqrt", _) -> true | _ -> false
let is_square = function Apply ("power", [ _; Whole n ]) -> n mod 2 = 0 | _ -> false
let zero = function Apply ("real", [ Whole 0 ]) -> true | _ -> false

(* Where a root equals something else, the split that lets both sides be squared freely. *)
let sign_of_line x facts = function
  | Apply ("equal", [ l; r ]) when (is_root l && mentions x l) || (is_root r && mentions x r) ->
      let c = at_most (real 0) (if is_root l && mentions x l then r else l) in
      if Check.follows facts c || Check.fails facts c || Check.not_shown facts c <> None then [] else [ Operation.Split c ]
  | _ -> []

(* [pick] is which of the alternatives, from 0, and the place in it. *)
let offers (s : Session.t) pick : Operation.t list =
  match Session.open_case s.root with
  | None -> []
  | Some case ->
      let _, now = Session.current case in
      let x = s.x and all = options now in
      let is_open a = Check.value_of x a = None in
      match pick with
      | None ->
          (* with the unknown on both sides, as in x^2 = x + a, a root leads round in a circle *)
          let round = List.exists (function
              | Apply ("equal", [ l; r ]) -> mentions x l && mentions x r && (is_square l || is_square r) | _ -> false) (List.filter is_open all) in
          let general = Operation.[ Solve; Factors_to_0 ] @ (if round then [] else [ Operation.Take_roots ]) in
          let rooted = List.exists (fun a -> List.exists (fun o -> match o with Apply ("sqrt", [ u ]) -> mentions x u | _ -> false)
              (match a with Apply ("equal", [ l; r ]) -> [ l; r ] | _ -> [])) (List.filter is_open all) in
          general
          @ List.concat_map (sign_of_line x case.facts) (List.filter is_open all)
          @ (if rooted then [ Operation.Square ] else [])
          @ Operation.[ Clear_fractions; Collect; Factor; Complete_the_square; Expand ]
          @ (if round then [ Operation.Take_roots ] else []) @ [ Operation.Swap ]
      | Some (k, path) -> (
          match List.nth_opt all k with
          | Some (Apply ("equal", [ l; r ]) as a) when path <> [] && List.hd path < 2 ->
              let side = if List.hd path = 0 then l else r in
              let inside = List.tl path in
              let several = List.length (List.filter is_open all) > 1 in
              (* in every equation at once, or in this one alone *)
              let on op = if List.length all = 1 then [ op ] else if several then [ op; Operation.On (k + 1, op) ] else [ Operation.On (k + 1, op) ] in
              (match part side inside with
               | None -> []
               | Some e ->
                   let given = names e <> [] && not (mentions x e) in
                   let whole = inside = [] in
                   (match place side inside with
                    | _ when zero e -> []
                    | Term true -> on (Subtract e) @ (if whole then on (Divide e) else [])
                    | Term false -> on (Add e)
                    | Factor -> on (Divide e)
                    | Under -> on (Multiply e)
                    | Inside -> [])
                   @ (if whole && is_square e then on Operation.Take_roots else [])
                   @ (if whole && is_root e then sign_of_line x case.facts a @ on Operation.Square else [])
                   @ (match e with
                      | Name n -> (match List.assoc_opt n (Signs.values case.facts) with Some v -> [ Operation.Use (equal e v) ] | None -> [])
                      | _ -> [])
                   @ (if given then Operation.[ Split (equal e (real 0)); Split (at_most (real 0) e) ] else [])
                   @ (if whole then on Operation.Swap else []))
          | _ -> [])
