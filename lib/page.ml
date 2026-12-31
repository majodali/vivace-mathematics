(* What a page shows of a session, as data: the events with their mathematics set, what
   can be done next, and what a picture needs. It decides nothing about the mathematics. *)

open Expr
open Problem

(* {1 Data for the page} *)

type json = Null | B of bool | N of float | S of string | L of json list | O of (string * json) list

let int n = N (float_of_int n)

let rec write b = function
  | Null -> Buffer.add_string b "null"
  | B v -> Buffer.add_string b (string_of_bool v)
  | N v -> Buffer.add_string b (if not (Float.is_finite v) then "null" else if Float.is_integer v && Float.abs v < 1e15 then Printf.sprintf "%.0f" v else Printf.sprintf "%.12g" v)
  | S s ->
      Buffer.add_char b '"';
      String.iter (function
        | '"' -> Buffer.add_string b "\\\"" | '\\' -> Buffer.add_string b "\\\\"
        | c when Char.code c < 32 -> Buffer.add_string b (Printf.sprintf "\\u%04x" (Char.code c))
        | c -> Buffer.add_char b c) s;
      Buffer.add_char b '"'
  | L l -> among b '[' ']' (write b) l
  | O l -> among b '{' '}' (fun (k, v) -> write b (S k); Buffer.add_char b ':'; write b v) l
and among : 'a. Buffer.t -> char -> char -> ('a -> unit) -> 'a list -> unit = fun b first last f l ->
  Buffer.add_char b first;
  List.iteri (fun i x -> if i > 0 then Buffer.add_char b ','; f x) l;
  Buffer.add_char b last
let to_string j = let b = Buffer.create 1000 in write b j; Buffer.contents b

(* Mathematics as it is set, and as it is typed. *)
let either_or = String.concat "<span class=\"word\"> or </span>"
let math e = O [ ("html", S (either_or (List.map Mathml.math (match options e with [] -> [ e ] | l -> l)))); ("text", S (Session.show_statement e)) ]
let optional f = function None -> Null | Some v -> f v

(* {1 The working} *)

let solution = function
  | [ Is (x, v) ] -> O [ ("html", S (Mathml.math (equal (Name x) v))); ("text", S (Text.show (equal (Name x) v))); ("value", S (Text.show v)) ]
  | [ Any { name; where } ] ->
      let every = "every real " ^ Text.said (Name name) in
      let html = Mathml.message [ (name, Real) ] every in
      O [ ("html", S (if where = true_ then html else html ^ " where " ^ Mathml.math where));
          ("text", S ("every real " ^ name ^ if where = true_ then "" else " where " ^ Text.show where));
          ("where", S (Text.show where)) ]
  | _ -> Null

let cell (c, found) =
  O [ ("when", if c = true_ then Null else math c); ("found", L (List.map solution found)) ]

let event x names e =
  let said s = S (Mathml.message names s) in
  match e with
  | Session.Asked { title; given; x; where } ->
      O [ ("is", S "asked"); ("title", S title); ("given", L (List.map said given)); ("x", math (Name x)); ("where", math where) ]
  | Line { depth; n; statement; how; note } ->
      let how, from = match how with Again -> ("again", n) | Same_as k -> ("same", k) | Follows k -> ("follows", k) in
      O [ ("is", S "line"); ("depth", int depth); ("n", int n); ("statement", math statement); ("how", S how); ("from", int from); ("note", said note) ]
  | Chose { depth; number; operation } ->
      O [ ("is", S "chose"); ("depth", int depth); ("number", int number); ("html", said operation); ("text", S (Text.plain operation)) ]
  | Said { depth; words; split; back } ->
      O [ ("is", S "said"); ("depth", int depth); ("html", said words); ("split", optional math split); ("back", optional int back) ]
  | When { depth; condition } -> O [ ("is", S "when"); ("depth", int depth); ("condition", math condition); ("on_x", B (mentions x condition)) ]
  | Found { cells; claims } ->
      O [ ("is", S "found"); ("cells", L (List.map cell cells));
          ("levels", L (List.map (fun (n, s) -> L [ S n; S s ]) (Session.levels cells claims))) ]

(* {1 What is found so far} *)

(* The cases that are closed, each with its conditions and what was found there. *)
let closed (s : Session.t) =
  let rec go conditions (case : Session.case) =
    match case.state with
    | Open -> []
    | Split (a, b) -> go (Option.to_list a.condition @ conditions) a @ go (Option.to_list b.condition @ conditions) b
    | Closed ->
        let on_x, conditions = List.partition (mentions s.x) (List.rev conditions) in
        let failed = List.filter_map (function _, Try { solution = [ Is (_, v) ]; holds = false } -> Some v | _ -> None) case.lines in
        let found = List.concat_map (fun o ->
            match Check.value_of s.x o with
            | Some v -> if List.mem v failed then [] else [ [ Is (s.x, v) ] ]
            | None when o = false_ -> []
            | None -> [ [ Any { name = s.x; where = all (List.filter (mentions s.x) s.root.facts @ on_x) } ] ])
            (options (snd (Session.current case))) in
        [ (all conditions, found) ] in
  go [] s.root

let found (s : Session.t) =
  match s.events with
  | Found { cells; _ } :: _ -> cells
  | _ -> closed s

(* Every comparison between the givens that a case was split on. *)
let conditions (s : Session.t) =
  let rec go (case : Session.case) =
    (match case.condition with Some c when not (mentions s.x c) -> [ c ] | _ -> [])
    @ (match case.state with Split (a, b) -> go a @ go b | Open | Closed -> []) in
  go s.root

(* {1 The state of a session} *)

let sides statement =
  options statement |> List.concat_map (function
    | Apply ("equal", [ l; r ]) -> [ ("left", l); ("right", r) ]
    | _ -> [])

let curve (side, e) = O [ ("side", S side); ("html", S (Mathml.math e)); ("text", S (Text.show e)) ]

let givens (w : Work.t) =
  let x, _ = Check.unknown w.problem in
  List.filter (fun (n, _) -> n <> x) w.session.names

let default_view w =
  let x, where = Check.unknown w.Work.problem in
  Plane.default (givens w) x where

let state ?view (w : Work.t) =
  let s = w.session in
  let view = Option.value ~default:(default_view w) view in
  let zero_on_the_left e = List.exists (fun (side, l) -> side = "left" && l = e) (sides (snd (Check.unknown w.problem))) in
  let here = match Session.open_case s.root with
    | None -> Null
    | Some case ->
        let n, now = Session.current case in
        let first = Check.givens w.problem in
        let rec distinct = function [] -> [] | f :: r -> f :: distinct (List.filter (( <> ) f) r) in
        O [ ("n", int n); ("depth", int case.depth);
            ("options", L (List.mapi (fun i o -> S (Mathml.math ~at:(string_of_int i) o)) (options now)));
            ("facts", L (List.map math (distinct (List.filter (fun f -> not (List.mem f first)) case.facts)))) ] in
  O [ ("title", S w.problem.title);
      ("events", L (List.rev_map (event s.x s.names) s.events));
      ("here", here);
      ("operations", L (List.map (fun o -> S o) (Work.operations w)));
      ("text", S (Work.to_text w));
      ("names", L (List.map (fun (n, _) -> S n) (givens w)));
      ("x", S s.x);
      ("suppose", L (List.map (fun c -> S (Text.show c)) (Check.givens w.problem)));
      ("found", L (List.map cell (found s)));
      ("conditions", L (List.map (fun c -> S (Text.show c)) (conditions s)));
      ("view", O [
         ("curves", L (List.mapi (fun i e -> curve ((if zero_on_the_left e || i = 0 then "left" else "right"), e)) view.curves));
         ("from", N view.from); ("to", N view.upto);
         ("moves", L (List.map (fun (n, a, b) -> O [ ("name", S n); ("html", S (Mathml.math (Name n))); ("from", N a); ("to", N b) ]) view.moves)) ]);
      ("lines", O (List.filter_map (function
         | Session.Line { n; statement; how = Same_as _ | Follows _; _ } when sides statement <> [] -> Some (string_of_int n, L (List.map curve (sides statement)))
         | _ -> None) s.events)) ]

(* {1 What can be done next} *)

(* A place in the open line, as "0.1.0": which of the alternatives, then the way in. *)
let place at = match List.map int_of_string_opt (String.split_on_char '.' at) with
  | Some k :: path when List.for_all Option.is_some path -> Some (k, List.map Option.get path)
  | _ -> None

let operation names op = O [ ("text", S (Operation.show op)); ("html", S (Mathml.message names (Operation.say Text.said op))) ]

let offers (w : Work.t) at =
  let s = w.session in
  let pick = Option.bind at place in
  let first = match pick, s.events with
    | None, Said { split = Some c; back = None; _ } :: _ -> [ Operation.Split c ]
    | _ -> [] in
  let rec distinct = function [] -> [] | f :: r -> f :: distinct (List.filter (( <> ) f) r) in
  let part = match pick, Session.open_case s.root with
    | Some (k, path), Some case ->
        Option.bind (List.nth_opt (options (snd (Session.current case))) k) (fun o -> Offer.part o path) |> optional math
    | _ -> Null in
  O [ ("part", part); ("offers", L (List.map (operation s.names) (distinct (first @ Offer.offers s pick)))) ]

let refused names why split = [ ("came", S "refused"); ("why", S (Mathml.message names why)); ("split", optional math split) ]

(* What would come of an operation. The session stays as it is. *)
let preview (w : Work.t) text =
  let names = w.session.names in
  let trial = { w with past = w.past } in
  match Work.one trial text with
  | Refused { why; split; _ } -> O (refused names why split)
  | Nothing_new _ -> O [ ("came", S "nothing") ]
  | Done told ->
      let closed s = List.length (closed s) in
      let result = match told with
        | _ :: When { condition; _ } :: _ -> [ ("cases", L [ math condition; optional math (opposite condition) ]) ]
        | _ -> (match List.find_opt (function Session.Line _ -> true | _ -> false) told with
            | Some (Line { statement; how; _ }) -> [ ("gives", math statement); ("adds", B (match how with Follows _ -> true | _ -> false)) ]
            | _ -> []) in
      O ([ ("came", S "done"); ("closes", int (closed trial.session - closed w.session)); ("ends", B (Session.open_case trial.session.root = None)) ] @ result)

(* Does an operation, or several with ; between them, and tells what came of it. *)
let perform (w : Work.t) text =
  let names = w.session.names in
  let all = String.split_on_char ';' text |> List.map String.trim |> List.filter (( <> ) "") in
  let rec go last = function
    | [] -> last
    | o :: r -> (
        match Work.one w o with
        | Done _ -> go [ ("came", S "done") ] r
        | Nothing_new told -> go [ ("came", S "nothing"); ("told", L (List.map (event w.session.x names) told)) ] r
        | Refused { why; split; _ } -> refused names why split @ [ ("operation", S o); ("left", S (String.concat "; " r)) ]) in
  O (go [ ("came", S "nothing"); ("told", L []) ] all)

(* {1 A question of one's own} *)

(* Letters that are not the unknown are given, as real numbers. A name of several
   letters may be a product, so the reader is left to refuse it. *)
let question ~x ~suppose text =
  let letters text = List.concat_map (function
      | Text.Id ("sqrt" | "and" | "or" | "not" | "none") -> []
      | Id n when String.length n > 1 && String.for_all Text.is_letter n -> List.init (String.length n) (fun i -> String.make 1 n.[i])
      | Id n -> [ n ]
      | _ -> []) (Text.tokens text) in
  let names = List.sort_uniq compare (List.concat_map letters (text :: suppose)) |> List.filter (( <> ) x) in
  String.concat "\n" ([ "problem: Your own question"; "type: equation"; "given:" ]
    @ (match names with [] -> [] | [ n ] -> [ "  let " ^ n ^ " be a real number" ] | l -> [ "  let " ^ String.concat ", " l ^ " be real numbers" ])
    @ List.map (fun s -> "  suppose " ^ s) suppose
    @ [ "find: every real " ^ x ^ " where " ^ text ]) ^ "\n"

(* {1 Opening} *)

let titles text = List.map (fun ps -> match File.find "problem" ps with Some p -> String.concat " " (File.lines p) | None -> "") (File.problems text)

(* The view a problem asks for. *)
let view_of ps problem = match File.find "views" ps with
  | None -> None
  | Some p ->
      let x, _ = Check.unknown problem in
      let names = List.filter_map (function Let_be (n, t) -> Some (n, t) | Suppose _ -> None) problem.given in
      Plane.view names x (File.lines p)

let open_ text number =
  let ps = match List.nth_opt (File.problems text) (number - 1) with
    | Some ps -> ps | None -> File.refuse "there is no problem in it" in
  let problem = File.problem ps in
  let operations = match File.find "operations" ps with Some p -> File.lines p | None -> [] in
  (Work.start ~operations problem, view_of ps problem)

(* What can be wrong with something typed in, in words. *)
let guard f = try Q.within 3_000_000 f with
  | File.Refused why | Text.Refused why | Check.Wrong why | Ill_typed why | Algebra.Refused (why, _) | Poly.No_value why | Poly.Not_algebra why ->
      O [ ("came", S "refused"); ("why", S (Mathml.message [] why)); ("split", Null) ]
  | Q.Too_large -> O [ ("came", S "refused"); ("why", S "this gets too large to work out here"); ("split", Null) ]
