(* Works statements out at exact values. It shares nothing with the checker but
   q.ml, so that the two can be compared. *)

open Vivace_mathematics
open Expr

exception No_value
exception Skip                   (* a root that is not a fraction *)

let rec value env e : Q.t = match e with
  | Name n -> List.assoc n env
  | Apply ("real", [ Whole n ]) -> Q.int n
  | Apply ("add", [ a; b ]) -> Q.add (value env a) (value env b)
  | Apply ("subtract", [ a; b ]) -> Q.sub (value env a) (value env b)
  | Apply ("negate", [ a ]) -> Q.neg (value env a)
  | Apply ("multiply", [ a; b ]) -> let a = value env a in Q.mul a (value env b)
  | Apply ("divide", [ a; b ]) ->
      let a = value env a and b = value env b in if Q.is_zero b then raise No_value else Q.div a b
  | Apply ("power", [ a; Whole n ]) -> let a = value env a in List.fold_left Q.mul Q.one (List.init n (fun _ -> a))
  | Apply ("sqrt", [ a ]) ->
      let a = value env a in
      if Q.sign a < 0 then raise No_value;
      let root n = let r = int_of_float (Stdlib.sqrt (float n)) in List.find_opt (fun r -> r * r = n) [ r - 1; r; r + 1 ] in
      (match root a.n, root a.d with Some n, Some d -> Q.make n d | _ -> raise Skip)
  | _ -> assert false

let rec truth env s = match s with
  | Apply ("true", []) -> true
  | Apply ("false", []) -> false
  | Apply ("and", [ a; b ]) -> truth env a && truth env b
  | Apply ("or", [ a; b ]) -> let a = truth env a in truth env b || a
  | Apply ("not", [ a ]) -> not (truth env a)
  | Apply ("equal", [ a; b ]) -> Q.compare (value env a) (value env b) = 0
  | Apply ("less", [ a; b ]) -> Q.compare (value env a) (value env b) < 0
  | Apply ("at-most", [ a; b ]) -> Q.compare (value env a) (value env b) <= 0
  | _ -> assert false

let points = List.concat_map (fun n -> [ Q.int n; Q.int (-n) ]) [ 0; 1; 2; 3; 4; 6 ]
             @ List.concat_map (fun (n, d) -> [ Q.make n d; Q.make (-n) d ]) [ (1, 2); (3, 2); (1, 3); (1, 4); (3, 4); (5, 4); (8, 9) ]
let grid = List.concat_map (fun a -> List.map (fun x -> [ ("a", a); ("x", x) ]) points) points
