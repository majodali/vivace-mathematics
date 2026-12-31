(* The checker. "Proved" means that this file, with the ones it relies on (q.ml,
   expr.ml, poly.ml, signs.ml), confirmed it. How a step was found is of no
   interest here. *)

open Expr
open Problem

exception Wrong of string
let wrong fmt = Printf.ksprintf (fun s -> raise (Wrong s)) fmt

(* {1 What follows from the facts} *)

(* The most work spent on one question. *)
let budget = 200_000

(* The same is often asked again, so answers are kept, with the work they took. That is
   counted again each time, so that an answer never depends on what was asked before. *)
module Asked = Hashtbl.Make (struct
  type t = (Poly.mono * Q.t) list list * (bool * (Poly.mono * Q.t) list) list
  let equal = ( = )
  let hash = Hashtbl.hash_param 100 1000
end)
let asked : (bool * int) Asked.t = Asked.create 1000

(* The squares that stand in some statements, to help the search. *)
let squares_in facts statements =
  let vs = Signs.values facts in
  let rec go e = match e with
    | Apply ("power", [ b; Whole n ]) when n mod 2 = 0 ->
        (try [ (Poly.of_expr (power b (n / 2))).num ] with Poly.No_value _ | Poly.Not_algebra _ | Q.Too_large -> []) @ go b
    | Apply (_, args) -> List.concat_map go args
    | _ -> [] in
  List.concat_map (fun s -> go (Signs.plug vs s)) statements |> List.filter (fun p -> not (Poly.is_const p))

let cannot_be ?(hints = []) (known : Signs.known list) =
  let key = List.map Poly.M.bindings hints, List.map (fun { Signs.p; strict } -> (strict, Poly.M.bindings p)) known in
  match Asked.find_opt asked key with
  | Some (answer, work) -> Q.spend work; answer
  | None ->
      let before = !Q.left in
      let answer = match Q.within budget (fun () -> Search.find ~hints known) with
        | Some evidence -> Signs.impossible known evidence
        | None -> false
        (* where it was not this question that took too much, nothing is learned about it *)
        | exception Q.Too_large when !Q.left < 0 -> raise Q.Too_large
        | exception Q.Too_large -> false in
      Asked.replace asked key (answer, before - !Q.left);
      answer

(* One comparison, whose parts all have a value. *)
let rec follows facts statement =
  match statement with
  | Apply ("true", []) -> true
  | Apply ("and", [ a; b ]) -> follows facts a && follows facts b
  | Apply ("or", [ a; b ]) -> follows facts a || follows facts b
  | s when List.mem s facts -> true
  | s -> (
      match opposite s with
      | None -> false
      | Some o -> (
          try cannot_be ~hints:(squares_in facts (facts @ [ o ])) (Signs.of_facts (facts @ [ o ]))
          with Poly.No_value _ | Poly.Not_algebra _ | Q.Too_large -> false))

(* What a statement owes comes innermost first, so each has a value when its turn comes. *)
let not_shown facts statement = List.find_opt (fun o -> not (follows facts o)) (owes statement)
let holds facts statement = not_shown facts statement = None && follows facts statement

(* It has no value there, or it is false. *)
let fails facts statement =
  let rec go = function
    | [] -> (match opposite statement with Some o -> follows facts o | None -> false)
    | o :: r -> if follows facts o then go r else (match opposite o with Some o -> follows facts o | None -> false) in
  go (owes statement)

let contradictory facts = try cannot_be (Signs.of_facts facts) with Poly.No_value _ | Poly.Not_algebra _ | Q.Too_large -> false

(* {1 One step} *)

(* An equation, or several joined by `or`, holds exactly where one polynomial is 0:
   the product of the tops of their differences. `true` is 0 = 0, `false` is 1 = 0. *)
let zeros facts statement =
  let vs = Signs.values facts in
  List.fold_left (fun p s ->
      match Signs.plug vs s with
      | Apply ("equal", [ a; b ]) -> Poly.mul p (Poly.difference a b).num
      | Apply ("true", []) -> Poly.zero
      | _ -> wrong "a step is between equations, or several joined by `or`")
    Poly.one (options statement)

(* How two statements are related where the facts hold. Both must have a value there.
   With n = 0 for the first and p = 0 for the second, n s = r p for some r and s. So
   the second follows from the first unless r = 0 while p is not, and the first from
   the second unless s = 0 while n is not. There may be several such r and s. *)
let relation facts before after =
  if contradictory facts then Some Same            (* nothing is here, so nothing can differ *)
  else
  let n = zeros facts before and p = zeros facts after in
  let known = Signs.of_facts facts in
  let hints = squares_in facts [ before; after ] in
  let never extra = cannot_be ~hints (known @ extra) in
  let ratios =
    if Poly.is_zero n || Poly.is_zero p then []
    else
      let roots q = List.filter (function Apply ("sqrt", _) -> true | _ -> false) (Poly.letters q) in
      let by q =
        let below = Poly.mul p q in              (* it may be 0, as with sqrt(x^2) - x and its other root *)
        if Poly.is_zero below then [] else let f = Poly.frac (Poly.mul n q) below in [ (f.num, f.den) ] in
      by Poly.one @ List.concat_map (fun r -> by (Poly.turned r n)) (roots n) @ List.concat_map (fun r -> by (Poly.turned r p)) (roots p) in
  let ratios = List.filter (fun (r, s) -> Poly.equal (Poly.mul n s) (Poly.mul r p)) ratios in
  let follows from sides goal =
    Poly.is_zero goal
    || List.exists Poly.is_const sides
    || List.exists (fun r -> never (Signs.is_0 r)) sides
    || List.exists (fun r -> never (Signs.is_0 r @ [ Signs.is_not_0 goal ])) sides
    || never (Signs.is_0 from @ [ Signs.is_not_0 goal ]) in
  match follows n (List.map fst ratios) p, follows p (List.map snd ratios) n with
  | true, true -> Some Same
  | true, false -> Some May_add
  | false, true -> Some May_lose
  | false, false -> None

(* {1 A solution} *)

type verdict =
  | Kept
  | Dropped of statement                (* what it does not meet *)
  | Unsettled of statement              (* what cannot be told *)

(* [facts] hold in this case, [asked] is the question with what it owes, [exact] says
   that no step before this may have added a solution. *)
let solution x facts asked exact v =
  let put = replace (Name x) v in
  let on_x, others = List.partition (mentions x) facts in
  let on_x = List.concat_map parts on_x in
  (* what a statement owes has to be settled before the statement *)
  let first s = Option.value ~default:s (not_shown others s) in
  match List.find_opt (fun f -> fails others (put f)) on_x with
  | Some f -> Dropped f
  | None -> (
      match List.find_opt (fun q -> not (holds others (put q))) asked with
      | None -> Kept
      | Some q -> (
          match List.find_opt (fun q -> fails others (put q)) asked with
          | Some q -> Dropped q
          | None -> (
              match List.find_opt (fun f -> not (holds others (put f))) on_x with
              | None when exact && not_shown others (equal v v) = None -> Kept
              | Some f -> Unsettled (first (put f))
              | None -> Unsettled (first (put q)))))

(* {1 The whole working} *)

(* What was found, under conditions on what is given. *)
type found = { values : expr list; every : statement list list }

let nothing = { values = []; every = [] }

let unknown problem = match problem.question with
  | Find { unknowns = [ (x, Real) ]; where; wanted = Every } -> (x, where)
  | _ -> wrong "only `find: every real x where ...` is handled so far"

(* v, when the statement is x = v. *)
let value_of x s = match s with
  | Apply ("equal", [ Name n; v ]) when n = x && not (mentions x v) -> Some v
  | Apply ("equal", [ v; Name n ]) when n = x && not (mentions x v) -> Some v
  | _ -> None

let givens problem = List.filter_map (function Suppose s -> Some s | Let_be _ -> None) problem.given

let same_value facts u v = holds facts (equal u v)
let add_value facts vs v = if List.exists (same_value facts v) vs then vs else vs @ [ v ]

(* A condition that follows from the others is left out, unless another needs it in
   order to have a value. *)
let shorten base conditions =
  let all_have_values l = List.fold_left (fun (ok, before) c -> (ok && not_shown before c = None, before @ [ c ])) (true, base) l |> fst in
  let rec go before = function
    | [] -> before
    | c :: r -> if follows (base @ before @ r) c && all_have_values (before @ r) then go before r else go (before @ [ c ]) r in
  go [] conditions

let working problem lines =
  let x, where = unknown problem in
  let base = givens problem in
  List.fold_left (fun before s ->
      (match not_shown before s with Some o -> wrong "what is supposed needs %s, which is not known" (Text.show o) | None -> ());
      before @ [ s ]) [] base |> ignore;
  if contradictory base then wrong "what is supposed cannot all be true, so any answer would do";
  let owed = List.filter (fun o -> not (follows base o)) (owes where) in
  let asked = owed @ [ where ] in
  let by_working = ref false in
  let leaf facts before exact =
    (* no value of the givens leads here; or some do, and there is no x for them *)
    if contradictory (List.filter (fun f -> not (mentions x f)) facts) then []
    else if contradictory facts then [ ([], nothing) ]
    else
      let given_x = List.assoc_opt x (Signs.values facts) in
      let one v = match solution x facts asked exact v with
        | Kept -> if List.exists (fun q -> not (holds (List.filter (fun f -> not (mentions x f)) facts) (replace (Name x) v q))) asked then by_working := true; [ v ]
        | Dropped _ -> []
        | Unsettled s -> wrong "it is not settled whether %s" (Text.show s) in
      let others = List.filter (fun f -> not (mentions x f)) facts in
      let found = List.fold_left (fun found s ->
          let value v = { found with values = List.fold_left (add_value others) found.values (one v) } in
          match s, given_x, value_of x s with
          | _, _, Some v | Apply ("true", []), Some v, None -> value v
          | Apply ("true", []), None, None ->
              if not exact then wrong "a step may have added values of %s, and not all can be tried" x;
              by_working := true;
              { found with every = [ shorten others (List.concat_map parts (List.filter (mentions x) facts)) ] }
          | s, _, None -> wrong "%s is not solved yet" (Text.show s)) nothing (options before) in
      [ ([], found) ] in
  let rec walk facts before exact = function
    | [] -> leaf facts before exact
    | Try _ :: r -> walk facts before exact r        (* each solution is tried again here *)
    | Start _ :: _ -> wrong "a working starts once"
    | Step { relation = said; gives; _ } :: r -> (
        (match not_shown facts gives with
         | Some o -> wrong "%s needs %s, which is not known here" (Text.show gives) (Text.show o)
         | None -> ());
        match relation facts before gives with
        | Some Same -> walk facts gives exact r
        | Some May_add when said = May_add -> walk facts gives false r
        | Some May_lose when said = May_lose ->
            wrong "%s may lose solutions, and trying what was left out is not handled yet" (Text.show gives)
        | _ -> wrong "%s does not follow as it says" (Text.show gives))
    | [ Cases [ (c, one); (d, two) ] ] when opposite c = Some d ->
        (match not_shown facts c with Some o -> wrong "the case %s needs %s" (Text.show c) (Text.show o) | None -> ());
        let one = walk (facts @ [ c ]) before exact one and two = walk (facts @ [ d ]) before exact two in
        if not (mentions x c) then
          List.map (fun (k, f) -> (c :: k, f)) one @ List.map (fun (k, f) -> (d :: k, f)) two
        else if one = [] then two else if two = [] then one
        else
          let others = List.filter (fun f -> not (mentions x f)) facts in
          List.concat_map (fun (k, f) ->
              List.filter_map (fun (l, g) ->
                  let k = k @ List.filter (fun c -> not (List.mem c k)) l in
                  if contradictory (others @ k) then None
                  else Some (k, { values = List.fold_left (add_value (others @ k)) f.values g.values; every = f.every @ g.every }))
                two) one
    | Cases _ :: _ -> wrong "cases come last, and one is the opposite of the other" in
  let cells = match lines with
    | Start s :: r when s = where -> walk (base @ owed) where true r
    | _ -> wrong "the working starts from the question" in
  (* where the question has no value because of what is given, nothing is found *)
  let on_given = List.filter (fun o -> not (mentions x o)) owed in
  let cells =
    List.map (fun (k, f) -> (on_given @ k, f)) cells
    @ snd (List.fold_left (fun (before, cells) o -> (before @ [ o ], cells @ [ (before @ [ Option.get (opposite o) ], nothing) ])) ([], []) on_given) in
  let cells = List.map (fun (k, f) -> (shorten base k, f)) cells in
  let answer = Solutions (List.map (fun (k, f) ->
      ( all k,
        List.map (fun v -> [ Is (x, v) ]) f.values
        @ List.map (fun e -> [ Any { name = x; where = all e } ]) f.every )) cells) in
  ( answer,
    { right = Proved (if !by_working then "by the working" else "by calculation");
      complete = Proved "by the working";
      covering = Proved "by calculation" } )
