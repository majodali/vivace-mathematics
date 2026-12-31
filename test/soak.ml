(* Tries to catch the checker, or an operation, being wrong. Everything the checker
   accepts is tried at many exact values, by arithmetic that shares nothing with it
   but q.ml.

     soak.exe SEED COUNT            the checker, on random steps and facts
     soak.exe SEED COUNT problems   random problems, solved by taking every split that
                                    is offered; each with its answer, for other tools *)

open Vivace_mathematics
open Expr

open Exact

let pick l = List.nth l (Random.int (List.length l))
let number () = real (pick [ -3; -2; -1; 0; 1; 1; 2; 3; 4 ])
let rec expression depth =
  if depth = 0 then pick [ Name "x"; Name "x"; Name "a"; number (); number () ]
  else
    let e () = expression (depth - 1 - Random.int 2 |> max 0) in
    match Random.int 12 with
    | 0 | 1 | 2 -> O.(e () + e ()) | 3 | 4 -> O.(e () - e ()) | 5 | 6 | 7 -> O.(e () * e ())
    | 8 -> O.(e () / e ()) | 9 -> power (e ()) 2 | 10 -> sqrt (e ()) | _ -> neg (e ())
let comparison d =
  let a = expression d and b = expression d in
  pick [ equal a b; not_ (equal a b); less a b; at_most a b; less b a; at_most b a ]
let simple_fact () =
  let l = pick [ Name "a"; Name "x"; O.(Name "x" - Name "a"); O.(real 1 - Name "a"); O.(Name "a" + Name "x") ] and r = number () in
  pick [ equal l r; not_ (equal l r); not_ (equal l r); less l r; at_most l r; less r l; at_most r l ]

(* An equation near the one given: often the same, often not quite. *)
let near = function
  | Apply ("equal", [ a; b ]) ->
      let k = pick [ number (); Name "a"; Name "x"; expression 1 ] in
      pick [
        equal O.(a + k) O.(b + k); equal O.(a * k) O.(b * k); equal O.(a / k) O.(b / k); equal b a;
        equal (power a 2) (power b 2); either (equal a b) (equal k (real 0)); equal O.(a + k) b;
        equal O.((a - b) * k) (real 0); equal O.((a - b) * (a + b)) (real 0); either (equal a b) (equal a (neg b));
        equal (power a 2) b; equal a (sqrt b); equal (sqrt a) (sqrt b); equal O.(a - b) (real 0); equal O.(k * a) O.(k * b) ]
  | s -> s

let try_checker count =
  let steps = ref 0 and followed = ref 0 and wrong = ref 0 in
  let report what = incr wrong; print_endline ("WRONG " ^ what) in
  let show l = String.concat " and " (List.map Text.show l) in
  (* where the facts hold, and all that is owed has a value *)
  let at facts f = List.iter (fun env ->
      try if List.for_all (fun s -> List.for_all (truth env) (owes s) && truth env s) facts then f env with No_value | Skip | Q.Too_large -> ()) grid in
  for _ = 1 to count do
    let facts = List.init (Random.int 4) (fun _ -> if Random.int 4 = 0 then comparison 1 else simple_fact ()) in
    let ok = try List.fold_left (fun b f -> if Check.not_shown b f = None then b @ [ f ] else b) [] facts with _ -> [] in
    let goal = comparison (1 + Random.int 2) in
    if (try Check.holds ok goal with Q.Too_large -> false) then begin
      incr followed;
      at ok (fun env -> match truth env goal with
        | true -> () | false -> report (show ok ^ " |- " ^ Text.show goal)
        | exception No_value -> report (show ok ^ " |- " ^ Text.show goal ^ " (no value)"))
    end;
    let before = equal (expression 2) (expression 1) in
    let before = if Random.int 5 = 0 then either before (equal (expression 1) (expression 1)) else before in
    let after = match before with Apply ("or", [ a; b ]) -> either (near a) b | s -> near s in
    let ok = ok @ (try List.filter (fun o -> Check.not_shown ok o = None && not (Check.contradictory (ok @ [ o ]))) (owes before) with _ -> []) in
    match if Check.not_shown ok before = None && Check.not_shown ok after = None then Check.relation ok before after else None with
    | exception (Q.Too_large | Poly.No_value _ | Poly.Not_algebra _) -> ()
    | None -> ()
    | Some r ->
        incr steps;
        at ok (fun env -> match truth env before, truth env after with
          | b, a when (b && not a && r <> Problem.May_lose) || (a && not b && r <> Problem.May_add) ->
              report (show ok ^ " : " ^ Text.show before ^ " => " ^ Text.show after)
          | _ -> () | exception No_value -> report (show ok ^ " : " ^ Text.show before ^ " => " ^ Text.show after ^ " (no value)"))
  done;
  Printf.printf "%d tried: %d statements and %d steps accepted, %d wrong\n" count !followed !steps !wrong;
  if !wrong > 0 then exit 1

(* {1 Problems} *)

let coefficient () = pick [ real 1; real 1; real 2; real 3; real (-1); real (-2); Name "a"; Name "a"; O.(Name "a" + real 1); O.(Name "a" - real 2) ]
let constant () = pick [ real 0; real 1; real (-2); real 3; real (-6); real 4; Name "a"; O.(real 1 - Name "a") ]
let question () =
  let x = Name "x" in
  let linear () = O.(coefficient () * x + constant ()) in
  match Random.int 9 with
  | 0 -> equal (linear ()) (linear ())
  | 1 | 2 -> equal O.(coefficient () * power x 2 + coefficient () * x + constant ()) (constant ())
  | 3 -> equal (sqrt (linear ())) (linear ())
  | 4 -> equal O.(linear () / (x - constant ())) (constant ())
  | 5 -> equal O.((x - constant ()) * (x - constant ()) * (x - real 1)) (real 0)
  | 6 -> equal O.(real 1 / x + real 1 / (x + constant ())) (constant ())
  | 7 -> equal (sqrt (linear ())) (constant ())
  | _ -> equal (power (linear ()) 2) (constant ())

let plan = [ "solve"; "set factors to 0"; "factor"; "take square roots"; "clear fractions"; "complete the square"; "collect"; "square both sides"; "expand" ]

let finished w = Session.open_case w.Work.session.root = None

(* Takes whatever operation goes, and every split offered. Where a root equals something
   else, the sign of that is split on before squaring. *)
let solve problem =
  let w = Work.start problem in
  let rec go n seen =
    if finished w then true
    else if n = 0 then false
    else begin
      let here, facts = match Session.open_case w.session.root with
        | Some c -> (snd (Session.current c), c.facts) | None -> (true_, []) in
      (* the last split offered, which is for the case now open *)
      let offered told =
        List.fold_left (fun last -> function Session.Said { split = Some s; back = None; _ } -> Some s | _ -> last) None told in
      (* does it, and then every split that is offered *)
      let rec act times o =
        let split, ok = match Work.one w o with
          | Done told -> (offered told, true) | Nothing_new _ -> (None, false) | Refused { split; _ } -> (split, false) in
        match split with
        | Some s when times > 0 && not (finished w) -> act (times - 1) ("split on " ^ Text.show s) || ok
        | _ -> ok in
      let root = function Apply ("sqrt", [ u ]) -> mentions "x" u | _ -> false in
      let hand = match here with
        | Apply ("equal", [ l; r ]) when root l || root r ->
            let c = at_most (real 0) (if root l then r else l) in
            (if Check.follows facts c || Check.fails facts c then [] else [ "split on " ^ Text.show c ]) @ [ "square both sides" ]
        | Apply ("equal", [ l; r ]) when mentions "x" l && mentions "x" r && not (String.contains (Text.show here) '/') -> [ "solve"; "collect" ]
        | _ -> [] in
      let done_ = List.exists (fun o -> not (List.mem (here, o) seen) && act 6 o) (hand @ plan) in
      if done_ then go (n - 1) (List.map (fun o -> (here, o)) (if List.length seen > 200 then [] else [ "collect"; "expand" ]) @ seen) else false
    end in
  let ok = try go 40 [] with Q.Too_large -> false in
  (ok, w)

let try_problems count =
  let slow = ref (0., "") in
  let solved = ref 0 in
  for _ = 1 to count do
    let q = question () in
    flush stdout;
    match File.problem (File.parts ("problem: random\ngiven:\n  let a be a real number\nfind: every real x where " ^ Text.show q)) with
    | exception e -> Printf.printf "UNREAD %s %s\n" (Text.show q) (Printexc.to_string e)
    | p -> (
        let began = Sys.time () in
        let result = solve p in
        if Sys.time () -. began > fst !slow then slow := (Sys.time () -. began, Text.show q);
        match result with
        | true, w ->
            incr solved;
            let Solutions cells, _ = Check.working p (Session.whole w.session) in
            let sol = function
              | [ Problem.Is (_, v) ] -> Text.show v | [ Problem.Any { where; _ } ] -> "every " ^ Text.show where | _ -> "?" in
            Printf.printf "%s | %s\n" (Text.show q)
              (String.concat " ; " (List.map (fun (c, l) -> Text.show c ^ " : " ^ String.concat " , " (List.map sol l)) cells))
        | false, w -> Printf.printf "OPEN %s | after %s\n" (Text.show q) (String.concat "; " (Work.operations w))
        | exception e -> Printf.printf "BROKEN %s %s\n" (Text.show q) (Printexc.to_string e))
  done;
  Printf.eprintf "%d of %d solved. The slowest took %.1f s: %s\n" !solved count (fst !slow) (snd !slow)

let () =
  let seed = int_of_string Sys.argv.(1) and count = int_of_string Sys.argv.(2) in
  Random.init seed;
  if Array.length Sys.argv > 3 then try_problems count else try_checker count
