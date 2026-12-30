(* A session that can be taken back, and kept in a file. *)

type t = { problem : Problem.problem; mutable done_ : string list; mutable session : Session.t }

let replay problem operations =
  let s = Session.start problem in
  List.iter (fun o -> match Session.perform s o with
    | Ok () -> ()
    | Error e -> File.refuse "`%s`, done before: %s" o (Session.refusal e)) operations;
  s

let start ?(operations = []) problem = { problem; done_ = operations; session = replay problem operations }

let again w =
  w.session <- replay w.problem w.done_;
  ignore (Session.output w.session)

(* Does the operations in turn, and stops at the first one refused. Gives what there
   is to show, and whether all were done. *)
let perform w text =
  let out = Buffer.create 500 in
  let all = String.split_on_char ';' text |> List.map String.trim |> List.filter (( <> ) "") in
  let rec go = function
    | [] -> true
    | "undo" :: r ->
        if w.done_ = [] then (Buffer.add_string out "there is nothing to undo\n"; false)
        else begin
          let last = List.nth w.done_ (List.length w.done_ - 1) in
          w.done_ <- List.filteri (fun i _ -> i < List.length w.done_ - 1) w.done_;
          again w;
          Buffer.add_string out ("took back `" ^ last ^ "`, " ^ Session.standing w.session);
          go r
        end
    | o :: r -> (
        match Session.perform w.session o with
        | Ok () ->
            Buffer.add_string out (Session.output w.session);
            if Operation.after "try " o = None then w.done_ <- w.done_ @ [ o ];
            go r
        | Error e ->
            let shown = Session.output w.session in
            (* only the first line, the operation itself, still stands *)
            Buffer.add_string out (match String.index_opt shown '\n' with Some i -> String.sub shown 0 (i + 1) | None -> "> " ^ o ^ "\n");
            Buffer.add_string out ("    " ^ Session.refusal e ^ "\n");
            if r <> [] then Buffer.add_string out (Printf.sprintf "    not done: %s\n" (String.concat "; " r));
            again w;
            false) in
  let ok = go all in
  (Buffer.contents out, ok)

let mark = "# A work file of vivace-math. It is rewritten after each operation."

let to_text w =
  mark ^ "\n\n" ^ File.show_problem w.problem ^ "\noperations:\n"
  ^ String.concat "" (List.map (fun o -> "  " ^ o ^ "\n") w.done_)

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
