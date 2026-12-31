(* A session that can be taken back, and kept in a file. *)

type t = {
  problem : Problem.problem;
  mutable session : Session.t;
  mutable past : (string * Session.t) list;      (* each operation, and the session before it. Latest first *)
}

let operations w = List.rev_map fst w.past

(* An operation is done on a copy, so a refusal leaves everything as it was. *)
type result =
  | Done of Session.event list
  | Nothing_new of Session.event list            (* it is told, and not kept *)
  | Refused of { told : Session.event list; why : string; split : Expr.statement option }

let one w text =
  let before = w.session in
  let after = Session.copy before in
  let result = Session.perform after text in
  let rec told l acc = if l == before.events then acc else match l with e :: r -> told r (e :: acc) | [] -> acc in
  let told = told after.events [] in
  match result with
  | Ok Session.Done ->
      w.past <- (text, before) :: w.past;
      w.session <- after;
      Done told
  | Ok Session.Nothing_new -> Nothing_new told
  | Error (why, split) ->
      (* only the operation itself still stands *)
      Refused { told = List.filteri (fun i _ -> i = 0) told; why; split }

let start ?(operations = []) problem =
  let w = { problem; session = Session.start problem; past = [] } in
  List.iter (fun o -> match one w o with
    | Refused { why; split; _ } -> File.refuse "`%s`, done before: %s" o (Session.refusal (why, split))
    | _ -> ()) operations;
  w

let undo w = match w.past with
  | [] -> None
  | (last, before) :: r -> w.past <- r; w.session <- before; Some last

(* Takes back that operation, counted from 1, and all after it. *)
let rec back w number = if List.length w.past >= number then (ignore (undo w); back w number)

(* Does the operations in turn, and stops at the first one refused. Gives what there
   is to show, and whether all were done. *)
let perform w text =
  let out = Buffer.create 500 in
  let all = String.split_on_char ';' text |> List.map String.trim |> List.filter (( <> ) "") in
  let rec go = function
    | [] -> true
    | "undo" :: r -> (
        match undo w with
        | None -> Buffer.add_string out "there is nothing to undo\n"; false
        | Some last -> Buffer.add_string out ("took back `" ^ last ^ "`, " ^ Session.standing w.session); go r)
    | o :: r -> (
        match one w o with
        | Done told | Nothing_new told -> Buffer.add_string out (Session.show_events told); go r
        | Refused { told; why; split } ->
            Buffer.add_string out (if told = [] then "> " ^ o ^ "\n" else Session.show_events told);
            Buffer.add_string out ("    " ^ Session.refusal (why, split) ^ "\n");
            if r <> [] then Buffer.add_string out (Printf.sprintf "    not done: %s\n" (String.concat "; " r));
            false) in
  let ok = go all in
  (Buffer.contents out, ok)

let mark = "# A work file of vivace-math. It is rewritten after each operation."

let to_text w =
  mark ^ "\n\n" ^ File.show_problem w.problem ^ "\noperations:\n"
  ^ String.concat "" (List.map (fun o -> "  " ^ o ^ "\n") (operations w))

let save path w = Out_channel.with_open_bin path (fun c -> output_string c (to_text w))

(* Opens a file with one problem in it, or the one asked for. *)
let load ?number path =
  let text = File.read_all path in
  let ps = match File.problems text, number with
    | [ p ], (None | Some 1) -> p
    | [], _ -> File.refuse "%s has no problem in it" path
    | l, Some n when n >= 1 && n <= List.length l -> List.nth l (n - 1)
    | l, _ -> File.refuse "%s has %d problems. Say which, by its number" path (List.length l) in
  let operations = match File.find "operations" ps with Some p -> File.lines p | None -> [] in
  (String.starts_with ~prefix:mark text, start ~operations (File.problem ps))
