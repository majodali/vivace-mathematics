(* Expressions of the core model (docs/model.md, sections 2 to 4), with the
   vocabulary of algebra. The other vocabularies come with their increments. *)

type ty =
  | Truth
  | Integer
  | Real
  | Point
  | Declared of string
  | Tuple of ty list
  | Set of ty
  | List of ty
  | Function of ty * ty

type expr =
  | Name of string
  | Bound of int
  | Whole of int
  | Apply of string * expr list
  | Call of expr * expr
  | Map of binder * expr
  | Tuple_of of expr list
  | Part of int * expr
  | By_case of (statement * expr) list

and binder = { hint : string; over : ty; where : statement }
and statement = expr

exception Ill_typed of string

let real n = Apply ("real", [ Whole n ])
(* Building expressions with the usual signs: O.(a + b). *)
module O = struct
  let ( + ) a b = Apply ("add", [ a; b ])
  let ( - ) a b = Apply ("subtract", [ a; b ])
  let ( * ) a b = Apply ("multiply", [ a; b ])
  let ( / ) a b = Apply ("divide", [ a; b ])
end
let neg a = Apply ("negate", [ a ])
let power a n = Apply ("power", [ a; Whole n ])
let sqrt a = Apply ("sqrt", [ a ])
let equal a b = Apply ("equal", [ a; b ])
let less a b = Apply ("less", [ a; b ])
let at_most a b = Apply ("at-most", [ a; b ])
let not_ a = Apply ("not", [ a ])
let both a b = Apply ("and", [ a; b ])
let either a b = Apply ("or", [ a; b ])
let true_ = Apply ("true", [])
let false_ = Apply ("false", [])

(* What each operation takes and gives. *)
let typing op args =
  match op, args with
  | ("true" | "false"), [] -> Some Truth
  | ("add" | "subtract" | "multiply"), [ a; b ] when a = b && (a = Real || a = Integer) -> Some a
  | "negate", [ (Real | Integer) as a ] -> Some a
  | "divide", [ Real; Real ] | "sqrt", [ Real ] | "real", [ Integer ] -> Some Real
  | "power", [ ((Real | Integer) as a); Integer ] -> Some a
  | ("less" | "at-most"), [ a; b ] when a = b && (a = Real || a = Integer) -> Some Truth
  | "equal", [ a; b ] when a = b -> Some Truth
  | "not", [ Truth ] | ("and" | "or"), [ Truth; Truth ] -> Some Truth
  | _ -> None

let rec type_of names = function
  | Name n -> (
      match List.assoc_opt n names with
      | Some t -> t
      | None -> raise (Ill_typed (n ^ " is not declared")))
  | Whole _ -> Integer
  | Apply (op, args) -> (
      match typing op (List.map (type_of names) args) with
      | Some t -> t
      | None -> raise (Ill_typed (op ^ " is given what it does not take")))
  | Bound _ | Call _ | Map _ | Tuple_of _ | Part _ | By_case _ ->
      raise (Ill_typed "this kind of expression comes with a later increment")

(* The names in an expression. *)
let rec names = function
  | Name n -> [ n ]
  | Apply (_, args) -> List.sort_uniq compare (List.concat_map names args)
  | _ -> []
let mentions n e = List.mem n (names e)

(* Puts [r] wherever [l] stands. *)
let rec replace l r e =
  if e = l then r
  else match e with Apply (op, args) -> Apply (op, List.map (replace l r) args) | e -> e

(* A name given a value, either way round: a = 0. *)
let gives_value = function
  | Apply ("equal", [ Name n; v ]) when not (mentions n v) -> Some (n, v)
  | Apply ("equal", [ v; Name n ]) when not (mentions n v) -> Some (n, v)
  | _ -> None

(* The parts of an `and`, and of an `or`. No part at all is `true`, and `false`. *)
let rec parts = function Apply ("and", [ a; b ]) -> parts a @ parts b | Apply ("true", []) -> [] | e -> [ e ]
let rec options = function Apply ("or", [ a; b ]) -> options a @ options b | Apply ("false", []) -> [] | e -> [ e ]
let any = function [] -> false_ | e :: r -> List.fold_left either e r

(* The opposite of a statement. *)
let rec opposite = function
  | Apply ("not", [ a ]) -> Some a
  | Apply ("equal", _) as a -> Some (not_ a)
  | Apply ("less", [ a; b ]) -> Some (at_most b a)
  | Apply ("at-most", [ a; b ]) -> Some (less b a)
  | Apply ("true", []) -> Some false_
  | Apply ("false", []) -> Some true_
  | Apply (("and" | "or") as o, [ a; b ]) -> (
      match opposite a, opposite b with
      | Some a, Some b -> Some (if o = "and" then either a b else both a b)
      | _ -> None)
  | _ -> None

(* What an expression needs in order to have a value, innermost first. *)
let rec owes e =
  match e with
  | Apply ("divide", [ a; b ]) -> owes a @ owes b @ [ not_ (equal b (real 0)) ]
  | Apply ("sqrt", [ a ]) -> owes a @ [ at_most (real 0) a ]
  | Apply ("power", [ a; Whole n ]) when n > 0 -> owes a
  | Apply ("power", [ a; Whole _ ]) -> owes a @ [ not_ (equal a (real 0)) ]
  | Apply (_, args) -> List.concat_map owes args
  | _ -> []
let owes e =
  List.fold_left (fun acc o -> if List.mem o acc then acc else acc @ [ o ]) [] (owes e)
