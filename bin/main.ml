open Vivace_mathematics

let usage = {|Finds the solutions of a problem step by step. You choose the operations, and
the tool works out each step and checks it.

  vivace-math new WORK FILE [N]     starts a work file from a problem file, or from its Nth problem
  vivace-math do WORK "OPERATIONS"  does one or more operations, with ; between them
  vivace-math show WORK             shows everything so far
  vivace-math solve FILE [N]        the same by typing, one line at a time. Saves nothing
  vivace-math help                  this, and the operations

Operations:
|}

let fail s = print_endline s; exit 1

let number = function [] -> None | n :: _ -> (match int_of_string_opt n with Some n -> Some n | None -> fail (n ^ " is not a number"))

let typing path n =
  let _, w = Work.load ?number:n path in
  let person = Unix.isatty Unix.stdin in
  print_string (Session.output w.session);
  let rec go () =
    if person then (print_string "? "; flush stdout);
    match input_line stdin with
    | exception End_of_file -> ()
    | "quit" -> ()
    | "help" -> print_endline Operation.help; go ()
    | "show" -> print_string (Session.output (Work.replay w.problem w.done_)); go ()
    | line -> print_string (fst (Work.perform w (File.strip_comment line))); go () in
  go ()

let () =
  try
    match List.tl (Array.to_list Sys.argv) with
    | "new" :: work :: file :: rest ->
        if Sys.file_exists work then fail (work ^ " is there already");
        let _, w = Work.load ?number:(number rest) file in
        Work.save work w;
        print_string (Session.output w.session)
    | [ "do"; work; operations ] ->
        let ours, w = Work.load work in
        if not ours then fail (work ^ " is not a work file. Start one with `new`");
        ignore (Session.output w.session);
        let shown, ok = Work.perform w operations in
        Work.save work w;
        print_string shown;
        if not ok then exit 1
    | [ "show"; work ] ->
        let _, w = Work.load work in
        print_string (Session.output w.session)
    | "solve" :: file :: rest -> typing file (number rest)
    | [ "help" ] | [] -> print_endline (usage ^ Operation.help)
    | _ -> fail "not a command. `vivace-math help` lists them"
  with
  | File.Refused s | Text.Refused s | Check.Wrong s | Expr.Ill_typed s | Sys_error s -> fail ("refused: " ^ s)
  | Algebra.Refused (s, _) | Poly.No_value s | Poly.Not_algebra s -> fail ("refused: " ^ s)
