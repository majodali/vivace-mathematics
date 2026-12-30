(* Finding a solution step by step. A session is the question and the operations
   done so far; everything shown is worked out again from those two. *)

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
  mutable state : state;
}

type t = {
  problem : problem;
  names : (string * ty) list;
  x : string;
  asked : statement list;                        (* the question, with what it owes *)
  root : case;
  mutable count : int;
  mutable finished : bool;
  out : Buffer.t;
}

let say t depth fmt = Printf.ksprintf (fun s -> Buffer.add_string t.out (String.make (2 * depth) ' ' ^ s ^ "\n")) fmt

(* A numbered line: the statement, then how it is related to another. *)
let say_line t depth n statement note =
  let left = Printf.sprintf "%-4d%s%s" n (String.make (2 * depth) ' ') statement in
  if note = "" then Buffer.add_string t.out (left ^ "\n")
  else Buffer.add_string t.out (Printf.sprintf "%-50s  %s\n" left note)

let show_statement = function
  | Apply ("false", []) -> "none"
  | Apply ("true", []) -> "always"
  | s -> Text.show s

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

let since = function [] -> "" | l -> ", since " ^ String.concat " and " (List.map Text.show l)

(* Adds a line, once the checker has confirmed it. *)
let step t case gives rule note =
  let n, before = current case in
  (match Check.not_shown case.facts gives with
   | Some o -> Algebra.refuse ~split:o "%s would need %s, which is not known here" (Text.show gives) (Text.show o)
   | None -> ());
  match Check.relation case.facts before gives with
  | Some ((Same | May_add) as relation) ->
      t.count <- t.count + 1;
      case.lines <- (t.count, Step { relation; gives; by = { rule; cites = [] } }) :: case.lines;
      if relation = May_add then case.exact <- false;
      say_line t case.depth t.count (show_statement gives)
        (if relation = Same then Printf.sprintf "same as %d%s" n note
         else Printf.sprintf "follows from %d, and may add solutions" n)
  | Some May_lose | None -> Algebra.refuse "the checker does not confirm %s" (Text.show gives)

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
      (": " ^ String.concat ", " (List.rev !reasons))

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
        let x = Text.show (equal (Name t.x) v) in
        let line holds = case.lines <- (n, Try { solution = [ Is (t.x, v) ]; holds }) :: case.lines in
        match verdict with
        | Check.Kept -> if (on_x || not case.exact) && unsettled = None then (line true; say t (case.depth + 2) "%s holds in the question" x)
        | Dropped s -> if unsettled = None then line false; say t (case.depth + 2) "%s fails: %s, and that becomes %s" x (Text.show s) (Text.show (put t v s))
        | Unsettled _ -> ()) verdicts;
    match unsettled with
    | None -> case.state <- Closed
    | Some (v, s) ->
        let s = tidy t s in
        say t (case.depth + 2) "whether %s holds is not settled: it needs %s. You can split on %s"
          (Text.show (equal (Name t.x) v)) (Text.show s)
          (Text.show (Operation.easier (List.filter (fun f -> not (mentions t.x f)) case.facts) s))
  end
  else if all = [ true_ ] then
    if case.exact then case.state <- Closed
    else say t (case.depth + 2) "always true, but a step before this may have added values, and not all can be tried. Undo it, and split first"
  else
    List.iter (fun s ->
        if not (mentions t.x s) && s <> true_ then
          let l, r = Operation.sides s in
          let c = Operation.easier case.facts (equal l r) in
          say t (case.depth + 2) "%s is not in %s. You can split on %s" t.x (Text.show s) (Text.show c)) all

(* {1 The answer} *)

let show_support = function
  | Proved _ -> "proved" | Attested _ -> "attested" | Tested _ -> "tested" | Proposed _ -> "proposed"

let say_answer t (Solutions cells) claims =
  say t 0 "";
  say t 0 "answer:";
  let one depth = function
    | [ Is (x, v) ] -> say t depth "%s" (Text.show (equal (Name x) v))
    | [ Any { name; where = Apply ("true", []) } ] -> say t depth "every real %s" name
    | [ Any { name; where } ] -> say t depth "every real %s where %s" name (Text.show where)
    | _ -> () in
  List.iter (fun (c, found) ->
      let depth = if c = true_ then 1 else (say t 1 "when %s:" (Text.show c); 2) in
      if found = [] then say t depth "none" else List.iter (one depth) found) cells;
  let cover = if List.length cells > 1 then [ ("covering", claims.covering) ] else [] in
  let all = [ ("right", claims.right); ("complete", claims.complete) ] @ cover in
  if List.for_all (fun (_, s) -> show_support s = show_support claims.right) all then
    say t 0 "%s: %s" (String.concat ", " (List.map fst all)) (show_support claims.right)
  else List.iter (fun (n, s) -> say t 0 "%s: %s" n (show_support s)) all

let whole t = Start (snd (Check.unknown t.problem)) :: to_working t.root

let finish t =
  t.finished <- true;
  match Check.working t.problem (whole t) with
  | answer, claims -> say_answer t answer claims
  | exception Check.Wrong why -> say t 0 "The checker does not accept the working as a whole: %s" why

(* Opens the case that is next, putting in any value it gives. *)
let rec enter t case =
  (match case.condition with
   | None -> ()
   | Some c ->
       say t case.depth "when %s" (Text.show c);
       if Check.contradictory case.facts then step t case false_ "simplify" (Printf.sprintf ": no %s can be here" t.x)
       else
       let n, s = case.from in
       let put = match gives_value (Signs.plug (List.filter (fun (k, _) -> not (mentions k c)) (Signs.values case.facts)) c) with
         | Some (k, v) when mentions k s -> (
             match (Operation.apply case.facts t.x s (Use (equal (Name k) v))).gives with
             | g -> Some (g, equal (Name k) v) | exception (Algebra.Refused _ | Poly.No_value _ | Poly.Not_algebra _) -> None)
         | _ -> None in
       match put with
       | Some (g, c) when g <> s -> step t case g "use" (since [ c ])
       | _ -> say_line t case.depth n (show_statement s) "again");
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
   | Some o -> Algebra.refuse ~split:o "%s needs %s, which is not known here" (Text.show c) (Text.show o)
   | None -> ());
  let d = Option.get (opposite c) in
  (* a = 0 may be impossible only because no x goes with it. That is a case of the answer *)
  let known = if mentions t.x c then case.facts else List.filter (fun f -> not (mentions t.x f)) case.facts in
  if Check.follows known c then Algebra.refuse "%s is known here already" (Text.show c);
  if Check.follows known d then Algebra.refuse "%s cannot be here" (Text.show c);
  let sub c = { condition = Some c; facts = case.facts @ [ c ]; depth = case.depth + 1; from = current case; lines = []; exact = case.exact; state = Open } in
  let one = sub c in
  case.state <- Split (one, sub d);
  enter t one

let try_ t case v =
  ignore (type_of t.names v);
  if mentions t.x v then Algebra.refuse "%s is in it" t.x;
  let known = List.filter (fun f -> not (mentions t.x f)) case.facts in
  let x = Text.show (equal (Name t.x) v) in
  match List.find_opt (fun q -> not (Check.holds known (replace (Name t.x) v q))) t.asked with
  | None -> say t case.depth "%s holds in the question" x
  | Some _ -> (
      match List.find_opt (fun q -> Check.fails known (replace (Name t.x) v q)) t.asked with
      | Some q -> say t case.depth "%s fails: %s, and that becomes %s" x (Text.show q)
                    (match put t v q with s -> Text.show s | exception Poly.No_value _ -> "a thing with no value")
      | None -> say t case.depth "whether %s holds is not settled here" x)

(* Does one operation, or says why not. After a refusal the session may be half
   changed: Work starts it again from the operations before. *)
let perform t text =
  match open_case t.root with
  | None -> Error ("every case is closed", None)
  | Some case ->
      not_now (fun () ->
          (match Operation.read t.names t.x text with
           | op ->
               say t case.depth "> %s" (Operation.show op);
               (match op with
                | Split c -> split t case c
                | Try v -> try_ t case v
                | op ->
                    let _, s = current case in
                    let r = Operation.apply case.facts t.x s op in
                    if r.gives = s then Algebra.refuse "that changes nothing";
                    let note = match r.because with Some b -> ": " ^ b | None -> "" in
                    step t case r.gives (Operation.show op) (since r.needs ^ note);
                    settle t case));
          Ok ())

let refusal (why, split) =
  "refused: " ^ why ^ "."
  ^ match split with None -> "" | Some s -> Printf.sprintf " You can split on %s." (Text.show s)

(* {1 Starting} *)

let show_given = function
  | Let_be (n, Real) -> Printf.sprintf "let %s be a real number" n
  | Let_be (n, _) -> "let " ^ n
  | Suppose s -> "suppose " ^ Text.show s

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
  let root = { condition = None; facts = base @ owed; depth = 0; from = (1, where); lines = []; exact = true; state = Open } in
  let t = { problem; names; x; asked = owed @ [ where ]; root; count = 1; finished = false; out = Buffer.create 1000 } in
  say t 0 "%s" problem.title;
  List.iter (fun g -> say t 0 "%s" (show_given g)) problem.given;
  say t 0 "find every real %s where" x;
  say_line t 0 1 (Text.show where) "";
  List.iter (fun o -> say t 2 "this needs %s, which is added to the question" (Text.show o)) owed;
  settle t root;
  t

let output t = let s = Buffer.contents t.out in Buffer.clear t.out; s

(* Where a session stands, for whoever comes back to it. *)
let standing t = match open_case t.root with
  | None -> ""
  | Some case ->
      let n, s = current case in
      Printf.sprintf "now at %d: %s\n" n (show_statement s)
