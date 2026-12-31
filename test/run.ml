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
  session "Fractions that are squared" (equation "(x/(x - a) + a/(x + a))^2 = 1") [ "clear fractions" ];
  session "The unknown first in a factor, and a root taken at once" (equation "x^3 = a x")
    [ "collect; factor; set factors to 0; split on a >= 0; take square roots" ];
  session "A root of a fraction" (equation ~given:"let a, b be real numbers;suppose a > 0" "a x^2 = b") [ "divide by a; split on b >= 0; take square roots" ];
  session "What stands under a line under a root" (equation "sqrt(1/x) = 2") [ "square both sides; clear fractions; solve" ];
  session "A root that is what the other side is, or its opposite" (equation "sqrt(4x^2 - 4a x + a^2) = a - 2x") [ "expand; add 1" ];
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
  | T (l, inside) :: r when case l <> None -> (Option.get (case l), List.filter_map found inside) :: cells r
  | l -> [ (true_, List.filter_map found l) ]
(* What x has to meet. *)
and found (T (l, _)) = match l, Operation.after "every real x where " l with
  | "none", _ -> None | "every real x", _ -> Some true_ | _, Some w -> Some (s w) | _ -> Some (s l)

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
  List.map (fun (c, found) -> (c, List.map (function [ Problem.Is (x, v) ] -> equal (Name x) v | [ Any { where; _ } ] -> where | _ -> assert false) found)) l

(* The same solutions, at each value of what is given that keeps the roots exact: an x
   is in both or in neither. It is tried for many x and for every value found. *)
let same_answers names one two =
  let envs = List.fold_left (fun envs n -> List.concat_map (fun env -> List.map (fun v -> (n, v) :: env) Exact.points) envs) [ [] ] names in
  let tried = ref 0 in
  let ok = List.for_all (fun env ->
      let here cells = List.concat_map (fun (c, v) -> if Exact.truth env c then v else []) cells in
      match
        let one = here one and two = here two in
        let values = List.filter_map (function Apply ("equal", [ Name "x"; v ]) -> Some (Exact.value env v) | _ -> None) (one @ two) in
        List.for_all (fun x ->
            let within = List.exists (Exact.truth (("x", x) :: env)) in within one = within two) (values @ Exact.points)
      with b -> incr tried; b | exception Exact.Skip -> true) envs in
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
    let givens = List.map fst (Page.givens w) in
    let at n = if givens = [] then "" else Printf.sprintf ", at %d values of what is given" n in
    let ok, n = same_answers givens written found in
    expect ("the same answer as by operations" ^ at n) ok;
    if File.find "working" ps <> None then
    match Check.working p (match part "working" with T (l, _) :: _ as all when case l <> None -> Start (snd (Check.unknown p)) :: working all | l -> working l) with
    | answer, _ ->
        let ok, n = same_answers givens written (from_answer answer) in
        expect ("the file's own working is right, and gives that answer" ^ at n) ok
    | exception Check.Wrong why -> Printf.printf "note   the file's own working is not accepted yet: %s\n" why in
  solved "quadratic.math" 1 "split on a = 0; solve; complete the square; split on a <= 1; take square roots; solve";
  solved "two-equations.math" 1 "square both sides; collect; factor; set factors to 0; solve";
  solved "two-equations.math" 2 "collect; factor; set factors to 0; solve";
  solved "equations.math" 1 "split on a = 1; split on b = 0; solve";
  solved "equations.math" 2 "collect; factor; set factors to 0; split on a >= 0; take square roots";
  solved "equations.math" 3 "split on x >= 0; square both sides; collect; complete the square; split on 1 + 4a >= 0; take square roots; solve; split on a <= 0";
  solved "equations.math" 4 "clear fractions; collect; split on a = 0; solve; complete the square; take square roots; solve";
  solved "equations.math" 5 "clear fractions; collect; split on a >= -4; take square roots; split on a = 0";
  solved "equations.math" 6 "clear fractions; collect; split on a = 0; solve";
  solved "equations.math" 7 "split on a - 2x >= 0";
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

(* {1 The page}

   What it is given to show. How it looks is tested in a browser (test/page.js). *)

let page () =
  title "The page: how mathematics is set";
  let set text = print_endline (text ^ "\n  " ^ Mathml.show (s text)) in
  List.iter set [ "a x^2 + 2x + 1 = 0"; "x = (-1 - sqrt(1 - a))/a"; "(x - 1/2)^2 != a/4"; "2*3 <= x"; "a = 0 and x > 1" ];
  print_endline ("  " ^ Mathml.message names ("this needs " ^ Text.said (s "x - 2 != 0") ^ ", <b> & so"));
  title "The page: the parts that can be pointed at";
  let w = equation "x^2/(x - a) + sqrt(x + 1) = 2a x" in
  let texts w at = match Page.offers w at with
    | O [ ("part", part); ("offers", L l) ] ->
        let text = function Page.O (("text", S t) :: _) | O (_ :: ("text", S t) :: _) -> t | _ -> "nothing" in
        text part ^ ": " ^ String.concat ", " (List.map text l)
    | _ -> "?" in
  List.iter (fun at -> print_endline (at ^ " is " ^ texts w (Some at))) [ "0.0"; "0.0.0"; "0.0.0.1"; "0.0.0.1.1"; "0.0.1"; "0.0.1.0"; "0.1"; "0.1.0.1"; "0.7" ];
  let in_all text = let w = equation text in print_endline (text ^ ": " ^ String.concat ", " (List.map Operation.show (Offer.offers w.session None))) in
  in_all "x^2 = a + 1"; in_all "x^2 = x + a"; in_all "sqrt(x + a) = x";
  (* every part shown is the part it says it is *)
  let _, now = Session.current (Option.get (Session.open_case w.session.root)) in
  let html = Mathml.show ~at:"0" now in
  let rec places from = match String.index_from_opt html from '"' with
    | None -> [] | Some i -> let j = String.index_from html (i + 1) '"' in String.sub html (i + 1) (j - i - 1) :: places (j + 1) in
  let ok = List.for_all (fun at -> match Page.place at with
      | Some (0, path) -> (match Offer.part now path with
          | Some e ->
              let whole = Mathml.show ~at e in
              let n = String.length html and k = String.length whole in
              let rec inside i = i + k <= n && (String.sub html i k = whole || inside (i + 1)) in inside 0
          | None -> false)
      | _ -> false) (places 0) in
  expect (Printf.sprintf "each of the %d places leads to the part that is shown there" (List.length (places 0))) ok;
  title "The page: trying an operation changes nothing";
  let before = Work.to_text w and events = w.session.events in
  let came = List.map (fun o -> Page.preview w o) [ "clear fractions"; "divide by a"; "split on a = 0"; "expand"; "nonsense" ] in
  List.iter (function
    | Page.O (("came", S c) :: r) ->
        print_endline ("  " ^ c ^ (match List.assoc_opt "gives" r, List.assoc_opt "split" r with
          | Some (O (_ :: ("text", S t) :: _)), _ -> ": " ^ t | _, Some (O (_ :: ("text", S t) :: _)) -> ", split on " ^ t | _ -> ""))
    | _ -> print_endline "  ?") came;
  expect "the session is as it was" (Work.to_text w = before && w.session.events == events);
  title "The page: what is found before every case is closed";
  let w = equation "a x^2 + 2x + 1 = 0" in
  let show () = Page.found w.session |> List.map (fun (c, l) -> Text.show c ^ ": " ^ string_of_int (List.length l)) |> String.concat "; " |> print_endline in
  ignore (Work.perform w "split on a = 0; solve; complete the square; split on a <= 1"); show ();
  ignore (Work.perform w "take square roots; solve"); show ();
  Work.back w 3;
  expect "going back to before the third operation leaves two" (Work.operations w = [ "split on a = 0"; "solve" ]);
  title "The page: curves";
  let curve env text lo hi =
    let c = Plane.curve env "x" (Text.value names text) lo hi in
    let ends r = Printf.sprintf "%.3f to %.3f" (fst (List.hd r)) (fst (List.nth r (List.length r - 1))) in
    Printf.printf "%s: %s%s\n" text (String.concat ", " (List.map ends c.runs))
      (String.concat "" (List.map (fun (x, y) -> Printf.sprintf ". A hole at (%.3f, %.3f)" x y) c.holes)) in
  curve [] "x^2" (-2.) 2.;
  curve [] "sqrt(x + 1)" (-3.) 3.;
  curve [ ("a", 0.5) ] "1/(x - a)" (-2.) 2.;
  curve [] "(x^2 - 4)/(x - 2)" (-5.) 5.;
  curve [] "1/(x^2 + 1)" (-5.) 5.;
  curve [ ("a", 1.) ] "1/x + 1/(x - 2)" (-4.) 6.;
  curve [] "sqrt(-1 - x^2)" (-2.) 2.;
  let changes env x text = Printf.printf "%s changes at %s = %s\n" text x (String.concat ", " (List.map (Printf.sprintf "%.6g") (Plane.changes env x (s text) (-5.) 5.))) in
  changes [ ("b", 0.) ] "a" "b = 0";
  changes [ ("b", 0.) ] "a" "a b = 0";
  changes [] "a" "sqrt(a^2) = a";
  changes [] "a" "1 + 4a >= 0"; changes [] "a" "a^2 != 4"; changes [ ("b", 2.) ] "a" "a b <= 1"; changes [] "a" "a^2 > 0"; changes [] "a" "3a = 1";
  title "The page: what a problem says of its picture";
  let view lines = match Plane.view [ ("a", Real) ] "x" lines with
    | None -> print_endline "nothing"
    | Some v -> Printf.printf "%s, from %g to %g%s\n" (String.concat " and " (List.map Text.show v.curves)) v.from v.upto
                  (String.concat "" (List.map (fun (n, a, b) -> Printf.sprintf ", %s from %g to %g" n a b) v.moves))
    | exception File.Refused why -> print_endline ("refused: " ^ why) in
  view [ "plane: sqrt(x + a) and x, against x, for x from -8 to 1/2"; "marks: the solutions"; "moves: a from -2 to 2" ];
  view [ "plane: a x against a, for a from 0 to 1" ];
  view [ "plane: x against x, for x from -1 to 1"; "moves: b from 0 to 1" ];
  view [ "space: x" ];
  title "The page: a question of one's own";
  print_string (Page.question ~x:"x" ~suppose:[ "k > 0" ] "k x^2 = sqrt(m)");
  let own text = match Page.open_ (Page.question ~x:"x" ~suppose:[] text) 1 with
    | _ -> print_endline (text ^ ": read") | exception (Text.Refused why | File.Refused why | Check.Wrong why) -> print_endline ("refused: " ^ why) in
  List.iter own [ "a x = 1"; "ax = 1"; "x^2 + 1"; "3 = 4"; "1/2x = 3" ]

let () =
  sessions ();
  refusals ();
  checker ();
  example_files ();
  page ();
  Printf.printf "\n%s\n" (if !failed = 0 then "all as expected" else Printf.sprintf "%d WRONG" !failed);
  if !failed > 0 then exit 1
