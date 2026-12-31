(* Works out the next statement for each operation. Nothing here is relied on: the
   checker confirms each result, so a mistake here is refused and not passed on. *)

open Expr

(* An operation that cannot be done here, why, and a condition to split on that would help. *)
exception Refused of string * statement option
let refuse ?split fmt = Printf.ksprintf (fun s -> raise (Refused (s, split))) fmt

let value = Poly.of_expr
let is_whole (f : Poly.frac) = Poly.is_const f.den

(* {1 Sides as sums}

   A side is some parts kept as they stand, such as 2 (x - 1)^2 or 1/x, and the
   rest, which is added up. *)

type side = { kept : (Q.t * expr) list; rest : Poly.t }

let rec numbered e : Q.t * expr option =         (* 2 (x - 1)^2 is 2 times (x - 1)^2 *)
  match e with
  | Apply ("real", [ Whole n ]) -> (Q.int n, None)
  | Apply ("negate", [ a ]) -> let q, r = numbered a in (Q.neg q, r)
  | Apply ("multiply", [ a; b ]) -> (
      let p, a = numbered a and q, b = numbered b in
      (Q.mul p q, match a, b with Some a, Some b -> Some O.(a * b) | None, r | r, None -> r))
  | Apply ("divide", [ a; b ]) -> (
      match numbered b with
      | q, None when not (Q.is_zero q) -> let p, a = numbered a in (Q.div p q, a)
      | _ -> let p, a = numbered a in (p, Some O.(Option.value ~default:(real 1) a / b)))
  | e -> (Q.one, Some e)

let one_term p = Poly.M.cardinal p <= 1

let add_kept kept (q, e) =
  let same (_, f) = try Poly.same e f with _ -> false in
  let q = match List.find_opt same kept with Some (r, _) -> Q.add q r | None -> q in
  if List.exists same kept then
    List.filter_map (fun k -> if same k then if Q.is_zero q then None else Some (q, snd k) else Some k) kept
  else kept @ [ (q, e) ]

let plain p = { kept = []; rest = p }
let add a b = { kept = List.fold_left add_kept a.kept b.kept; rest = Poly.add a.rest b.rest }
let scale k s = { kept = List.map (fun (q, e) -> (Q.mul k q, e)) s.kept; rest = Poly.scale k s.rest }

let rec side e =
  match e with
  | Apply ("add", [ a; b ]) -> add (side a) (side b)
  | Apply ("subtract", [ a; b ]) -> add (side a) (scale (Q.int (-1)) (side b))
  | Apply ("negate", [ a ]) -> scale (Q.int (-1)) (side a)
  | e -> (
      let f = value e in
      if is_whole f && one_term f.num then plain f.num
      else match numbered e with
        | q, Some e when Q.is_zero q -> ignore e; plain Poly.zero
        | q, Some (Apply (("add" | "subtract"), _) as e) when q = Q.one -> side e
        | q, Some e -> { kept = [ (q, e) ]; rest = Poly.zero }
        | q, None -> plain (Poly.const q))

let write x { kept; rest } =
  Poly.sum (List.map (fun (q, e) -> (q, Some e)) kept @ Poly.terms ~about:x rest)

(* {1 Products} *)

let rec factors e = match e with
  | Apply ("multiply", [ a; b ]) -> factors a @ factors b
  | Apply ("power", [ a; Whole n ]) when n > 1 -> List.map (fun (b, k) -> (b, k * n)) (factors a)
  | Apply ("negate", [ a ]) -> (real (-1), 1) :: factors a
  | Apply ("divide", [ a; Apply ("real", _) as d ]) -> factors a @ [ (O.(real 1 / d), 1) ]
  | e -> [ (e, 1) ]
let product fs =
  let one (e, n) = if n = 1 then e else power e n in
  match List.filter (fun (_, n) -> n > 0) fs with [] -> real 1 | f :: r -> List.fold_left (fun a f -> O.(a * one f)) (one f) r

let multiply_side x by s =
  let f = value by in
  if is_whole f && Poly.is_const f.num then scale (Q.div (Poly.to_const f.num) (Poly.to_const f.den)) s
  else
    let kept = List.map (fun (q, e) ->
        let g = value O.(e * by) in
        if is_whole g && not (is_whole (value e)) then plain (Poly.scale q g.num)
        else { kept = [ (q, if one_term f.num then O.(by * e) else O.(e * by)) ]; rest = Poly.zero }) s.kept in
    let rest =
      let g = Poly.fmul { num = s.rest; den = Poly.one } f in
      if is_whole g then plain g.num else side (Poly.write ~about:x g) in
    List.fold_left add rest kept

let divide_side x by e =
  let f = value by in
  let s = side e in
  if is_whole f && Poly.is_const f.num then scale (Q.div (Poly.to_const f.den) (Poly.to_const f.num)) s
  else
    let without t = (* t with one factor `by` fewer *)
      let fs = factors t in
      match List.find_opt (fun (b, _) -> try Poly.same b by with _ -> false) fs with
      | Some hit -> Some (product (List.map (fun g -> if g == hit then (fst g, snd g - 1) else g) fs))
      | None -> None in
    let parts = List.map (fun (q, t) -> Option.map (fun t -> (q, t)) (without t)) s.kept in
    let g = Poly.fmul { num = s.rest; den = Poly.one } (Poly.finv f) in
    if is_whole g && List.for_all Option.is_some parts then
      List.fold_left (fun acc p -> let q, t = Option.get p in add acc (scale q (side t))) (plain g.num) parts
    else
      let whole = value O.(e / by) in
      if is_whole whole then plain whole.num
      else { kept = [ (Q.one, if s.kept = [] then Poly.write ~about:x whole else O.(e / by)) ]; rest = Poly.zero }

(* {1 Factors} *)

let root_of_number (q : Q.t) =
  if Q.sign q < 0 then None
  else let r, m = Q.square_part q in if m = Q.one then Some r else None

(* The polynomial whose square is p, if there is one. *)
let square_root (p : Poly.t) =
  if Poly.is_zero p then Some p
  else
    let m, q = Poly.leading p in
    match root_of_number q with
    | Some r when List.for_all (fun (_, i) -> i mod 2 = 0) m ->
        let first = Poly.M.singleton (List.map (fun (l, i) -> (l, i / 2)) m) r in
        let fm, fq = Poly.leading first in
        let rec go s n =
          let left = Poly.sub p (Poly.mul s s) in
          if Poly.is_zero left then Some s
          else if n = 0 then None
          else
            let lm, lq = Poly.leading left in
            match Poly.divide_mono lm fm with
            | None -> None
            | Some m -> go (Poly.add s (Poly.M.singleton m (Q.div lq (Q.mul (Q.int 2) fq)))) (n - 1) in
        go first 12
    | _ -> None

(* Takes out the number and the letters common to every term. *)
let common (p : Poly.t) =
  let low = Poly.M.fold (fun m _ acc -> match acc with
    | None -> Some m
    | Some c -> Some (List.filter_map (fun (x, i) -> Option.map (fun j -> (x, min i j)) (List.assoc_opt x m)) c)) p None in
  let c = Poly.M.singleton (Option.value ~default:[] low) (Poly.content p) in
  (c, Option.get (Poly.exact_div p c))

let divisors q =
  if Q.compare (Q.abs q) (Q.int 100_000) > 0 then [] else
  let n = Q.top (Q.abs q) in List.filter (fun d -> n mod d = 0) (List.init n succ)

(* p as a product, with fractions for its numbers. *)
let factor x (p : Poly.t) =
  let lx = Poly.letter (Name x) in
  let rec split p =
    if Poly.is_const p || Poly.hidden (Name x) p then [ p ]
    else
      let c = Poly.coefficients (Name x) p in
      match c with
      | [| _ |] | [| _; _ |] -> [ p ]
      | _ -> (
          match c with
          | [| c; b; a |] -> (
              let four = Q.int 4 in
              match square_root (Poly.sub (Poly.mul b b) (Poly.scale four (Poly.mul a c))) with
              | None -> [ p ]
              | Some d ->
                  (* 4a p = (2a x + b - d)(2a x + b + d) *)
                  let tax = Poly.scale (Q.int 2) (Poly.mul a lx) in
                  let one = snd (common (Poly.add tax (Poly.sub b d))) in
                  (match Poly.exact_div p one with Some two -> [ one; two ] | None -> [ p ]))
          | _ ->
              let number i = if Poly.is_const c.(i) then Some (Poly.to_const c.(i)) else None in
              let n = Array.length c - 1 in
              let candidates = match number 0, number n with
                | Some low, Some high when Q.is_whole low && Q.is_whole high ->
                    List.concat_map (fun a -> List.concat_map (fun b -> [ (a, b); (-a, b) ]) (divisors high)) (divisors low)
                | _ -> [] in
              let try_ (a, b) =
                let r = Q.make a b in
                let one = Poly.sub (Poly.scale (Q.int (Q.bottom r)) lx) (Poly.const (Q.int (Q.top r))) in
                Option.map (fun two -> (one, two)) (Poly.exact_div p one) in
              match List.find_map try_ candidates with
              | Some (one, two) -> one :: split (snd (common two)) @ [ fst (common two) ]
              | None ->
                  (* a quadratic in x^2 *)
                  if n = 4 && Poly.is_zero c.(1) && Poly.is_zero c.(3) then
                    match square_root (Poly.sub (Poly.mul c.(2) c.(2)) (Poly.scale (Q.int 4) (Poly.mul c.(4) c.(0)))) with
                    | Some d ->
                        let one = snd (common (Poly.add (Poly.scale (Q.int 2) (Poly.mul c.(4) (Poly.pow lx 2))) (Poly.sub c.(2) d))) in
                        (match Poly.exact_div p one with Some two -> split one @ split two | None -> [ p ])
                    | None -> [ p ]
                  else [ p ]) in
  if Poly.is_zero p then [ (real 0, 1) ]
  else
    let c, p = common p in
    let parts = split p |> List.concat_map (fun p -> let c, p = common p in [ c; p ]) in
    (* x^2 - a and not a - x^2 *)
    let turned p =
      let c = Poly.coefficients (Name x) p in
      if Poly.M.for_all (fun _ q -> Q.sign q < 0) c.(Array.length c - 1) then Poly.neg p else p in
    let letters = List.filter (fun p -> not (Poly.is_const p)) parts |> List.map turned in
    let whole = Poly.exact_div (Poly.mul c p) (List.fold_left Poly.mul Poly.one letters) |> Option.value ~default:c in
    let grouped = List.fold_left (fun acc p ->
        match List.partition (fun (q, _) -> Poly.equal p q) acc with
        | [ (_, n) ], rest -> rest @ [ (p, n + 1) ]
        | _ -> acc @ [ (p, 1) ]) [] letters in
    let number, alone = match Poly.M.bindings whole with
      | [ (m, q) ] -> (q, m)                     (* 2a^2 is 2, and a twice *)
      | _ -> (Q.one, [ (Poly.to_expr whole, 1) ]) in
    (if number = Q.one then [] else [ (Poly.to_expr (Poly.const number), 1) ]) @ alone
    @ List.map (fun (p, n) -> (Poly.to_expr ~about:x p, n)) grouped
