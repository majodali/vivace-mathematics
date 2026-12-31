(* Finding a solution step by step. A session is the question and the operations
   done so far. What it has to tell is kept as events. The text form and the page are
   two views of them. *)

open Expr
open Problem

type state = Open | Closed | Split of case * case

and case = {
  condition : statement option;                  (* None for the whole question *)
  facts : statement list;                        (* all that is known here *)
  depth : int;
  from : int * statement;                        (* the line it starts from *)
  mutable lines : (int * line) list;             (* latest first *)
  mutable exact : bool;                          (* no step so far may have added a solution *)
  mutable squared : (int * statement) option;    (* the first operation that may have, and the split that avoids it *)
  mutable state : state;
}

(* A message has its mathematics between marks (Text.said). *)
type event =
  | Asked of { title : string; given : string list; x : string; where : statement }
  | Line of { depth : int; n : int; statement : statement; how : how; note : string }
  | Chose of { depth : int; number : int; operation : string }        (* the operations are numbered from 1 *)
  | Said of { depth : int; words : string; split : statement option; back : int option }
      (* a split that is offered. With [back], once that operation and all after it are undone *)
  | When of { depth : int; condition : statement }
  | Found of { cells : (statement * solution list) list; claims : claims }
and how = Again | Same_as of int | Follows of int

type t = {
  problem : problem;
  names : (string * ty) list;
  x : string;
  asked : statement list;                        (* the question, with what it owes *)
  root : case;
  mutable count : int;
  mutable operations : int;
  mutable events : event list;                   (* latest first *)
}

let tell t e = t.events <- e :: t.events
let say ?split ?back t depth fmt = Printf.ksprintf (fun words -> tell t (Said { depth; words; split; back })) fmt

let show_statement = function
  | Apply ("false", []) -> "none"
  | Apply ("true", []) -> "always"
  | s -> Text.show s

(* One that can be worked on while this one stays as it is. *)
let copy t =
  let rec go c = { c with state = (match c.state with Split (a, b) -> Split (go a, go b) | s -> s) } in
  { t with root = go t.root }

let rec open_case case = match case.state with
  | Open -> Some case
  | Closed -> None
  | Split (a, b) -> (match open_case a with None -> open_case b | c -> c)

let current case =
  let rec go = function
    | (n, Step { gives; _ }) :: _ -> (n, gives)
    | _ :: r -> go r
    | [] -> case.from in
  go case.lines

let rec to_working case =
  List.rev_map snd case.lines
  @ match case.state with
    | Split (a, b) -> [ Cases [ (Option.get a.condition, to_working a); (Option.get b.condition, to_working b) ] ]
    | Open | Closed -> []

let since = function [] -> "" | l -> "since " ^ String.concat " and " (List.map Text.said l)

(* Adds a line, once the checker has confirmed it. *)
let step ?squared t case gives rule note =
  let n, before = current case in
  (match Check.not_shown case.facts gives with
   | Some o -> Algebra.refuse ~split:o "%s would need %s, which is not known here" (Text.said gives) (Text.said o)
   | None -> ());
  match Check.relation case.facts before gives with
  | Some ((Same | May_add) as relation) ->
      t.count <- t.count + 1;
      case.lines <- (t.count, Step { relation; gives; by = { rule; cites = [] } }) :: case.lines;
      if relation = May_add then begin
        if case.exact then case.squared <- squared;
        case.exact <- false
      end;
      tell t (Line { depth = case.depth; n = t.count; statement = gives; note;
                     how = if relation = Same then Same_as n else Follows n })
  | Some May_lose | None -> Algebra.refuse "the checker does not confirm %s" (Text.said gives)

(* {1 Closing a case} *)

let tidy_value t e = try Algebra.write t.x (Algebra.side (Poly.write (Algebra.value e))) with _ -> e
let tidy t = function
  | Apply (("equal" | "less" | "at-most") as o, [ a; b ]) -> Apply (o, [ tidy_value t a; tidy_value t b ])
  | Apply ("not", [ Apply ("equal", [ a; b ]) ]) -> not_ (equal (tidy_value t a) (tidy_value t b))
  | s -> s

let put t v s = tidy t (replace (Name t.x) v s)

(* Alternatives that cannot hold are dropped, and one that always holds is enough. *)
let simplify t case =
  let _, s = current case in
  let reasons = ref [] in
  let keep s = match s with
    | Apply ("equal", [ l; r ]) when Check.value_of t.x s = None ->
        if Check.follows case.facts s then `Always
        else if Check.follows case.facts (not_ s) then (reasons := Operation.why_never case.facts l r :: !reasons; `Never)
        else `Keep s
    | s -> `Keep s in
  let all = options s in
  let kept = List.map keep all in
  if all <> [] && List.mem `Always kept then (if s <> true_ then step t case true_ "simplify" "")
  else if List.mem `Never kept then
    step t case (any (List.filter_map (function `Keep s -> Some s | _ -> None) kept)) "simplify"
      (String.concat ", " (List.rev !reasons))

let judge t case v = Check.solution t.x case.facts t.asked case.exact v

(* When the unknown is found everywhere, each value is tried and the case is closed. *)
let close t case =
  let n, s = current case in
  let all = options s in
  let given_x = List.assoc_opt t.x (Signs.values case.facts) in
  let values = List.map (fun s -> match Check.value_of t.x s, s with
    | Some v, _ -> Some v
    | None, Apply ("true", []) -> given_x
    | None, _ -> None) all in
  let on_x = List.exists (mentions t.x) case.facts in
  if List.for_all Option.is_some values then begin
    let values = List.map Option.get values in
    let verdicts = List.map (fun v -> (v, judge t case v)) values in
    let unsettled = List.find_map (function (v, Check.Unsettled s) -> Some (v, s) | _ -> None) verdicts in
    List.iter (fun (v, verdict) ->
        let x = Text.said (equal (Name t.x) v) in
        let line holds = case.lines <- (n, Try { solution = [ Is (t.x, v) ]; holds }) :: case.lines in
        match verdict with
        | Check.Kept -> if (on_x || not case.exact) && unsettled = None then (line true; say t (case.depth + 2) "%s holds in the question" x)
        | Dropped s -> if unsettled = None then line false; say t (case.depth + 2) "%s fails: %s, and that becomes %s" x (Text.said s) (Text.said (put t v s))
        | Unsettled _ -> ()) verdicts;
    match unsettled with
    | None -> case.state <- Closed
    | Some (v, s) ->
        let s = tidy t s in
        say t (case.depth + 2) ~split:(Operation.easier (List.filter (fun f -> not (mentions t.x f)) case.facts) s)
          "whether %s holds is not settled: it needs %s" (Text.said (equal (Name t.x) v)) (Text.said s)
  end
  else if all = [ true_ ] then
    if case.exact then case.state <- Closed
    else match case.squared with
      | Some (back, split) ->
          say t (case.depth + 2) ~back ~split "always true, but squaring before this may have added values, and not all can be tried"
      | None -> say t (case.depth + 2) "always true, but a step before this may have added values, and not all can be tried. Undo it, and split first"
  else
    List.iter (fun s ->
        if not (mentions t.x s) && s <> true_ then
          let l, r = Operation.sides s in
          say t (case.depth + 2) ~split:(Operation.easier case.facts (equal l r)) "%s is not in %s" (Text.said (Name t.x)) (Text.said s)) all

(* {1 The answer} *)

let show_support = function
  | Proved _ -> "proved" | Attested _ -> "attested" | Tested _ -> "tested" | Proposed _ -> "proposed"

let levels cells claims =
  List.map (fun (n, s) -> (n, show_support s))
    ([ ("right", claims.right); ("complete", claims.complete) ] @ if List.length cells > 1 then [ ("covering", claims.covering) ] else [])

(* A known value is put into a condition on x, where the checker finds that it says the same. *)
let plainer_cells t cells =
  let givens = Check.givens t.problem in
  List.map (fun (c, found) ->
      let known = givens @ (if c = true_ then [] else [ c ]) in
      let part = function
        | Any { name; where } as whole when where <> true_ -> (
            match
              let put s = List.fold_left (fun s (k, v) -> replace (Name k) v s) s (Signs.values known) in
              let where' = tidy t (put where) in
              if Check.follows (known @ [ where ]) where' && Check.follows (known @ [ where' ]) where then where' else where
            with where -> Any { name; where } | exception _ -> whole)
        | p -> p in
      (c, List.map (List.map part) found)) cells

let whole t = Start (snd (Check.unknown t.problem)) :: to_working t.root

let finish t =
  match Check.working t.problem (whole t) with
  | Solutions cells, claims -> tell t (Found { cells = plainer_cells t cells; claims })
  | exception Check.Wrong why -> say t 0 "The checker does not accept the working as a whole: %s" why

(* Opens the case that is next, putting in any value it gives. *)
let rec enter t case =
  (match case.condition with
   | None -> ()
   | Some c ->
       tell t (When { depth = case.depth; condition = c });
       if Check.contradictory case.facts then step t case false_ "simplify" (Printf.sprintf "no %s can be here" (Text.said (Name t.x)))
       else
       let n, s = case.from in
       let put = match gives_value (Signs.plug (List.filter (fun (k, _) -> not (mentions k c)) (Signs.values case.facts)) c) with
         | Some (k, v) when mentions k s -> (
             match (Operation.apply case.facts t.x s (Use (equal (Name k) v))).gives with
             | g -> Some (g, equal (Name k) v) | exception (Algebra.Refused _ | Poly.No_value _ | Poly.Not_algebra _) -> None)
         | _ -> None in
       match put with
       | Some (g, c) when g <> s -> step t case g "use" (since [ c ])
       | _ -> tell t (Line { depth = case.depth; n; statement = s; how = Again; note = "" }));
  settle t case

and settle t case =
  simplify t case;
  close t case;
  if case.state = Closed then next t

and next t = match open_case t.root with
  | Some case -> enter t case
  | None -> finish t

(* {1 Operations} *)

let not_now f =
  try Q.within 3_000_000 f with
  | Text.Refused why | Ill_typed why -> Error (why, None)
  | Algebra.Refused (why, split) -> Error (why, split)
  | Check.Wrong why -> Error (why, None)
  | Poly.No_value why -> Error (why, None)
  | Poly.Not_algebra why -> Error (why, None)
  | Q.Too_large -> Error ("this gets too large to work out here", None)

let split t case c =
  let c = Operation.tidy_condition c in
  (match c with
   | Apply (("equal" | "less" | "at-most"), _) | Apply ("not", [ Apply ("equal", _) ]) -> ()
   | _ -> Algebra.refuse "split on one comparison at a time");
  (match Check.not_shown case.facts c with
   | Some o -> Algebra.refuse ~split:o "%s needs %s, which is not known here" (Text.said c) (Text.said o)
   | None -> ());
  let d = Option.get (opposite c) in
  (* a = 0 may be impossible only because no x goes with it. That is a case of the answer *)
  let known = if mentions t.x c then case.facts else List.filter (fun f -> not (mentions t.x f)) case.facts in
  if Check.follows known c then Algebra.refuse "%s is known here already" (Text.said c);
  if Check.follows known d then Algebra.refuse "%s cannot be here" (Text.said c);
  let sub c = { condition = Some c; facts = case.facts @ [ c ]; depth = case.depth + 1; from = current case; lines = []; exact = case.exact; squared = case.squared; state = Open } in
  let one = sub c in
  case.state <- Split (one, sub d);
  enter t one

let try_ t case v =
  ignore (type_of t.names v);
  if mentions t.x v then Algebra.refuse "%s is in it" (Text.said (Name t.x));
  let known = List.filter (fun f -> not (mentions t.x f)) case.facts in
  let x = Text.said (equal (Name t.x) v) in
  match List.find_opt (fun q -> not (Check.holds known (replace (Name t.x) v q))) t.asked with
  | None -> say t case.depth "%s holds in the question" x
  | Some _ -> (
      match List.find_opt (fun q -> Check.fails known (replace (Name t.x) v q)) t.asked with
      | Some q -> say t case.depth "%s fails: %s, and that becomes %s" x (Text.said q)
                    (match put t v q with s -> Text.said s | exception Poly.No_value _ -> "a thing with no value")
      | None -> say t case.depth "whether %s holds is not settled here" x)

(* Where one side is a root, squaring adds nothing as long as the other is not below 0. *)
let split_before_squaring t case op =
  let rec go i = function
    | Operation.On (n, op) -> go (Some n) op
    | Operation.Square -> (
        let _, s = current case in
        let one = match i with Some n -> List.nth_opt (options s) (n - 1) | None -> List.find_opt (fun s -> Check.value_of t.x s = None) (options s) in
        match one with
        | Some (Apply ("equal", ([ Apply ("sqrt", _); other ] | [ other; Apply ("sqrt", _) ]))) -> Some (t.operations, at_most (real 0) other)
        | _ -> None)
    | _ -> None in
  go None op

(* What came of an operation. One that changes nothing is told and not kept, and so is `try`. *)
type outcome = Done | Nothing_new

(* Does one operation, or says why not. After a refusal the session may be half
   changed, so it is done on a copy (Work). *)
let perform t text =
  match open_case t.root with
  | None -> Error ("every case is closed", None)
  | Some case ->
      not_now (fun () ->
          let op = Operation.read t.names t.x text in
          t.operations <- t.operations + 1;
          tell t (Chose { depth = case.depth; number = t.operations; operation = Operation.say Text.said op });
          match op with
          | Split c -> split t case c; Ok Done
          | Try v -> try_ t case v; Ok Nothing_new
          | op ->
              let _, s = current case in
              let r = Operation.apply case.facts t.x s op in
              if r.gives = s then (say t (case.depth + 2) "that changes nothing, and is left out"; Ok Nothing_new)
              else begin
                let note = String.concat ": " (List.filter (( <> ) "") [ since r.needs; Option.value ~default:"" r.because ]) in
                step ?squared:(split_before_squaring t case op) t case r.gives (Operation.show op) note;
                settle t case;
                Ok Done
              end)

(* {1 The text form} *)

let offer ?back = function
  | None -> ""
  | Some s -> (match back with None -> " You can split on " | Some _ -> " Undo it, and split first on ") ^ Text.said s ^ "."

let refusal (why, split) = Text.plain ("refused: " ^ why ^ "." ^ offer split)

let show_event e =
  let b = Buffer.create 100 in
  let line depth s = Buffer.add_string b (String.make (2 * depth) ' ' ^ Text.plain s ^ "\n") in
  let numbered depth n statement note =
    let left = Printf.sprintf "%-4d%s%s" n (String.make (2 * depth) ' ') (show_statement statement) in
    if note = "" then line 0 left else line 0 (Printf.sprintf "%-50s  %s" left note) in
  (match e with
   | Asked { title; given; x; where } ->
       line 0 title; List.iter (line 0) given;
       line 0 ("find every real " ^ x ^ " where");
       numbered 0 1 where ""
   | Line { depth; n; statement; how; note } ->
       let joined before = if note = "" then before else before ^ (if String.starts_with ~prefix:"since " note then ", " else ": ") ^ note in
       numbered depth n statement (match how with
         | Again -> "again"
         | Same_as k -> joined (Printf.sprintf "same as %d" k)
         | Follows k -> Printf.sprintf "follows from %d, and may add solutions" k)
   | Chose { depth; operation; _ } -> line depth ("> " ^ operation)
   | Said { depth; words; split; back } -> line depth (if split = None then words else words ^ "." ^ (let o = offer ?back split in String.sub o 0 (String.length o - 1)))
   | When { depth; condition } -> line depth ("when " ^ Text.show condition)
   | Found { cells; claims } ->
       line 0 ""; line 0 "answer:";
       let one depth = function
         | [ Is (x, v) ] -> line depth (Text.show (equal (Name x) v))
         | [ Any { name; where = Apply ("true", []) } ] -> line depth ("every real " ^ name)
         | [ Any { name; where } ] -> line depth ("every real " ^ name ^ " where " ^ Text.show where)
         | _ -> () in
       List.iter (fun (c, found) ->
           let depth = if c = true_ then 1 else (line 1 ("when " ^ Text.show c ^ ":"); 2) in
           if found = [] then line depth "none" else List.iter (one depth) found) cells;
       let all = levels cells claims in
       if List.for_all (fun (_, s) -> s = snd (List.hd all)) all then
         line 0 (String.concat ", " (List.map fst all) ^ ": " ^ snd (List.hd all))
       else List.iter (fun (n, s) -> line 0 (n ^ ": " ^ s)) all);
  Buffer.contents b

let show_events l = String.concat "" (List.map show_event l)
(* All there is to show. *)
let shown t = show_events (List.rev t.events)

(* {1 Starting} *)

let show_given = function
  | Let_be (n, Real) -> Printf.sprintf "let %s be a real number" (Text.said (Name n))
  | Let_be (n, _) -> "let " ^ Text.said (Name n)
  | Suppose s -> "suppose " ^ Text.said s

let start problem =
  let x, where = Check.unknown problem in
  let base = Check.givens problem in
  let names = List.filter_map (function Let_be (n, t) -> Some (n, t) | Suppose _ -> None) problem.given in
  let names = names @ [ (x, Real) ] in
  List.iter (fun s -> if type_of names s <> Truth then Check.wrong "%s is not a statement" (Text.show s)) (where :: base);
  ignore (List.fold_left (fun before s ->
      (match Check.not_shown before s with
       | Some o -> Check.wrong "what is supposed needs %s, which is not known" (Text.show o) | None -> ());
      before @ [ s ]) [] base);
  if Check.contradictory base then Check.wrong "what is supposed cannot all be true, so any answer would do";
  let owed = List.filter (fun o -> not (Check.follows base o)) (owes where) in
  let root = { condition = None; facts = base @ owed; depth = 0; from = (1, where); lines = []; exact = true; squared = None; state = Open } in
  let t = { problem; names; x; asked = owed @ [ where ]; root; count = 1; operations = 0; events = [] } in
  tell t (Asked { title = problem.title; given = List.map show_given problem.given; x; where });
  List.iter (fun o -> say t 2 "this needs %s, which is added to the question" (Text.said o)) owed;
  settle t root;
  t

(* Where a session stands, for whoever comes back to it. *)
let standing t = match open_case t.root with
  | None -> ""
  | Some case ->
      let n, s = current case in
      Printf.sprintf "now at %d: %s\n" n (show_statement s)
