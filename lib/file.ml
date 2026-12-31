(* Problem files (examples/README.md). Read so far: `given:` with real numbers and
   what is supposed, and `find: every real x where ...`. The other parts of a file
   are left alone. A work file also has `operations:`, those done so far. *)

open Expr
open Problem

exception Refused of string
let refuse fmt = Printf.ksprintf (fun s -> raise (Refused s)) fmt

type part = { name : string; first : string; body : string list }

let read_all path = In_channel.with_open_bin path In_channel.input_all

let strip_comment line = match String.index_opt line '#' with Some i -> String.sub line 0 i | None -> line

(* Parts start at the left edge, as `find: ...`. What is under one is indented. *)
let parts text =
  String.split_on_char '\n' text |> List.map strip_comment
  |> List.fold_left (fun acc line ->
         if String.trim line = "" then acc
         else if line.[0] = ' ' || line.[0] = '\t' then
           match acc with
           | [] -> refuse "%s: a file starts with `problem:`" (String.trim line)
           | p :: r -> { p with body = p.body @ [ line ] } :: r
         else match String.index_opt line ':' with
           | Some i ->
               { name = String.trim (String.sub line 0 i);
                 first = String.trim (String.sub line (i + 1) (String.length line - i - 1)); body = [] } :: acc
           | None -> refuse "%s: a part of a file starts with its name and a colon" (String.trim line)) []
  |> List.rev

(* The parts of each problem in a file. *)
let problems text =
  List.fold_left (fun acc p ->
      if p.name = "problem" then [ p ] :: acc
      else match acc with q :: r -> (q @ [ p ]) :: r | [] -> refuse "a file starts with `problem:`") [] (parts text)
  |> List.rev

let find name ps = List.find_opt (fun p -> p.name = name) ps
let lines p = List.map String.trim ((if p.first = "" then [] else [ p.first ]) @ p.body)

let ends s suffix =
  let n = String.length s and k = String.length suffix in
  if n > k && String.sub s (n - k) k = suffix then Some (String.trim (String.sub s 0 (n - k))) else None

let is_name s = s <> "" && Text.is_letter s.[0] && String.for_all (fun c -> Text.is_letter c || Text.is_digit c || c = '_') s

let read_given names line =
  match Operation.after "let " line, Operation.after "suppose " line with
  | Some rest, _ -> (
      let named = match ends rest " be a real number", ends rest " be real numbers" with
        | Some n, _ -> [ n ] | _, Some l -> List.map String.trim (String.split_on_char ',' l)
        | None, None -> refuse "%s: only `let a be a real number` and `let a, b be real numbers` are read so far" line in
      List.iter (fun n ->
          if not (is_name n) then refuse "%s: %s is not a name" line n;
          if List.mem n [ "and"; "or"; "not"; "none"; "sqrt" ] then refuse "%s: %s has a meaning already" line n;
          if List.mem_assoc n names then refuse "%s: %s is declared already" line n) named;
      List.map (fun n -> Let_be (n, Real)) named)
  | None, Some s -> [ Suppose (Text.statement names s) ]
  | None, None -> refuse "%s: only `let` and `suppose` are read so far" line

let declared = List.filter_map (function Let_be (n, t) -> Some (n, t) | Suppose _ -> None)

let problem ps =
  let text name = match find name ps with Some p -> String.concat " " (lines p) | None -> "" in
  let given = match find "given" ps with
    | None -> []
    | Some p -> List.fold_left (fun g l -> g @ read_given (declared g) l) [] (lines p) in
  let question = match Operation.after "every real " (text "find") with
    | Some rest -> (
        let ws = Operation.words rest in
        match ws with
        | x :: "where" :: s when is_name x ->
            if List.mem_assoc x (declared given) then refuse "%s is given, so it cannot also be what is looked for" x;
            Find { unknowns = [ (x, Real) ]; where = Text.statement (declared given @ [ (x, Real) ]) (String.concat " " s); wanted = Every }
        | _ -> refuse "find: write `every real x where` and an equation")
    | None -> refuse "%s: only `find: every real x where ...` is read so far" (text "problem") in
  (match question with
   | Find { where; _ } when List.exists (function Apply ("equal", _) -> false | _ -> true) (options where) ->
       refuse "%s: only an equation can be solved so far, or several joined by `or`" (Text.show where)
   | _ -> ());
  { title = text "problem"; of_type = text "type"; given; question }

let show_problem p =
  let b = Buffer.create 200 in
  let add fmt = Printf.ksprintf (fun s -> Buffer.add_string b (s ^ "\n")) fmt in
  add "problem: %s" p.title;
  if p.of_type <> "" then add "type: %s" p.of_type;
  if p.given <> [] then add "\ngiven:";
  List.iter (fun g -> add "  %s" (Text.plain (Session.show_given g))) p.given;
  let x, where = Check.unknown p in
  add "\nfind: every real %s where %s" x (Text.show where);
  Buffer.contents b
