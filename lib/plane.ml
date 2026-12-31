(* Curves in the plane. A picture is worked out with floats: it proves nothing, and
   nothing here is used by the checker. *)

open Expr

(* Not a number where the expression has no value. *)
let rec value env e = match e with
  | Name n -> (try List.assoc n env with Not_found -> nan)
  | Whole n -> float_of_int n
  | Apply ("real", [ e ]) -> value env e
  | Apply ("add", [ a; b ]) -> value env a +. value env b
  | Apply ("subtract", [ a; b ]) -> value env a -. value env b
  | Apply ("negate", [ a ]) -> -.value env a
  | Apply ("multiply", [ a; b ]) -> value env a *. value env b
  | Apply ("divide", [ a; b ]) -> let d = value env b in if d = 0. then nan else value env a /. d
  | Apply ("power", [ a; Whole n ]) -> let a = value env a in List.fold_left ( *. ) 1. (List.init n (fun _ -> a))
  | Apply ("sqrt", [ a ]) ->
      (* 1 - a comes out a hair below 0 where it is 0 *)
      let v = value env a in if v < 0. && v > -1e-12 then 0. else Stdlib.sqrt v
  | _ -> nan
let has_value v = Float.is_finite v

let close a b = Float.abs (a -. b) <= 1e-9 *. Float.max 1. (Float.max (Float.abs a) (Float.abs b))
let rec holds env s = match s with
  | Apply ("true", []) -> true
  | Apply ("and", [ a; b ]) -> holds env a && holds env b
  | Apply ("or", [ a; b ]) -> holds env a || holds env b
  | Apply ("not", [ a ]) -> not (holds env a)
  | Apply ("equal", [ a; b ]) -> close (value env a) (value env b)
  | Apply ("less", [ a; b ]) -> let a = value env a and b = value env b in a < b && not (close a b)
  | Apply ("at-most", [ a; b ]) -> let a = value env a and b = value env b in a <= b || close a b
  | _ -> false

let halve f lo hi =                              (* f is true at lo and false at hi *)
  let rec go lo hi n = if n = 0 then (lo, hi) else let m = (lo +. hi) /. 2. in if f m then go m hi (n - 1) else go lo m (n - 1) in
  go lo hi 60

(* Where f is 0 between lo and hi: it changes sign, or it touches 0. Where it is 0 all along, only
   the ends of that count. *)
let zeros ?(steps = 400) f lo hi =
  let at i = lo +. ((hi -. lo) *. float_of_int i /. float_of_int steps) in
  let v = Array.init (steps + 1) (fun i -> f (at i)) in
  let found = ref [] in
  let add x = if not (List.exists (fun y -> Float.abs (x -. y) < (hi -. lo) *. 1e-6) !found) then found := x :: !found in
  Array.iteri (fun i y ->
      let zero j = j >= 0 && j <= steps && v.(j) = 0. in
      let edge j = Float.round (snd (halve (fun x -> f x <> 0.) (at j) (at i)) *. 1e12) /. 1e12 in
      if y = 0. then
        match zero (i - 1), zero (i + 1) with
        | false, false -> add (at i)
        | true, false when i < steps -> add (edge (i + 1))
        | false, true when i > 0 -> add (edge (i - 1))
        | _ -> ()
      else if i > 0 && has_value y && has_value v.(i - 1) && v.(i - 1) *. y < 0. then begin
        let up = v.(i - 1) < 0. in
        let a, b = halve (fun x -> f x < 0. = up) (at (i - 1)) (at i) in
        if Float.abs (f a -. f b) < 1. then add (Float.round (((a +. b) /. 2.) *. 1e12) /. 1e12)
      end
      else if i > 1 && Float.abs v.(i - 1) < Float.abs y && Float.abs v.(i - 1) <= Float.abs v.(i - 2) then begin
        (* the smallest size near here *)
        let rec go lo hi n =
          let a = lo +. ((hi -. lo) /. 3.) and b = hi -. ((hi -. lo) /. 3.) in
          if n = 0 then (lo +. hi) /. 2. else if Float.abs (f a) < Float.abs (f b) then go lo b (n - 1) else go a hi (n - 1) in
        let x = go (at (i - 2)) (at i) 80 in
        if Float.abs (f x) < 1e-12 then add (Float.round (x *. 1e6) /. 1e6)
      end) v;
  List.sort compare !found

type curve = {
  runs : (float * float) list list;              (* broken where there is no value *)
  holes : (float * float) list;                  (* single points left out *)
}

let curve env x e lo hi =
  let f v = value ((x, v) :: env) e in
  let steps = 480 in
  (* where it divides by 0, the curve is broken *)
  let under = List.filter_map (function Apply ("not", [ Apply ("equal", [ d; _ ]) ]) when mentions x d -> Some d | _ -> None) (owes e) in
  let breaks = List.concat_map (fun d -> zeros (fun v -> value ((x, v) :: env) d) lo hi) under |> List.sort_uniq compare in
  let near = (hi -. lo) *. 1e-7 in
  let holes = List.filter_map (fun b ->
      let l = f (b -. near) and r = f (b +. near) in
      if has_value l && has_value r && Float.abs (l -. r) < 1e-3 then Some (b, (l +. r) /. 2.) else None) breaks in
  let points = List.init (steps + 1) (fun i -> lo +. ((hi -. lo) *. float_of_int i /. float_of_int steps))
               @ List.concat_map (fun b -> [ b -. near; b; b +. near ]) breaks |> List.sort_uniq compare in
  let runs = ref [] and run = ref [] in
  let stop () = if List.length !run > 1 then runs := List.rev !run :: !runs; run := [] in
  let last = ref nan in
  List.iter (fun v ->
      let broken = List.exists (fun b -> Float.abs (b -. v) < near /. 2.) breaks in
      let y = if broken then nan else f v in
      (match has_value y, !run with
       | true, [] when has_value !last && not broken && not (List.exists (fun b -> b >= !last && b <= v) breaks) ->
           (* it starts between the last place and here *)
           let _, b = halve (fun v -> not (has_value (f v))) !last v in run := [ (b, f b) ]
       | false, (l, _) :: _ when not broken -> let a, _ = halve (fun v -> has_value (f v)) l v in run := (a, f a) :: !run
       | _ -> ());
      if has_value y then run := (v, y) :: !run else stop ();
      last := v) points;
  stop ();
  { runs = List.rev !runs; holes }

(* {1 Conditions} *)

let rec sides = function
  | Apply (("equal" | "less" | "at-most"), [ a; b ]) -> [ (a, b) ]
  | Apply (("not" | "and" | "or"), args) -> List.concat_map sides args
  | _ -> []

(* The values of [x] between lo and hi where a condition can change. *)
let changes env x condition lo hi =
  sides condition |> List.concat_map (fun (a, b) ->
      let f v = let env = (x, v) :: env in value env a -. value env b in
      zeros f lo hi) |> List.sort_uniq compare

(* From where to where it holds. *)
let bands env x condition lo hi =
  let at = List.sort_uniq compare (lo :: hi :: changes env x condition lo hi) in
  let rec go = function
    | a :: (b :: _ as r) ->
        let rest = go r in
        if holds ((x, (a +. b) /. 2.) :: env) condition then
          match rest with (c, d) :: more when c = b && holds ((x, b) :: env) condition -> (a, d) :: more | l -> (a, b) :: l
        else rest
    | _ -> [] in
  go at

(* {1 What a problem says of its picture} *)

type view = {
  curves : expr list;
  x : string;
  from : float; upto : float;
  moves : (string * float * float) list;
}

let refuse = File.refuse

(* plane: E and F, against x, for x from A to B
     marks: the solutions
     moves: a from A to B *)
let view names x lines =
  let number s = match Text.value [] s with e -> value [] e | exception Text.Refused _ -> refuse "views: a number is wanted, not %s" s in
  let cut key s =
    let n = String.length s and k = String.length key in
    let rec go i = if i + k > n then None else if String.sub s i k = key then Some (String.trim (String.sub s 0 i), String.trim (String.sub s (i + k) (n - i - k))) else go (i + 1) in
    go 0 in
  let range s = match cut " from " s with
    | Some (name, r) -> (match cut " to " r with Some (a, b) -> (name, number a, number b) | None -> refuse "views: %s: write `from A to B`" s)
    | None -> refuse "views: %s: write `from A to B`" s in
  let without_comma s = let n = String.length s in if n > 0 && s.[n - 1] = ',' then String.trim (String.sub s 0 (n - 1)) else s in
  List.fold_left (fun acc line ->
      match Operation.after "plane: " line, acc with
      | Some rest, None -> (
          match cut " against " rest with
          | Some (curves, r) -> (
              match cut ", for " r with
              | Some (v, r) when v = x ->
                  let name, from, upto = range r in
                  if name <> x then refuse "views: %s is what is looked for, so the range is of %s" x x;
                  let rec all s = match cut " and " s with Some (a, b) -> a :: all b | None -> [ s ] in
                  let curves = List.map (fun s -> Text.value (names @ [ (x, Real) ]) s) (all (without_comma curves)) in
                  Some { curves; x; from; upto; moves = [] }
              | _ -> refuse "views: %s: write `against %s, for %s from A to B`" line x x)
          | None -> refuse "views: %s: write what is drawn, then `against %s`" line x)
      | None, Some v -> (
          match Operation.after "moves: " line, Operation.after "marks: " line with
          | Some r, _ ->
              let name, a, b = range r in
              if not (List.mem_assoc name names) then refuse "views: %s is not given, so it cannot move" name;
              Some { v with moves = v.moves @ [ (name, a, b) ] }
          | None, Some "the solutions" -> acc
          | _ -> refuse "views: %s: only `marks: the solutions` and `moves: a from A to B` are read so far" line)
      | _ -> refuse "views: %s: only `plane:` is drawn so far" line) None lines

(* Both sides of the question, where the problem says nothing. *)
let default names x where =
  let sides = List.concat_map (function Apply ("equal", [ l; r ]) -> [ l; r ] | _ -> []) (options where) in
  let sides = match sides with [ l; r ] when Offer.zero r -> [ l ] | [ l; r ] when Offer.zero l -> [ r ] | l -> l in
  { curves = sides; x; from = -5.; upto = 5.; moves = List.map (fun (n, _) -> (n, -5., 5.)) names }
