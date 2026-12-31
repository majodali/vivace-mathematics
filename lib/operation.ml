(* The operations of algebra in one unknown: how each is written, and the statement
   it leads to. Not relied on: the checker confirms each result. *)

open Expr
open Algebra

type t =
  | Add of expr
  | Subtract of expr
  | Multiply of expr
  | Divide of expr
  | Swap
  | Expand
  | Collect
  | Clear_fractions
  | Factor
  | Factors_to_0
  | Complete_the_square
  | Take_roots
  | Square
  | Solve
  | Use of statement
  | Split of statement
  | On of int * t
  | Try of expr

let help = {|add E, subtract E          to or from both sides
multiply by E, divide by E both sides, where E is not 0
swap sides
expand                     multiply everything out, on each side
collect                    bring all to the left, by powers of the unknown
clear fractions            multiply by what stands under them
factor                     the left side, when the right is 0
set factors to 0           a product is 0 when one of its factors is
complete the square        of a quadratic
take square roots          of both sides
square both sides          may add solutions, so each is tried at the end
solve                      where the unknown stands only once, times a number
use a = 0                  put in a value that is known here
split on C                 into the case where C holds, and the case where it does not
on 2: OPERATION            on the second of several joined by `or`, for this operation alone
try E                      whether that value answers the question. Changes nothing
undo                       take back the last operation
Send several at once with ; between them.|}

(* {1 Reading} *)

let words s = String.split_on_char ' ' s |> List.filter (( <> ) "")
let after prefix s =
  let n = String.length prefix in
  if String.length s > n && String.sub s 0 n = prefix then Some (String.trim (String.sub s n (String.length s - n))) else None

let rec say said = function
  | Add e -> "add " ^ said e
  | Subtract e -> "subtract " ^ said e
  | Multiply e -> "multiply by " ^ said e
  | Divide e -> "divide by " ^ said e
  | Swap -> "swap sides"
  | Expand -> "expand"
  | Collect -> "collect"
  | Clear_fractions -> "clear fractions"
  | Factor -> "factor"
  | Factors_to_0 -> "set factors to 0"
  | Complete_the_square -> "complete the square"
  | Take_roots -> "take square roots"
  | Square -> "square both sides"
  | Solve -> "solve"
  | Use s -> "use " ^ said s
  | Split s -> "split on " ^ said s
  | On (n, o) -> Printf.sprintf "on %d: %s" n (say said o)
  | Try e -> "try " ^ said e
let show = say Text.show

(* {1 What an operation needs} *)

(* The statement e = 0, as a value for one name where that is plain: 1 - a = 0 is a = 1. *)
let as_value e =
  let p = (value e).num in
  let plain n =
    if Poly.hidden (Name n) p then None
    else match Poly.coefficients (Name n) p with
      | [| c; b |] when Poly.is_const b -> Some (equal (Name n) (Poly.to_expr (Poly.scale (Q.neg (Q.inv (Poly.to_const b))) c)))
      | _ -> None in
  List.find_map plain (names e)

let tidy_condition = function
  | Apply ("equal", [ a; b ]) as c when gives_value c = None -> Option.value ~default:c (as_value O.(a - b))
  | c -> c

(* Of the factors of e, the first that may be 0 here. *)
let may_be_0 facts e =
  match names e with
  | [] -> None
  | ns ->
      let p = (value e).num in
      List.find_map (fun n ->
          List.find_map (fun (f, _) ->
              if names f = [] || Check.holds facts (not_ (equal f (real 0))) then None
              else Some (Option.value ~default:(equal f (real 0)) (as_value f)))
            (factor n p)) (List.rev ns)

(* The sign of p = u + v r, with r a root, follows from the signs of u, of v, and of
   u^2 - v^2 r^2. The first of these that is not known here. *)
let about_root facts zero p =
  List.find_map (function
    | Apply ("sqrt", [ under ]) as r -> (
        match Poly.coefficients r p, value under with
        | [| u; v |], f when is_whole f ->
            let sign q = at_most (real 0) (Poly.to_expr q) in
            let square = Poly.sub (Poly.mul u u) (Poly.mul (Poly.mul v v) f.num) in
            List.find_opt (fun c ->
                names c <> [] && Check.not_shown facts c = None
                && not (Check.follows facts c) && not (Check.follows facts (Option.get (opposite c))))
              [ sign u; sign v;
                (if zero then equal (Poly.to_expr square) (real 0)
                 else if Check.follows facts (sign u) then sign square     (* u outweighs v r *)
                 else sign (Poly.neg square)) ]
        | _ -> None)
    | _ -> None) (Poly.letters p)

(* A condition as one that is easy to split on: a^2 - a = 0 may come down to a = 0. *)
let rec easier facts condition =
  let open_ c = Check.not_shown facts c = None && not (Check.holds facts c || Check.fails facts c) in
  (* a root is never below 0, so what it equals must not be either *)
  let beside_root = match condition with
    | Apply ("equal", [ Apply ("sqrt", _); v ]) | Apply ("equal", [ v; Apply ("sqrt", _) ]) -> Some (at_most (real 0) v)
    | _ -> None in
  let rooted = match condition with
    | _ when Option.fold ~none:false ~some:open_ beside_root -> beside_root
    | Apply (("equal" | "less" | "at-most") as o, [ a; b ]) | Apply ("not", [ Apply (("equal" as o), [ a; b ]) ]) ->
        let p = Signs.sign_of (Poly.difference b a) in
        if Poly.is_zero p then None else about_root facts (o = "equal") p
    | _ -> None in
  match rooted with
  | Some c -> easier facts c
  | None -> plainer facts condition
and plainer facts condition = match condition with
  | Apply ("equal", [ a; b ]) | Apply ("not", [ Apply ("equal", [ a; b ]) ]) ->
      let s = Option.value ~default:condition (may_be_0 facts O.(a - b)) in
      if Check.not_shown facts s = None then s else condition
  | Apply (("less" | "at-most") as op, [ a; b ]) as c -> (
      let f = Poly.difference b a in
      match Poly.M.is_empty f.num, Poly.is_const f.den, names c with
      | false, true, n :: others -> (
          (* 34/9 - 2a/3 >= 0 is a <= 17/3 *)
          let size = Poly.content f.num in
          let p = Poly.scale (Q.inv (if Q.sign size < 0 then Q.neg size else size)) f.num in
          let make a b = Apply (op, [ a; b ]) in
          match if others = [] && not (Poly.hidden (Name n) p) then Poly.coefficients (Name n) p else [||] with
          | [| c; k |] when Poly.is_const c && Poly.is_const k ->
              let k = Poly.to_const k in
              let v = Poly.to_expr (Poly.scale (Q.neg (Q.inv k)) c) in
              if Q.sign k > 0 then make v (Name n) else make (Name n) v
          | _ -> make (real 0) (Poly.to_expr p))
      | _ -> c)
  | c -> c

let need facts condition =
  if not (Check.holds facts condition) then begin
    let known_not = Check.fails facts condition in
    let here = if known_not then "is" else "may be" in
    let split = if known_not then None else match condition with
      | Apply ("not", [ Apply ("equal", [ e; Apply ("real", [ Whole 0 ]) ]) ]) -> may_be_0 facts e
      | c -> Some (easier facts c) in
    (* only a condition that has a value here can be split on *)
    let split = match split with Some s when Check.not_shown facts s <> None -> None | s -> s in
    match condition with
    | Apply ("not", [ Apply ("equal", [ e; Apply ("real", [ Whole 0 ]) ]) ]) when names e = [] -> refuse "this is 0, so nothing can be told from it"
    | Apply ("not", [ Apply ("equal", [ e; Apply ("real", [ Whole 0 ]) ]) ]) -> refuse ?split "%s %s 0" (Text.said e) here
    | Apply ("at-most", [ Apply ("real", [ Whole 0 ]); e ]) -> refuse ?split "%s %s below 0" (Text.said e) here
    | c -> refuse ?split "this needs %s, which %s" (Text.said c) (if known_not then "is false here" else "is not known here")
  end

(* {1 The next statement} *)

type result = { gives : statement; needs : statement list; because : string option }

let not_0 e = not_ (equal e (real 0))

(* One equation. What it leads to may be several, joined by `or`. *)
let on_equation facts x op l r =
  let said = Text.said and ux = Name x in
  let x_ = said ux in
  (* what stands under a root goes by powers of the unknown too *)
  let rec under_roots e = match e with
    | Apply ("sqrt", [ u ]) when mentions x u -> (match value u with
        | f when is_whole f && not (Poly.hidden ux f.num) -> sqrt (Poly.to_expr ~about:x f.num) | _ -> e | exception _ -> e)
    | Apply (o, args) -> Apply (o, List.map under_roots args)
    | _ -> e in
  let done_ ?(needs = []) ?because s =
    let s = if op = Swap then s else under_roots s in
    { gives = s; needs = List.filter (fun n -> names n <> []) needs; because } in
  let both f = equal (write x (f l)) (write x (f r)) in
  let quadratic () =
    let f = Poly.difference l r in
    if not (is_whole f) then refuse "%s stands under a fraction line. Clear fractions first" x_;
    if Poly.hidden ux f.num then refuse "%s stands under a root. Bring the root to one side alone, and square both sides" x_;
    Poly.coefficients ux f.num in
  match op with
  | Add e -> done_ (both (fun s -> add (side s) (side e)))
  | Subtract e -> done_ (both (fun s -> add (side s) (scale (Q.int (-1)) (side e))))
  | Multiply e ->
      need facts (not_0 e);
      done_ ~needs:[ not_0 e ] (both (fun s -> multiply_side x e (side s)))
  | Divide e ->
      need facts (not_0 e);
      done_ ~needs:[ not_0 e ] (both (divide_side x e))
  | Swap -> done_ (equal r l)
  | Expand -> let w e = Poly.write ~about:x (value e) in done_ (equal (w l) (w r))
  | Collect ->
      let f = Poly.difference l r in
      if not (is_whole f) then refuse "there are fractions. Clear fractions first";
      let p = f.num in
      let c = Poly.coefficients ux p in
      let top = c.(Array.length c - 1) in
      let p = if not (Poly.is_zero top) && Q.sign (snd (Poly.leading top)) < 0 then Poly.neg p else p in
      done_ (equal (Poly.to_expr ~about:x p) (real 0))
  | Clear_fractions ->
      let under e = List.filter_map (function
        | Apply ("not", [ Apply ("equal", [ d; _ ]) ]) -> Some (value d) | _ -> None) (owes e) in
      let common = List.fold_left (fun acc d ->
          match Poly.exact_div acc d, Poly.exact_div d acc with
          | Some _, _ -> acc | None, Some _ -> d | None, None -> Poly.mul acc d) in
      let least = common Poly.one (List.map (fun (d : Poly.frac) -> d.num) (under l @ under r)) in
      (* a fraction that is squared needs more than what stands under it *)
      let still e = not (is_whole (Poly.fmul (value e) { num = least; den = Poly.one })) in
      let least = if still l || still r then common least [ (value l).den; (value r).den ] else least in
      (* and the numbers that are left under a line *)
      let numbers e = List.map snd (Poly.M.bindings (Poly.fmul (value e) { num = least; den = Poly.one }).num) in
      let by = Poly.to_expr ~about:x (Poly.scale (Q.clears (numbers l @ numbers r)) least) in
      if by = real 1 then refuse "there are no fractions";
      need facts (not_0 by);
      let w e = Poly.write ~about:x (value O.(e * by)) in
      done_ ~needs:[ not_0 by ] ~because:("multiplied by " ^ said by) (equal (w l) (w r))
  | Factor ->
      if not (Poly.is_zero (value r).num) then refuse "the right side is not 0. Collect first";
      let f = value l in
      if not (is_whole f) then refuse "there are fractions. Clear fractions first";
      let fs = factor x f.num in
      if List.length (List.filter (fun (e, _) -> names e <> [] || not (Poly.is_const (value e).num)) fs) < 2 && List.for_all (fun (_, n) -> n = 1) fs then
        refuse "no factors were found with fractions for their numbers%s"
          (match Poly.coefficients ux f.num with [| _; _; _ |] -> ". You can complete the square" | _ -> "");
      done_ (equal (product fs) (real 0))
  | Factors_to_0 ->
      if not (Poly.is_zero (value r).num) then refuse "the right side is not 0";
      let fs = List.filter (fun (e, _) -> not (Poly.is_const (value e).num)) (factors l) in
      if List.length fs < 2 && List.for_all (fun (_, n) -> n = 1) fs then refuse "the left side is not a product. Factor it first";
      let on_x, others = List.partition (fun (e, _) -> mentions x e) fs in
      List.iter (fun (e, _) -> need facts (not_0 e)) others;
      done_ ~needs:(List.map (fun (e, _) -> not_0 e) others) (any (List.map (fun (e, _) -> equal e (real 0)) on_x))
  | Complete_the_square -> (
      match quadratic () with
      | [| c; b; a |] -> (
          let half = Poly.scale (Q.make 1 2) b in
          let result needs top right =
            let s = equal (power (Poly.to_expr ~about:x top) 2) (Poly.to_expr right) in
            if s = equal l r then refuse "it is a square already";
            done_ ~needs s in
          let lx = Poly.letter ux in
          match square_root a with
          | Some r when Poly.exact_div half r <> None ->
              let k = Option.get (Poly.exact_div half r) in
              result [] (Poly.add (Poly.mul r lx) k) (Poly.sub (Poly.mul k k) c)
          | _ when Poly.is_const a ->
              let i = Q.inv (Poly.to_const a) in
              let k = Poly.scale i half in
              result [] (Poly.add lx k) (Poly.sub (Poly.mul k k) (Poly.scale i c))
          | _ ->
              let a' = Poly.to_expr a in
              need facts (not_0 a');
              let two = Q.int 2 and four = Q.int 4 in
              if Poly.M.for_all (fun _ q -> Q.is_whole q) half then
                result [ not_0 a' ] (Poly.add (Poly.mul a lx) half) (Poly.sub (Poly.mul half half) (Poly.mul a c))
              else                               (* twice as much, to keep fractions out *)
                result [ not_0 a' ] (Poly.add (Poly.scale two (Poly.mul a lx)) b) (Poly.sub (Poly.mul b b) (Poly.scale four (Poly.mul a c))))
      | _ -> refuse "this is not a quadratic in %s" x_)
  | Take_roots -> (
      let base e = match e with
        | Apply ("power", [ b; Whole n ]) when n > 0 && n mod 2 = 0 -> Some (if n = 2 then b else power b (n / 2))
        | _ -> (
            match value e with
            | f when is_whole f && mentions x e -> Option.map (Poly.to_expr ~about:x) (square_root f.num)
            | _ -> None) in
      let r, b = match base l with
        | Some b -> (r, b)
        | None -> (
            match base r with
            | Some b -> (l, b)
            | None -> (
                let d = Poly.difference l r in
                match if is_whole d && not (Poly.hidden ux d.num) then Poly.coefficients ux d.num else [||] with
                | [| c; b; a |] when Poly.is_zero b && Poly.is_const a -> (Poly.to_expr (Poly.scale (Q.inv (Q.neg (Poly.to_const a))) c), ux)   (* x^2 - a = 0 *)
                | [| _; _; _ |] -> refuse "neither side is a square. You can complete the square"
                | _ -> refuse "neither side is a square")) in
      if Poly.is_zero (value r).num then done_ (equal b (real 0))
      else if Check.holds facts (less r (real 0)) then
        done_ ~because:(Printf.sprintf "a square is never below 0, and %s is" (said r)) false_
      else begin
        need facts (at_most (real 0) r);
        let f = value r in
        let s = match if is_whole f then square_root f.num else None with
          | Some s -> s |> Poly.to_expr ~about:x
          (* both signs are taken, so it is no matter what sign the bottom has *)
          | None when not (is_whole f) ->
              Poly.write ~about:x (value O.(sqrt (Poly.to_expr (Poly.mul f.num f.den)) / Poly.to_expr f.den))
          | None -> Poly.write ~about:x (value (sqrt r)) in
        done_ ~needs:[ at_most (real 0) r ] (either (equal b s) (equal b (write x (scale (Q.int (-1)) (side s)))))
      end)
  | Square ->
      let sq e =
        let f = value e in
        match e with
        | Apply ("sqrt", [ u ]) when not (is_whole (value u)) -> refuse "%s is the root of a fraction with a letter under the line, and the checker cannot square that yet" (said e)
        | Apply ("sqrt", [ u ]) -> u
        | _ when is_whole f && one_term f.num -> Poly.to_expr ~about:x (Poly.mul f.num f.num)
        | _ -> let p = Poly.fmul f f in if is_whole p && is_whole f && Poly.M.cardinal p.num <= Poly.M.cardinal f.num then Poly.to_expr ~about:x p.num else power e 2 in
      done_ (equal (sq l) (sq r))
  | Solve -> (
      match quadratic () with
      | [| _ |] -> refuse "%s is not in it" x_
      | [| b; a |] ->
          let a' = Poly.to_expr a in
          need facts (not_0 a');
          done_ ~needs:[ not_0 a' ] (equal ux (Poly.write (Poly.frac (Poly.neg b) a)))
      | [| _; _; _ |] -> refuse "%s is squared here. You can factor, or complete the square" x_
      | _ -> refuse "%s has a power above 2 here. You can factor" x_)
  | Use s -> (
      match gives_value s with
      | None -> refuse "%s does not give a name its value" (said s)
      | Some (n, v) ->
          if not (Check.holds facts s) then refuse ~split:s "%s is not known here" (said s);
          let put e = write x (side (replace (Name n) v e)) in
          done_ ~needs:[ s ] (equal (put l) (put r)))
  | Split _ | On _ | Try _ -> assert false

let sides = function
  | Apply ("equal", [ l; r ]) -> (l, r)
  | Apply (("true" | "false"), []) -> refuse "there is no equation left here"
  | s -> refuse "%s is not an equation" (Text.said s)

let rec read names x text =
  let text = String.concat " " (words text) in
  let value s = Text.value names s and statement s = Text.statement names s in
  let sided s f =                                (* "divide both sides by a" is "divide by a" *)
    match after "both sides by " s with
    | Some e -> f e
    | None -> f (Option.value ~default:s (after "by " s)) in
  let moved s stop =                             (* "add 1 to both sides" is "add 1" *)
    let n = String.length s and k = String.length stop in
    if n > k && String.sub s (n - k) k = stop then String.sub s 0 (n - k) else s in
  let in_x = [ ""; " in " ^ x; " for " ^ x ] in
  let is names = List.exists (fun n -> List.exists (fun e -> text = n ^ e) in_x) names in
  let first prefix = after prefix text in
  if is [ "swap sides"; "swap" ] then Swap
  else if is [ "expand"; "expand both sides" ] then Expand
  else if is [ "collect" ] then Collect
  else if is [ "clear fractions" ] then Clear_fractions
  else if is [ "factor" ] then Factor
  else if is [ "set factors to 0"; "set each factor to 0" ] then Factors_to_0
  else if is [ "complete the square" ] then Complete_the_square
  else if is [ "take square roots"; "take square roots of both sides" ] then Take_roots
  else if is [ "square both sides"; "square" ] then Square
  else if is [ "solve" ] then Solve
  else
    let or_else g = function Some v -> v | None -> g () in
    Option.map (fun e -> Add (value (moved e " to both sides"))) (first "add ")
    |> or_else @@ fun () -> Option.map (fun e -> Subtract (value (moved e " from both sides"))) (first "subtract ")
    |> or_else @@ fun () -> Option.map (fun e -> sided e (fun e -> Multiply (value e))) (first "multiply ")
    |> or_else @@ fun () -> Option.map (fun e -> sided e (fun e -> Divide (value e))) (first "divide ")
    |> or_else @@ fun () -> Option.map (fun e -> Use (statement e)) (first "use ")
    |> or_else @@ fun () -> Option.map (fun e -> Split (statement e)) (first "split on ")
    |> or_else @@ fun () -> Option.map (fun e -> Try (value (Option.value ~default:e (after (x ^ " = ") e)))) (first "try ")
    |> or_else @@ fun () ->
    match first "on ", String.index_opt text ':' with
    | Some _, Some i -> (
        match int_of_string_opt (String.trim (String.sub text 3 (i - 3))) with
        | Some n -> (
            match read names x (String.sub text (i + 1) (String.length text - i - 1)) with
            | (Split _ | Try _ | On _) as op -> refuse "`%s` is not for one equation of several. Leave out `on %d:`" (show op) n
            | op -> On (n, op))
        | None -> refuse "%s: write which one as a number, as in `on 2: add 1`" text)
    | _ -> refuse "`%s` is not an operation here. `help` lists them" text

let rec dedupe = function [] -> [] | s :: r -> s :: dedupe (List.filter (( <> ) s) r)

(* On every alternative that is not solved yet, or on the one named. *)
let apply facts x statement op =
  let all = options statement in
  let chosen, op = match op with
    | On (n, op) ->
        if n < 1 || n > List.length all then refuse "there is no number %d here" n;
        ((fun i s -> ignore s; i = n - 1), op)
    | Use _ -> ((fun _ _ -> true), op)
    | op -> ((fun _ s -> List.length all = 1 || Check.value_of x s = None), op) in
  let results = List.mapi (fun i s ->
      if chosen i s then let l, r = sides s in on_equation facts x op l r
      else { gives = s; needs = []; because = None }) all in
  { gives = any (dedupe (List.concat_map (fun r -> options r.gives) results));
    needs = dedupe (List.concat_map (fun r -> r.needs) results);
    because = List.find_map (fun r -> r.because) results }

(* Why an equation cannot hold, in a few words. The checker has already confirmed that it cannot. *)
let why_never facts l r =
  let square e = match e with Apply ("power", [ _; Whole n ]) -> n mod 2 = 0
    | _ -> (match value e with f -> is_whole f && not (Poly.is_const f.num) && square_root f.num <> None | exception _ -> false) in
  let root = function Apply ("sqrt", _) -> true | _ -> false in
  let below e = Check.holds facts (less e (real 0)) in
  let one l r =
    if square l && below r then Some "a square is never below 0"
    else if root l && below r then Some "a square root is never below 0" else None in
  match one l r, one r l with
  | Some s, _ | _, Some s -> s
  | _ when names l = [] && names r = [] -> Printf.sprintf "%s is not %s" (Text.said l) (Text.said r)
  | _ -> Printf.sprintf "%s cannot be here" (Text.said (equal l r))
