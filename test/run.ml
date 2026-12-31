(* The tests. What they print is compared with run.expected. *)

open Vivace_mathematics
open Expr

let title s = Printf.printf "\n=== %s\n\n" s
let failed = ref 0
let expect what ok = if not ok then incr failed; Printf.printf "%s  %s\n" (if ok then "ok   " else "WRONG") what

(* {1 Sessions} *)

let session name w lines =
  title name;
  print_string (Session.shown w.Work.session);
  List.iter (fun l -> print_string (fst (Work.perform w l))) lines

let example ?number file = snd (Work.load ?number ("../examples/" ^ file))
let asked text = Work.start (File.problem (List.hd (File.problems text)))
let equation ?(given = "let a be a real number") q =
  asked (Printf.sprintf "problem: %s\ngiven:\n  %s\nfind: every real x where %s" q (String.concat "\n  " (String.split_on_char ';' given)) q)

let sessions () =
  session "Quadratic" (example "quadratic.math")
    [ "divide both sides by a"; "split on a = 0"; "subtract 1; divide by 2"; "complete the square in x"; "take square roots";
      "split on a <= 1"; "take square roots; subtract 1; divide by a" ];
  session "Two equations, 1: squaring adds a solution" (example ~number:1 "two-equations.math")
    [ "square both sides; collect; factor; set factors to 0; solve" ];
  session "The same, with the cases first" (example ~number:1 "two-equations.math")
    [ "split on x < 0"; "square both sides; collect; factor; set factors to 0; solve" ];
  session "Two equations, 2: dividing would lose a solution" (example ~number:2 "two-equations.math")
    [ "divide by x"; "split on x = 0; divide by x" ];
  session "Fractions, and a value that is not allowed" (equation "x/(x - 1) + a/x = 1/(x (x - 1))")
    [ "clear fractions"; "collect; factor; set factors to 0; solve"; "split on a = -1"; "split on a = -2" ];
  session "The unknown goes away" (equation "a (x + 1) = 2x + a")
    [ "collect; factor"; "set factors to 0"; "split on a = 2"; "set factors to 0" ];
  session "No case for what cannot be" (equation ~given:"let a, b be real numbers;suppose a > b" "a x + 1 = b x")
    [ "split on a = b"; "solve" ];
  session "One of several, and taking back" (equation "(x - a)(2x + 1) = 0")
    [ "set factors to 0; on 2: subtract 1"; "on 3: add 1"; "undo; solve" ];
  session "What the question needs of a given" (equation "x = 1 + sqrt(a)") [];
  session "Two unknown sizes in one square" (equation "(x + a)^2 = 9") [ "take square roots; solve"; "add 1" ];
  session "A root and a line, starting with where the line is below 0" (equation "sqrt(x + 4) = 2x + a")
    [ "split on 2x + a < 0"; "square both sides; collect; complete the square; take square roots";
      "split on a <= 65/8; take square roots; solve"; "split on a >= 8" ];
  (* a = -1 is impossible only because no x goes with it, so it is still a case of the answer *)
  session "A case with no solution that is found late" (equation "sqrt((a + 1) x - 2) = 1 - a")
    [ "square both sides; solve"; "split on a = -1"; "split on a <= 1" ];
  (* found by the agents of trials/operations-1 *)
  session "A split is for the whole case" (equation "x^2 (x^2 - a) = 0")
    [ "set factors to 0"; "on 2: split on a >= 0"; "on 1: try 0"; "on 1: on 2: add a" ];
  session "What a root equals must not be below 0" (equation "sqrt(2x + a) = x - 1")
    [ "square both sides; collect; complete the square; split on a >= -3; take square roots; solve"; "split on a <= -2" ];
  session "A known value is put in, and what changes nothing is left out" (equation "a/(x - 2) = x + 2")
    [ "clear fractions; expand; collect; complete the square"; "split on a >= -4; take square roots; split on a = 0" ];
  session "Always, for one value" (equation "x/(x - a) + a/(x + a) = 1") [ "clear fractions; collect; split on a = 0; solve" ];
  session "Squaring first, and what to split on instead" (equation "sqrt(4x^2 - 4a x + a^2) = a - 2x")
    [ "square both sides"; "undo; split on a - 2x >= 0" ];
  session "A dropped alternative with a root in it" (equation "sqrt(3x) = 2x - 2")
    [ "split on 2x - 2 >= 0; square both sides; collect; complete the square; take square roots; solve" ];
  session "Small mistakes in typing" (equation "x^2 = 4")
    [ "devide by 2"; "add"; "add b"; "add 1/2x"; "split on x"; "split on x = 1 or x = 2"; "divide by 0"; "take square roots" ]

(* {1 Problems that are refused} *)

let refusals () =
  title "Refused before the start";
  List.iter (fun (given, q) ->
      Printf.printf "%-34s %s\n" q
        (match equation ~given q with
         | _ -> incr failed; "NOT REFUSED"
         | exception (File.Refused s | Text.Refused s | Check.Wrong s) -> s))
    [ ("let a be a real number", "a x^2 < 4"); ("let a be a real number", "ax = 1"); ("let a be a real number", "1/2x = 3");
      ("let a be a real number", "x = y"); ("let x be a real number", "x = 1"); ("let a be a real number", "x = 1.5");
      ("let a be a real number;suppose a > 1;suppose a < 0", "x = a"); ("let a be a real number;suppose 1/a > 1", "x = a");
      ("let a be a positive number", "x = a"); ("let a be a real number", "x^(1/2) = a"); ("let a be a real number", "2^3^2 = x") ];
  List.iter (fun f -> match example ~number:1 f with
    | _ -> incr failed; Printf.printf "%s: NOT REFUSED\n" f
    | exception (File.Refused s | Text.Refused s | Check.Wrong s) -> Printf.printf "%s: %s\n" f s)
    [ "sets.math"; "open-box.math" ]

(* {1 The checker by itself} *)

let names = [ ("a", Real); ("b", Real); ("x", Real) ]
let s = Text.statement names

let checker () =
  title "What follows, and what does not";
  let follows facts goal = expect (Printf.sprintf "%s |- %s" (String.concat ", " facts) goal) (Check.holds (List.map s facts) (s goal)) in
  let does_not facts goal = expect (Printf.sprintf "%s |- %s is not accepted" (String.concat ", " facts) goal) (not (Check.holds (List.map s facts) (s goal))) in
  follows [ "a != 1"; "a != -1" ] "a^2 - 1 != 0";
  follows [ "a > 1" ] "a^2 > 1";
  follows [] "a^2 + a + 1 > 0";
  follows [] "a^2 + b^2 >= 2a b";
  follows [ "a > 0"; "b > 0" ] "a b > 0";
  follows [ "a = 2" ] "sqrt(a + 2) = 2";
  follows [] "sqrt(5) > 2";
  follows [ "a < 0" ] "1/a < 0";
  does_not [] "1/a != 0";
  does_not [] "a^2 > 0";
  does_not [ "a >= 0" ] "a > 0";
  does_not [] "sqrt(a) >= 0";
  does_not [ "a > b" ] "a^2 > b^2";
  does_not [] "sqrt(a^2) = a";
  title "Steps that are wrong, or less than they say";
  let step facts before after wanted =
    let r = match Check.relation (List.map s facts) (s before) (s after) with
      | Some Same -> "same" | Some May_add -> "may add" | Some May_lose -> "may lose" | None -> "not confirmed" in
    expect (Printf.sprintf "%s%s, then %s: %s" (match facts with [] -> "" | l -> String.concat ", " l ^ ": ") before after r) (r = wanted) in
  step [] "a x = a" "x = 1" "may lose";
  step [ "a != 0" ] "a x = a" "x = 1" "same";
  step [] "x^2 = 3x" "x = 3" "may lose";
  step [ "x + 6 >= 0" ] "sqrt(x + 6) = x" "x + 6 = x^2" "may add";
  step [ "x + 6 >= 0"; "x >= 0" ] "sqrt(x + 6) = x" "x + 6 = x^2" "same";
  step [] "x^2 = 4" "x = 2" "may lose";
  step [] "x^2 = 4" "x = 2 or x = -2" "same";
  step [] "2x = 4" "x = 3" "not confirmed";
  step [] "(x - 1)(x - 2) = 6" "x - 1 = 6 or x - 2 = 6" "not confirmed";
  step [] "(x + 1)^2 = 4" "x^2 + 1 = 4" "not confirmed";
  title "A case that is left out";
  (* for a = 0 there is no x with a x > 0. The answer has to say so *)
  let p = File.problem (List.hd (File.problems "problem: p\ngiven:\n  let a be a real number\nfind: every real x where x = a")) in
  let inside : Problem.working = [ Cases [ (s "a = 0", []); (s "a != 0", []) ] ] in
  (match Check.working p [ Start (s "x = a"); Cases [ (s "a x > 0", inside); (s "a x <= 0", []) ] ] with
   | Solutions cells, _ ->
       List.iter (fun a -> expect (Printf.sprintf "a = %d is in just one case" a)
         (List.length (List.filter (fun (c, _) -> Exact.truth [ ("a", Q.int a) ] c) cells) = 1)) [ -1; 0; 1 ]);
  title "Evidence that is not good";
  let known = Signs.of_facts [ s "a >= 0" ] in
  let one l = [ (Q.one, l) ] in
  expect "a sum that is not 0" (not (Signs.impossible known (one [])));
  expect "nothing in it is above 0" (not (Signs.impossible (Signs.is_0 (Poly.letter (Name "a"))) [ (Q.one, [ Known 0 ]); (Q.one, [ Known 1 ]) ]));
  expect "a number below 0 in front" (not (Signs.impossible [] [ (Q.one, []); (Q.int (-1), []) ]));
  expect "a root nobody spoke of" (not (Signs.impossible [] [ (Q.one, []); (Q.one, [ Root (sqrt (Name "a")) ]) ]))

(* {1 The example files}

   Their answers and their working are read here and given to the checker, and the
   answers found by operations are compared with them at many values. *)

type tree = T of string * tree list

let trees lines =
  let depth l = let rec go i = if i < String.length l && l.[i] = ' ' then go (i + 1) else i in go 0 in
  let rec under d = function
    | l :: r when depth l > d ->
        let inside, r = under (depth l) r in
        let rest, r = under d r in
        (T (String.trim l, inside) :: rest, r)
    | r -> ([], r) in
  fst (under 0 lines)

let case t = Option.map (fun c -> s (String.sub c 0 (String.length c - 1))) (Operation.after "when " t)

let rec cells = function
  | [] -> []
  | T (l, inside) :: r when case l <> None -> (Option.get (case l), List.filter_map (function T ("none", _) -> None | T (l, _) -> Some (s l)) inside) :: cells r
  | l -> [ (true_, List.filter_map (function T ("none", _) -> None | T (l, _) -> Some (s l)) l) ]

let rec working l : Problem.working =
  match l with
  | [] -> []
  | T (l, _) :: _ as all when case l <> None ->
      [ Cases (List.map (function T (l, inside) -> (Option.get (case l), List.filter (function Problem.Start _ -> false | _ -> true) (working inside))) all) ]
  | T (l, _) :: r ->
      let step relation t = Problem.Step { relation; gives = (if t = "none" then false_ else s t); by = { rule = ""; cites = [] } } :: working r in
      match Operation.after "same: " l, Operation.after "may add: " l, Operation.after "may lose: " l with
      | Some t, _, _ -> step Same t | _, Some t, _ -> step May_add t | _, _, Some t -> step May_lose t
      | _ -> if String.starts_with ~prefix:"try" l then working r else Start (s l) :: working r

let show_cells l = String.concat "; " (List.map (fun (c, v) -> Text.show c ^ ": " ^ if v = [] then "none" else String.concat ", " (List.map Text.show v)) l)
let from_answer (Problem.Solutions l) =
  List.map (fun (c, found) -> (c, List.map (function [ Problem.Is (x, v) ] -> equal (Name x) v | _ -> assert false) found)) l

(* The same solutions, at each value of a that keeps the roots exact. *)
let same_answers one two =
  let tried = ref 0 in
  let ok = List.for_all (fun a ->
      let env = [ ("a", a) ] in
      let at cells = List.concat_map (fun (c, v) -> if Exact.truth env c then List.map (function Apply (_, [ _; v ]) -> Exact.value env v | _ -> assert false) v else []) cells
                     |> List.sort_uniq Q.compare in
      match at one = at two with b -> incr tried; b | exception Exact.Skip -> true) Exact.points in
  (ok, !tried)

let example_files () =
  title "The example files, by the checker";
  let solved file number operations =
    let ps = List.nth (File.problems (File.read_all ("../examples/" ^ file))) (number - 1) in
    let p = File.problem ps in
    let part name = trees (Option.get (File.find name ps)).body in
    let written = cells (part "answer") in
    let w = Work.start p in
    let _, done_ = Work.perform w operations in
    let found = from_answer (fst (Check.working p (Session.whole w.session))) in
    Printf.printf "%s, %d. The file's answer: %s\n" file number (show_cells written);
    expect "the operations go through, and every case is closed" (done_ && Session.open_case w.session.root = None);
    let ok, n = same_answers written found in
    expect (Printf.sprintf "the same answer as by operations, at %d values of a" n) ok;
    match Check.working p (match part "working" with T (l, _) :: _ as all when case l <> None -> Start (snd (Check.unknown p)) :: working all | l -> working l) with
    | answer, _ ->
        let ok, n = same_answers written (from_answer answer) in
        expect (Printf.sprintf "the file's own working is right, and gives that answer, at %d values of a" n) ok
    | exception Check.Wrong why -> Printf.printf "note   the file's own working is not accepted yet: %s\n" why in
  solved "quadratic.math" 1 "split on a = 0; solve; complete the square; split on a <= 1; take square roots; solve";
  solved "two-equations.math" 1 "square both sides; collect; factor; set factors to 0; solve";
  solved "two-equations.math" 2 "collect; factor; set factors to 0; solve";
  title "What the example files say must be refused";
  let quadratic = [ s "a x^2 + 2x + 1 = 0" ] and v = Text.value names in
  let verdict facts asked x = match Check.solution "x" facts asked true (v x) with
    | Kept -> "kept" | Dropped q -> "fails: " ^ Text.show q | Unsettled q -> "not settled: " ^ Text.show q in
  let shown what got wanted = expect (what ^ ": " ^ got) (got = wanted) in
  shown "the formula, for every a" (verdict [] quadratic "(-1 + sqrt(1 - a))/a") "not settled: 1 - a >= 0";
  shown "the formula, for every a up to 1" (verdict [ s "a <= 1" ] quadratic "(-1 + sqrt(1 - a))/a") "not settled: a != 0";
  shown "the formula, for every a but 0" (verdict [ s "a != 0" ] quadratic "(-1 + sqrt(1 - a))/a") "not settled: 1 - a >= 0";
  expect "without its first case, the answer says nothing of a = 0"
    (List.for_all (fun c -> Check.fails [ s "a = 0" ] (s c)) [ "a <= 1 and a != 0"; "a > 1" ]);
  let rooted = [ s "x + 6 >= 0"; s "sqrt(x + 6) = x" ] in
  shown "x = -2 for sqrt(x + 6) = x" (verdict [] rooted "-2") "fails: sqrt(x + 6) = x";
  shown "x = 0 for x^2 = 3x, which was left out" (verdict [] [ s "x^2 = 3x" ] "0") "kept"

let () =
  sessions ();
  refusals ();
  checker ();
  example_files ();
  Printf.printf "\n%s\n" (if !failed = 0 then "all as expected" else Printf.sprintf "%d WRONG" !failed);
  if !failed > 0 then exit 1
