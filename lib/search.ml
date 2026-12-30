(* Looks for a sum that shows a list of knowns to be impossible (signs.ml). Nothing
   here is relied on: what it finds is checked there. It looks only among a few
   products, and only for so long, so it can fail to find a sum that exists. *)

open Expr
open Signs

(* Finds c >= 0 with rows * c = right, or nothing. The simplex method, first phase,
   taking the first column that helps so that it always ends. *)
let feasible (rows : Q.t array array) (right : Q.t array) =
  let m = Array.length rows and n = if rows = [||] then 0 else Array.length rows.(0) in
  let t = Array.init m (fun i ->
      let flip = Q.sign right.(i) < 0 in
      let s q = if flip then Q.neg q else q in
      Array.init (n + m + 1) (fun j ->
          if j < n then s rows.(i).(j) else if j < n + m then (if j - n = i then Q.one else Q.zero) else s right.(i))) in
  let base = Array.init m (fun i -> n + i) in
  (* what each column still brings; the made-up columns, from n on, are never entered *)
  let gain = Array.init (n + m + 1) (fun j -> Array.fold_left (fun sum r -> Q.add sum r.(j)) Q.zero t) in
  let rec go steps =
    if steps = 0 then None
    else if Q.is_zero gain.(n + m) then begin
      let c = Array.make n Q.zero in
      Array.iteri (fun i b -> if b < n then c.(b) <- t.(i).(n + m)) base;
      Some c
    end
    else
      let rec entering j = if j >= n then None else if Q.sign gain.(j) > 0 then Some j else entering (j + 1) in
      match entering 0 with
      | None -> None
      | Some j ->
          let best = ref None in
          Array.iteri (fun i r ->
              if Q.sign r.(j) > 0 then
                let ratio = Q.div r.(n + m) r.(j) in
                match !best with
                | Some (k, b) when Q.compare b ratio < 0 || (Q.compare b ratio = 0 && base.(k) < base.(i)) -> ()
                | _ -> best := Some (i, ratio)) t;
          match !best with
          | None -> None
          | Some (i, _) ->
              let d = t.(i).(j) in
              t.(i) <- Array.map (fun q -> Q.div q d) t.(i);
              let pivot = t.(i) in
              let clear r =
                let f = r.(j) in
                if not (Q.is_zero f) then
                  Array.iteri (fun l p -> if not (Q.is_zero p) then r.(l) <- Q.sub r.(l) (Q.mul f p)) pivot in
              Array.iteri (fun k r -> if k <> i then clear r) t;
              clear gain;
              base.(i) <- j;
              Q.spend (m * (n + m) / 10);
              go (steps - 1) in
  if n = 0 then None else go 400

let product known p =
  List.fold_left (fun acc s -> Poly.mul acc (match s with
    | Known i -> (List.nth known i).p | Root r -> Poly.letter r | Square q -> Poly.mul q q)) Poly.one p

(* How far the search goes. Past this it says nothing, so that no operation takes long. *)
let most_products = 200
let most_terms = 60

(* A sum of these products that comes to 0, with something above 0 in it. *)
let among known (products : source list list) =
  let above = List.for_all (function Known i -> (List.nth known i).strict | _ -> false) in
  let all = List.map (fun p -> (p, product known p)) products in
  let monos = List.concat_map (fun (_, p) -> List.map fst (Poly.M.bindings p)) all |> List.sort_uniq compare in
  if List.length monos > most_terms then None else
  let columns = Array.of_list all in
  let rows = List.map (fun m -> Array.map (fun (_, p) -> Option.value ~default:Q.zero (Poly.M.find_opt m p)) columns) monos in
  let last = Array.map (fun (p, _) -> if above p then Q.one else Q.zero) columns in
  let rows = Array.of_list (rows @ [ last ]) in
  let right = Array.init (Array.length rows) (fun i -> if i = Array.length rows - 1 then Q.one else Q.zero) in
  Option.map (fun c ->
      List.filteri (fun i _ -> Q.sign c.(i) > 0) (List.mapi (fun i (p, _) -> (c.(i), p)) all))
    (feasible rows right)

(* Squares worth trying: of each letter, of sums and differences of two, and the one
   that completes each quadratic. *)
let squares known =
  let ps = List.map (fun k -> k.p) known in
  (* u + v r with a root r, times u - v r *)
  let ps = ps @ List.concat_map (fun p ->
      List.filter_map (function Apply ("sqrt", _) as r -> Some (Poly.mul p (Poly.turned r p)) | _ -> None) (Poly.letters p)) ps in
  let letters = List.concat_map Poly.letters ps |> List.sort_uniq compare in
  let l = List.map Poly.letter letters in
  let rec pairs = function [] -> [] | a :: r -> List.concat_map (fun b -> [ Poly.add a b; Poly.sub a b ]) r @ pairs r in
  let completed = List.concat_map (fun p -> List.filter_map (fun x ->
      if Poly.hidden x p then None
      else match Poly.coefficients x p with
        | [| _; b; a |] when not (Poly.is_zero b) ->
            if Poly.is_const a then Some (Poly.add (Poly.scale (Q.mul (Q.int 2) (Poly.to_const a)) (Poly.letter x)) b)
            else Some (Poly.add (Poly.scale (Q.int 2) (Poly.mul a (Poly.letter x))) b)
        | _ -> None) letters) ps in
  let half = List.filter_map (fun p -> match Poly.leading p with (_, _) when Poly.is_const p -> None | _ -> Some p | exception Not_found -> None) in
  l @ pairs l @ completed |> half |> List.fold_left (fun acc p -> if List.exists (Poly.equal p) acc then acc else p :: acc) [] |> List.rev

(* Where p is taken to be 0: p cannot be 0 if p^2 is made of things above 0, nor
   if it divides something above 0. *)
let by_division known =
  let indexed = List.mapi (fun i k -> (i, k.p, k.strict)) known in
  let strict = List.filter (fun (_, _, s) -> s) indexed in
  let made_of i j p =
    let rec go left used = function
      | _ when Poly.is_const left && not (Poly.is_zero left) ->
          Some [ (Q.one, used); (Q.inv (Poly.to_const left), [ Known i; Known j ]) ]
      | [] -> None
      | (k, q, _) :: r as all -> (
          match Poly.exact_div left q with
          | Some left when List.length used < 8 && not (Poly.is_const q) -> go left (Known k :: used) all
          | _ -> go left used r) in
    go (Poly.mul p p) [] strict in
  let divides i j p =
    let whole = List.concat_map (fun (k, _, _) -> [ Known k ]) strict in
    let try_ sources = Option.map (fun h ->
        [ (Q.one, sources @ sources); (Q.one, [ Square h; Known i; Known j ]) ]) (Poly.exact_div (product known sources) p) in
    List.find_map try_
      (List.concat_map (fun s -> [ s; s @ s; s @ s @ s ]) (List.map (fun s -> [ s ]) whole @ [ whole ])) in
  List.find_map (fun (i, p, _) ->
      match List.find_opt (fun (_, q, _) -> Poly.equal q (Poly.neg p)) indexed with
      | Some (j, _, _) when not (Poly.is_zero p) -> (
          match made_of i j p with Some e -> Some e | None -> divides i j p)
      | _ -> None) indexed

(* [hints] are squares that stand in the statements themselves, as (a x + 1)^2. *)
let find ?(hints = []) known : evidence option =
  let n = List.length known in
  let singles = List.init n (fun i -> [ Known i ]) @ List.map (fun r -> [ Root r ]) (roots known) in
  let sq = List.map (fun q -> [ Square q ]) (hints @ squares known) in
  let rec pairs = function [] -> [] | a :: r -> List.map (fun b -> a @ b) (a :: r) @ pairs r in
  let first = ([] :: singles) @ sq in
  let two = pairs singles in
  (* the last ones are what is to be shown impossible *)
  let last = List.filteri (fun i _ -> i >= n - 2) (List.init n (fun i -> [ Known i ])) in
  let among_these products () = if List.length products > most_products then None else among known products in
  let tries = [
    among_these first;
    (fun () -> by_division known);
    among_these (first @ two);
    among_these (first @ two @ List.concat_map (fun q -> List.map (fun s -> q @ s) singles) sq);
    among_these (first @ two @ List.concat_map (fun g -> List.map (fun p -> g @ p) two) last) ] in
  List.find_map (fun attempt ->
      match attempt () with
      | Some e when impossible known e -> Some e
      | _ | exception (Q.Too_large | Poly.Not_algebra _ | Poly.No_value _) -> None) tries
