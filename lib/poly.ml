(* Polynomials with exact coefficients, and fractions of them. Two expressions
   that come to the same fraction are equal wherever both have a value. What is
   not a sum, product, quotient or whole power is a letter here; the letter for a
   square root knows its square.

   The checker relies on this file. *)

open Expr

exception No_value of string       (* it can never have one, as sqrt(-1) *)
exception Not_algebra of string

(* A monomial is a list of letters in order, each with a power above 0. *)
type mono = (expr * int) list

(* The order of monomials: by the first letter where they differ. *)
let rec order (a : mono) (b : mono) =
  match a, b with
  | [], [] -> 0
  | [], _ -> -1
  | _, [] -> 1
  | (x, i) :: r, (y, j) :: s ->
      let c = compare x y in
      if c < 0 then 1 else if c > 0 then -1 else if i <> j then compare i j else order r s

module M = Map.Make (struct type t = mono let compare = order end)

type t = Q.t M.t
type frac = { num : t; den : t }

let zero : t = M.empty
let const q : t = if Q.is_zero q then zero else M.singleton [] q
let one = const Q.one
let is_zero (p : t) = M.is_empty p
let is_const (p : t) = M.for_all (fun m _ -> m = []) p
let to_const (p : t) = match M.find_opt [] p with Some q -> q | None -> Q.zero
let letter e : t = M.singleton [ (e, 1) ] Q.one
let put m q (p : t) = if Q.is_zero q then M.remove m p else M.add m q p
let add (a : t) (b : t) : t =
  M.fold (fun m q acc -> put m (Q.add q (Option.value ~default:Q.zero (M.find_opt m acc))) acc) a b
let scale k (p : t) : t = if Q.is_zero k then zero else M.map (Q.mul k) p
let neg p = scale (Q.int (-1)) p
let sub a b = add a (neg b)
let equal (a : t) (b : t) = is_zero (sub a b)
let letters (p : t) =
  M.fold (fun m _ acc -> List.map fst m @ acc) p [] |> List.sort_uniq compare

let rec join (a : mono) (b : mono) : mono =
  match a, b with
  | [], m | m, [] -> m
  | ((x, i) as p) :: r, ((y, j) as q) :: s ->
      let c = compare x y in
      if c < 0 then p :: join r b else if c > 0 then q :: join a s
      else (x, i + j) :: join r s

let leading (p : t) = M.max_binding p

(* p / d when it comes out even. *)
let rec divide_mono (a : mono) (b : mono) =
  match a, b with
  | m, [] -> Some m
  | [], _ -> None
  | (x, i) :: r, (y, j) :: s ->
      let c = compare x y in
      if c < 0 then Option.map (fun m -> (x, i) :: m) (divide_mono r b)
      else if c > 0 || i < j then None
      else Option.map (fun m -> if i = j then m else (x, i - j) :: m) (divide_mono r s)

let rec mul (a : t) (b : t) : t =
  Q.spend (M.cardinal a * M.cardinal b);
  M.fold (fun m q acc -> M.fold (fun n r acc -> add (reduce (join m n) (Q.mul q r)) acc) b acc) a zero

(* A square root taken twice is what stands under it. *)
and reduce (m : mono) q : t =
  let square = function
    | Apply ("sqrt", [ u ]), i when i >= 2 -> (
        match of_expr u with { num; den } when is_const den -> Some (scale (Q.inv (to_const den)) num) | _ -> None)
    | _ -> None in
  match List.find_opt (fun f -> square f <> None) m with
  | None -> const q |> fun c -> if is_zero c then c else M.singleton m q
  | Some ((s, i) as f) ->
      let u = Option.get (square f) in
      let rest = List.filter (fun (x, _) -> x <> s) m in
      let rest = if i mod 2 = 1 then join rest [ (s, 1) ] else rest in
      mul (pow u (i / 2)) (M.singleton rest q)

and pow p n = if n = 0 then one else mul p (pow p (n - 1))

and exact_div (p : t) (d : t) =
  if is_zero d then None
  else
    let dm, dq = leading d in
    let rec go r acc n =
      if is_zero r then Some acc
      else if n = 0 || M.cardinal r > 120 then None
      else
        let rm, rq = leading r in
        match divide_mono rm dm with
        | None -> None
        | Some m ->
            let t = M.singleton m (Q.div rq dq) in
            go (sub r (mul t d)) (add acc t) (n - 1) in
    go p zero 60

(* The largest number that divides every coefficient, with the sign of the first. *)
and content (p : t) =
  let c = M.fold (fun _ q c -> Q.common c q) p Q.zero in
  if Q.sign (snd (leading p)) < 0 then Q.neg c else c

and frac num den =
  if is_zero den then raise (No_value "it divides by 0");
  if is_zero num then { num; den = one }
  else
    match exact_div num den with
    | Some q -> { num = q; den = one }
    | None -> (
        match exact_div den num with
        | Some q -> let c = content q in { num = const (Q.inv c); den = scale (Q.inv c) q }
        | None ->
            (* take out the letters common to all, and make the bottom's numbers simple *)
            let common p = M.fold (fun m _ acc -> match acc with
              | None -> Some m
              | Some c -> Some (List.filter_map (fun (x, i) -> Option.map (fun j -> (x, min i j)) (List.assoc_opt x m)) c)) p None |> Option.get in
            let low = List.filter_map (fun (x, i) -> Option.map (fun j -> (x, min i j)) (List.assoc_opt x (common den))) (common num) in
            let cut p = M.fold (fun m q acc -> M.add (Option.get (divide_mono m low)) q acc) p zero in
            let num = cut num and den = cut den in
            let c = Q.inv (content den) in
            { num = scale c num; den = scale c den })

and fadd a b = if equal a.den b.den then frac (add a.num b.num) a.den
  else frac (add (mul a.num b.den) (mul b.num a.den)) (mul a.den b.den)
and fmul a b = frac (mul a.num b.num) (mul a.den b.den)
and finv a = frac a.den a.num
and fneg a = { a with num = neg a.num }

and of_expr e : frac =
  match e with
  | Name _ -> { num = letter e; den = one }
  | Apply ("real", [ Whole n ]) -> { num = const (Q.int n); den = one }
  | Apply ("add", [ a; b ]) -> fadd (of_expr a) (of_expr b)
  | Apply ("subtract", [ a; b ]) -> fadd (of_expr a) (fneg (of_expr b))
  | Apply ("negate", [ a ]) -> fneg (of_expr a)
  | Apply ("multiply", [ a; b ]) -> fmul (of_expr a) (of_expr b)
  | Apply ("divide", [ a; b ]) -> fmul (of_expr a) (finv (of_expr b))
  | Apply ("power", [ a; Whole n ]) ->
      if n < -8 || n > 24 then raise (Not_algebra "a power this large is not handled yet");
      let f = of_expr a in
      let f = if n < 0 then finv f else f in
      frac (pow f.num (abs n)) (pow f.den (abs n))
  | Apply ("sqrt", [ a ]) -> root (of_expr a)
  | _ -> raise (Not_algebra "this is not algebra of real numbers")

(* The number that can be taken out from under the root is taken out, so that
   sqrt(8) and 2 sqrt(2) come to the same. *)
and root f =
  if is_zero f.num then { num = zero; den = one }
  else
    let c = content f.num in
    let c' = if is_const f.num && is_const f.den && Q.sign c < 0 then raise (No_value "it is the root of a number below 0")
      else Q.abs c in
    let out, m = Q.square_part c' in
    if is_const f.num && is_const f.den then
      let under = List.fold_left (fun acc p -> mul acc (letter (sqrt (real p)))) one (Q.primes m) in
      { num = scale out under; den = one }
    else
      let inner = scale (Q.div m c') f.num in
      let e = if is_const f.den then to_expr inner else O.(to_expr inner / to_expr f.den) in
      { num = scale out (letter (sqrt e)); den = one }

(* One fixed way of writing a polynomial, so that equal ones are written alike.
   With [about], the powers of that name come first. *)
and to_expr ?about (p : t) = sum (terms ?about p)

(* Each term, as a number and the rest, in the order they are written. *)
and terms ?about (p : t) =
  let power_of m = match about with None -> 0 | Some x -> Option.value ~default:0 (List.assoc_opt (Name x) m) in
  let factor (x, i) = if i = 1 then x else power x i in
  let rest = function [] -> None | f :: r -> Some (List.fold_left (fun a f -> O.(a * factor f)) (factor f) r) in
  (* sqrt(3) sqrt(19) is written sqrt(57) *)
  let joined m =
    let number = function (Apply ("sqrt", [ Apply ("real", [ Whole n ]) ]), 1) -> Some n | _ -> None in
    let roots, others = List.partition (fun f -> number f <> None) m in
    match List.fold_left (fun q f -> Q.mul q (Q.int (Option.get (number f)))) Q.one roots with
    | q when List.length roots > 1 && Q.compare q (Q.int Q.most) <= 0 -> (sqrt (real (Q.top q)), 1) :: others
    | _ -> m
    | exception Q.Too_large -> m in
  M.bindings p
  |> List.sort (fun (m, _) (n, _) ->
         let c = compare (power_of n) (power_of m) in
         if c <> 0 then c else order n m)
  |> List.map (fun (m, q) -> (q, rest (joined m)))

(* A number times something, written: 3x/2. The number is above 0. *)
and times q e =
  let n = Q.top q in
  let rec into e = match e with                  (* 2 before a x gives 2a x *)
    | Apply ("multiply", [ a; b ]) -> O.(into a * b)
    | e -> O.(real n * e) in
  let top = match e with None -> real n | Some e -> if n = 1 then e else into e in
  if Q.is_whole q then top else O.(top / real (Q.bottom q))

and sum terms =
  (* 1 - a is easier to read than -a + 1 *)
  let terms = match terms with
    | (q, _) :: _ when Q.sign q < 0 -> (
        match List.find_opt (fun (q, _) -> Q.sign q > 0) terms with
        | Some t -> t :: List.filter (fun u -> u <> t) terms
        | None -> terms)
    | _ -> terms in
  match terms with
  | [] -> real 0
  | (q, e) :: r ->
      let first = if Q.sign q > 0 then times q e
        else match times (Q.neg q) e with Apply ("real", [ Whole n ]) -> real (-n) | b -> Expr.neg b in
      List.fold_left (fun a (q, e) -> if Q.sign q > 0 then O.(a + times q e) else O.(a - times (Q.neg q) e)) first r

let write ?about f =
  if is_const f.den && Q.compare (to_const f.den) Q.one = 0 then to_expr ?about f.num
  else
    let below_0 = M.cardinal f.num = 1 && M.for_all (fun _ q -> Q.sign q < 0) f.num in
    if below_0 && is_const f.num && M.cardinal f.den > 1 then O.(to_expr ?about (neg f.num) / to_expr ?about (neg f.den))   (* 1/(b - a) *)
    else if below_0 then Expr.neg O.(to_expr ?about (neg f.num) / to_expr ?about f.den)                    (* -1/a *)
    else O.(to_expr ?about f.num / to_expr ?about f.den)

let difference a b = fadd (of_expr a) (fneg (of_expr b))
let same a b = is_zero (difference a b).num

(* p as coefficients of powers of one letter, lowest first. *)
let coefficients x (p : t) =
  let deg = M.fold (fun m _ d -> max d (Option.value ~default:0 (List.assoc_opt x m))) p 0 in
  Array.init (deg + 1) (fun i ->
      M.fold (fun m q acc ->
          if Option.value ~default:0 (List.assoc_opt x m) = i then M.add (List.remove_assoc x m) q acc else acc) p zero)

(* Whether x stands under a root, where it is no use as a letter. *)
let hidden x (p : t) = List.exists (fun l -> l <> x && List.exists (fun n -> Name n = x) (names l)) (letters p)

(* The same with one square root taken the other way round: s - 2 becomes -s - 2. *)
let turned root p =
  M.mapi (fun m q -> match List.assoc_opt root m with Some i when i mod 2 = 1 -> Q.neg q | _ -> q) p
