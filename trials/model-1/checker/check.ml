(* Throwaway, for trial 1. Reads a problem in the core's plain form, says whether
   it is well typed, and lists what is owed and not plainly known. It solves
   nothing and confirms no answer. The types follow docs/model.md. *)

type ty = Truth | Integer | Real | Point | Declared of string | Tuple of ty list
        | Set of ty | List of ty | Function of ty * ty

type expr =
  | Name of string
  | Bound of int
  | Whole of int
  | Apply of string * expr list
  | Call of expr * expr
  | Map of string * ty * expr * expr       (* hint, type, condition, body *)
  | Tuple_of of expr list
  | Part of int * expr
  | By_case of (expr * expr) list

exception Bad of string
let bad fmt = Printf.ksprintf (fun s -> raise (Bad s)) fmt

(* {1 The plain form} *)

type s = A of string | Q of string | L of s list

let read_all text =
  let n = String.length text and i = ref 0 and line = ref 1 in
  let rec skip () =
    if !i < n then match text.[!i] with
      | '\n' -> incr line; incr i; skip ()
      | ' ' | '\t' | '\r' -> incr i; skip ()
      | ';' -> while !i < n && text.[!i] <> '\n' do incr i done; skip ()
      | _ -> () in
  let upto stop = let j = !i in
    while !i < n && not (stop text.[!i]) do if text.[!i] = '\n' then incr line; incr i done;
    String.sub text j (!i - j) in
  let rec one () = match text.[!i] with
    | '(' -> let at = !line in incr i; many at []
    | ')' -> bad "line %d: a bracket closes that was not opened" !line
    | '"' -> let at = !line in incr i; let q = upto (( = ) '"') in
        if !i >= n then bad "line %d: a quote is not closed" at; incr i; Q q
    | _ -> A (upto (function ' ' | '\t' | '\r' | '\n' | '(' | ')' | '"' | ';' -> true | _ -> false))
  and many at acc = skip ();
    if !i >= n then bad "line %d: a bracket is not closed" at
    else if text.[!i] = ')' then (incr i; L (List.rev acc)) else many at (one () :: acc) in
  let rec all acc = skip (); if !i >= n then List.rev acc else all (one () :: acc) in
  all []

let rec show_s = function A a -> a | Q q -> "\"" ^ q ^ "\"" | L l -> "(" ^ String.concat " " (List.map show_s l) ^ ")"

(* {1 Types and expressions} *)

let rec show_ty = function
  | Truth -> "Truth" | Integer -> "Integer" | Real -> "Real" | Point -> "Point" | Declared s -> s
  | Tuple ts -> "(Tuple " ^ String.concat " " (List.map show_ty ts) ^ ")"
  | Set t -> "(Set " ^ show_ty t ^ ")" | List t -> "(List " ^ show_ty t ^ ")"
  | Function (a, b) -> "(Function " ^ show_ty a ^ " " ^ show_ty b ^ ")"

let declared = ref []            (* types the problem declares *)
let rec ty = function
  | A "Truth" -> Truth | A "Integer" -> Integer | A "Real" -> Real | A "Point" -> Point
  | A s when List.mem s !declared -> Declared s
  | L [ A "Set"; t ] -> Set (ty t) | L [ A "List"; t ] -> List (ty t)
  | L (A "Tuple" :: (_ :: _ :: _ as ts)) -> Tuple (List.map ty ts)
  | L [ A "Function"; a; b ] -> Function (ty a, ty b)
  | s -> bad "%s is not a type" (show_s s)

(* Applies [f] to names and bound variables, with the binders they stand under. *)
let rec walk f d e = match e with
  | Name _ | Bound _ -> f d e
  | Whole _ -> e
  | Apply (o, es) -> Apply (o, List.map (walk f d) es)
  | Call (a, b) -> Call (walk f d a, walk f d b)
  | Map (h, t, w, b) -> Map (h, t, walk f (d + 1) w, walk f (d + 1) b)
  | Tuple_of es -> Tuple_of (List.map (walk f d) es)
  | Part (i, e) -> Part (i, walk f d e)
  | By_case cs -> By_case (List.map (fun (c, e) -> (walk f d c, walk f d e)) cs)
let bind n = walk (fun d -> function Name m when m = n -> Bound d | e -> e) 0
let instantiate x = walk (fun d -> function Bound i when i = d -> x | e -> e) 0
let replace n x = walk (fun _ -> function Name m when m = n -> x | e -> e) 0

let yes = Apply ("true", [])
let no_ = function Apply ("not", [ a ]) -> a | a -> Apply ("not", [ a ])
let both a b = if a = yes then b else if b = yes then a else Apply ("and", [ a; b ])
let real n = Apply ("real", [ Whole n ])

let chained = [ "add"; "multiply"; "and"; "or"; "union"; "intersect" ]
let rec ex = function
  | A "true" -> yes | A "pi" -> Apply ("pi", [])
  | A s -> (match int_of_string_opt s with Some n -> Whole n | None -> Name s)
  | Q q -> bad "\"%s\" is not an expression" q
  | L [ A "map"; L (A x :: t :: w); body ] ->
      let w = match w with [] -> yes | [ w ] -> ex w | _ -> bad "in (map (%s ...)): write one condition, using `and`" x in
      Map (x, ty t, bind x w, bind x (ex body))
  | L (A "map" :: _) as s -> bad "%s: write (map (NAME TYPE CONDITION) BODY); the condition may be left out" (show_s s)
  | L [ A "call"; f; x ] -> Call (ex f, ex x)
  | L [ A "empty"; t ] -> let t = ty t in Apply ("set-of", [ Map ("x", t, yes, no_ yes) ])
  | L (A "tuple" :: (_ :: _ :: _ as es)) -> Tuple_of (List.map ex es)
  | L [ A "part"; A i; e ] -> (match int_of_string_opt i with Some i when i >= 1 -> Part (i, ex e) | _ -> bad "a part is counted from 1")
  | L (A "by-case" :: (_ :: _ as cs)) ->
      By_case (List.map (function L [ A "when"; c; e ] -> (ex c, ex e) | s -> bad "%s: write (when CONDITION VALUE)" (show_s s)) cs)
  | L (A o :: a :: b :: (_ :: _ as more)) when List.mem o chained ->
      List.fold_left (fun l r -> Apply (o, [ l; ex r ])) (Apply (o, [ ex a; ex b ])) more
  | L (A o :: es) -> Apply (o, List.map ex es)
  | s -> bad "%s: an operation is wanted first" (show_s s)

let env : (string * ty) list ref = ref []
let rec show = function
  | Name n -> n | Bound i -> Printf.sprintf "#%d" i | Whole n -> string_of_int n
  | Apply (("true" | "pi") as o, []) -> o
  | Apply (o, es) -> "(" ^ String.concat " " (o :: List.map show es) ^ ")"
  | Call (f, x) -> "(call " ^ show f ^ " " ^ show x ^ ")"
  | Map (h, t, w, b) -> let v = instantiate (Name h) in
      Printf.sprintf "(map (%s %s%s) %s)" h (show_ty t) (if w = yes then "" else " " ^ show (v w)) (show (v b))
  | Tuple_of es -> "(tuple " ^ String.concat " " (List.map show es) ^ ")"
  | Part (i, e) -> Printf.sprintf "(part %d %s)" i (show e)
  | By_case cs -> "(by-case " ^ String.concat " " (List.map (fun (c, e) -> "(when " ^ show c ^ " " ^ show e ^ ")") cs) ^ ")"

(* {1 Vocabulary: what each operation takes and gives} *)

let num = function Integer | Real -> true | _ -> false
let plane = Tuple [ Real; Real ]
let typing op args : ty option = match op, args with
  | "true", [] -> Some Truth
  | "pi", [] -> Some Real
  | ("add" | "subtract" | "multiply"), [ a; b ] when a = b && num a -> Some a
  | ("negate" | "abs"), [ a ] when num a -> Some a
  | "divide", [ Real; Real ] | "real-power", [ Real; Real ] -> Some Real
  | "power", [ a; Integer ] when num a -> Some a
  | ("sqrt" | "sin" | "cos" | "exp" | "log"), [ Real ] -> Some Real
  | "real", [ Integer ] -> Some Real
  | ("less" | "at-most"), [ a; b ] when a = b && num a -> Some Truth
  | "equal", [ a; b ] when a = b -> Some Truth
  | "not", [ Truth ] | ("and" | "or" | "implies" | "iff"), [ Truth; Truth ] -> Some Truth
  | ("for-every" | "there-is"), [ Function (_, Truth) ] -> Some Truth
  | "set-of", [ Function (t, Truth) ] -> Some (Set t)
  | "in", [ a; Set b ] when a = b -> Some Truth
  | ("union" | "intersect" | "minus"), [ Set a; Set b ] when a = b -> Some (Set a)
  | "product", [ Set a; Set b ] -> Some (Set (Tuple [ a; b ]))
  | "size", [ Set _ ] | "length", [ List _ ] -> Some Integer
  | "item", [ List a; Integer ] -> Some a
  | ("prime" | "even"), [ Integer ] | "divides", [ Integer; Integer ] -> Some Truth
  | "sum", [ Integer; Integer; Function (Integer, a) ] when num a -> Some a
  | "derivative", [ Function (Real, Real) ] -> Some (Function (Real, Real))
  | "integral", [ Real; Real; Function (Real, Real) ] -> Some Real
  | "area", [ Set t ] when t = plane || t = Point -> Some Real
  | "touches", [ Function (a, Real); Function (b, Real); c ] when a = b && b = c && (a = Real || a = plane) -> Some Truth
  | "distance", [ Point; Point ] | "angle", [ Point; Point; Point ] -> Some Real
  | "midpoint", [ Point; Point ] -> Some Point
  | ("line" | "circle"), [ Point; Point ] -> Some (Set Point)
  | _ -> None

let forms = [
  "true", "nothing"; "pi", "nothing"; "add", "two or more numbers of one type"; "multiply", "two or more numbers of one type";
  "subtract", "two numbers of one type"; "negate", "a number"; "abs", "a number"; "divide", "two Reals";
  "real-power", "two Reals"; "power", "a number and an Integer"; "sqrt", "a Real"; "sin", "a Real"; "cos", "a Real";
  "exp", "a Real"; "log", "a Real"; "real", "an Integer"; "less", "two numbers of one type"; "at-most", "two numbers of one type";
  "equal", "two values of one type"; "not", "a statement"; "and", "two or more statements"; "or", "two or more statements";
  "implies", "two statements"; "iff", "two statements"; "for-every", "a map that gives a statement"; "there-is", "a map that gives a statement";
  "set-of", "a map that gives a statement"; "in", "a value and a Set of its type"; "union", "Sets of one type"; "intersect", "Sets of one type";
  "minus", "two Sets of one type"; "product", "two Sets"; "size", "a Set"; "length", "a List"; "item", "a List and an Integer";
  "prime", "an Integer"; "even", "an Integer"; "divides", "two Integers"; "sum", "two Integers and a map from Integer to a number";
  "derivative", "a map from Real to Real"; "integral", "two Reals and a map from Real to Real"; "area", "a Set of pairs of Reals, or of Points";
  "touches", "two maps to Real and the place where they touch"; "distance", "two Points"; "angle", "three Points, the corner second";
  "midpoint", "two Points"; "line", "two Points"; "circle", "two Points: the centre, and one it goes through" ]

let rec type_of ctx e = match e with
  | Name n -> (match List.assoc_opt n !env with Some t -> t
      | None -> bad "%s is not declared%s" n (if List.mem_assoc n forms then ". It is an operation, and stands first in brackets" else ""))
  | Bound i -> List.nth ctx i
  | Whole _ -> Integer
  | Apply (o, es) -> let ts = List.map (type_of ctx) es in
      (match typing o ts, List.assoc_opt o forms with
       | Some t, _ -> t
       | None, None -> bad "%s is not an operation" o
       | None, Some takes ->
           bad "%s takes %s, and here it has %s, in %s%s" o takes
             (if ts = [] then "nothing" else String.concat " and " (List.map show_ty ts)) (show e)
             (if List.mem Integer ts && (List.mem Real ts || o = "divide" || o = "sqrt") then ". The real number 2 is (real 2)" else ""))
  | Call (f, x) -> (match type_of ctx f, type_of ctx x with
      | Function (a, b), t when a = t -> b
      | Function (a, _), t -> bad "%s is for %s, and here it has %s" (show f) (show_ty a) (show_ty t)
      | t, _ -> bad "%s is %s, not a map, and cannot be called" (show f) (show_ty t))
  | Map (_, t, w, b) -> truth (t :: ctx) w; Function (t, type_of (t :: ctx) b)
  | Tuple_of es -> Tuple (List.map (type_of ctx) es)
  | Part (i, e) -> (match type_of ctx e with
      | Tuple ts when i <= List.length ts -> List.nth ts (i - 1)
      | t -> bad "%s is %s, and has no part %d" (show e) (show_ty t) i)
  | By_case cs -> List.iter (fun (c, _) -> truth ctx c) cs;
      (match List.sort_uniq compare (List.map (fun (_, e) -> type_of ctx e) cs) with
       | [ t ] -> t | ts -> bad "the cases are of different types: %s" (String.concat ", " (List.map show_ty ts)))
and truth ctx e = match type_of ctx e with
  | Truth -> () | t -> bad "%s is %s, where a statement is wanted" (show e) (show_ty t)

(* {1 What is plainly known}

   Numbers are compared as polynomials with fractions for coefficients. What is
   not a sum, product or whole power is taken as a letter. This says "settled"
   only when it is; what it does not settle may still be true. *)

let rec gcd a b = if b = 0 then abs a else gcd b (a mod b)
let frac a b = let g = gcd a b in let g = if b < 0 then -g else g in (a / g, b / g)
let fadd (a, b) (c, d) = frac ((a * d) + (c * b)) (b * d) and fmul (a, b) (c, d) = frac (a * c) (b * d)
let tidy p = List.filter (fun (_, (c, _)) -> c <> 0) p |> List.sort compare
let padd p q = tidy (List.fold_left (fun acc (m, c) ->
  match List.assoc_opt m acc with Some d -> (m, fadd c d) :: List.remove_assoc m acc | None -> (m, c) :: acc) p q)
let scale k = List.map (fun (m, c) -> (m, fmul k c))
let pmul p q = List.fold_left (fun acc (m, c) -> padd acc (tidy (List.map (fun (n, d) -> (List.sort compare (m @ n), fmul c d)) q))) [] p
let const n = tidy [ ([], (n, 1)) ]
let rec poly e = match e with
  | Whole n -> const n
  | Apply ("real", [ e ]) -> poly e
  | Apply ("add", [ a; b ]) -> padd (poly a) (poly b)
  | Apply ("subtract", [ a; b ]) -> padd (poly a) (scale (-1, 1) (poly b))
  | Apply ("negate", [ a ]) -> scale (-1, 1) (poly a)
  | Apply ("multiply", [ a; b ]) -> pmul (poly a) (poly b)
  | Apply ("power", [ a; Whole n ]) when n >= 1 && n <= 8 -> let p = poly a in List.fold_left (fun acc _ -> pmul acc p) (const 1) (List.init n Fun.id)
  | Apply ("divide", [ a; b ]) -> (match poly b with [ ([], (c, d)) ] when c <> 0 -> scale (frac d c) (poly a) | _ -> [ ([ show e ], (1, 1)) ])
  | e -> [ ([ show e ], (1, 1)) ]

type fact = Zero of (string list * (int * int)) list | Pos of (string list * (int * int)) list
          | Nonneg of (string list * (int * int)) list | Nonzero of (string list * (int * int)) list | Said of expr
(* One form for facts that differ by a factor: positive, or any where only 0 matters. *)
let unit_ sign p = match p with
  | [] -> [] | (_, (a, b)) :: _ -> scale (if sign then frac b (abs a) else frac b a) p
let fact numeric e = match e with
  | Apply ("equal", [ a; b ]) when numeric a -> Zero (unit_ false (padd (poly a) (scale (-1, 1) (poly b))))
  | Apply ("not", [ Apply ("equal", [ a; b ]) ]) when numeric a -> Nonzero (unit_ false (padd (poly a) (scale (-1, 1) (poly b))))
  | Apply ("less", [ a; b ]) | Apply ("not", [ Apply ("at-most", [ b; a ]) ]) -> Pos (unit_ true (padd (poly b) (scale (-1, 1) (poly a))))
  | Apply ("at-most", [ a; b ]) | Apply ("not", [ Apply ("less", [ b; a ]) ]) -> Nonneg (unit_ true (padd (poly b) (scale (-1, 1) (poly a))))
  | Apply ("equal", [ a; b ]) -> Said (Apply ("equal", List.sort compare [ a; b ]))
  | Apply ("not", [ Apply ("equal", [ a; b ]) ]) -> Said (no_ (Apply ("equal", List.sort compare [ a; b ])))
  | e -> Said e
let rec parts = function
  | Apply ("and", [ a; b ]) -> parts a @ parts b
  | Apply ("not", [ Apply ("or", [ a; b ]) ]) -> parts (no_ a) @ parts (no_ b)
  | e -> [ e ]
(* Squares with positive coefficients are never below 0. *)
let rec paired = function a :: b :: r when a = b -> paired r | [] -> true | _ -> false
let never_below p = List.for_all (fun (m, (c, _)) -> c > 0 && paired m) p
let above p = never_below p && List.mem_assoc [] p
let rec settled numeric known e = match e with
  | Apply ("true", []) -> true
  | Apply ("and", [ a; b ]) -> settled numeric known a && settled numeric known b
  | Apply ("or", [ a; b ]) -> settled numeric known a || settled numeric known b || no_ a = b || no_ b = a
  | Apply ("not", [ Apply ("and", [ a; b ]) ]) -> no_ a = b || no_ b = a
  | _ ->
      let facts = List.map (fact numeric) (List.concat_map parts known) in
      let has f = List.mem f facts and minus p = scale (-1, 1) p in
      let u s p = unit_ s p in
      match fact numeric e with
      | Zero p -> p = [] || has (Zero p)
      | Pos p -> above p || has (Pos p)
      | Nonneg p -> never_below p || has (Pos p) || has (Nonneg p) || has (Zero (u false p))
      | Nonzero p -> above p || above (minus p) || (match p with [ ([], _) ] -> true | _ -> false)
                     || has (Nonzero p) || has (Pos (u true p)) || has (Pos (u true (minus p)))
      | Said e -> has (Said e)

(* {1 What is owed} *)

let defs : (string * expr) list ref = ref []
let takes : (string * expr list) list ref = ref []

let needs op es = match op, es with
  | "divide", [ _; b ] -> [ no_ (Apply ("equal", [ b; real 0 ])) ]
  | "sqrt", [ a ] -> [ Apply ("at-most", [ real 0; a ]) ]
  | "log", [ a ] | "real-power", [ a; _ ] -> [ Apply ("less", [ real 0; a ]) ]
  | "power", [ _; Whole n ] when n > 0 -> []
  | "power", [ a; k ] -> let zero = (match type_of [] a with Real -> real 0 | _ -> Whole 0 | exception Bad _ -> real 0) in
      [ Apply ("or", [ no_ (Apply ("equal", [ a; zero ])); Apply ("less", [ Whole 0; k ]) ]) ]
  | ("line" | "circle"), [ a; b ] -> [ no_ (Apply ("equal", [ a; b ])) ]
  | "angle", [ a; b; c ] -> [ no_ (Apply ("equal", [ a; b ])); no_ (Apply ("equal", [ c; b ])) ]
  | "item", [ l; k ] -> [ Apply ("at-most", [ Whole 1; k ]); Apply ("at-most", [ k; Apply ("length", [ l ]) ]) ]
  | "size", [ s ] -> [ Apply ("is-finite", [ s ]) ]
  | "integral", [ a; b; f ] -> [ Apply ("has-an-integral", [ f; a; b ]) ]
  | "area", [ s ] -> [ Apply ("has-an-area", [ s ]) ]
  | _ -> []

let fresh h = let rec go h = if List.mem_assoc h !env then go (h ^ "'") else h in go h

(* [known] is what holds where the expression stands: the condition of a case or
   binder, and what comes before it in `and`, `or` and `implies`. *)
let rec owes known e : (expr list * expr) list = match e with
  | Name _ | Bound _ | Whole _ -> []
  | Apply (("and" | "implies"), [ a; b ]) -> owes known a @ owes (a :: known) b
  | Apply ("or", [ a; b ]) -> owes known a @ owes (no_ a :: known) b
  | Apply ("sum", [ a; b; f ]) ->
      let f = match f with
        | Map (h, t, w, body) -> Map (h, t, both w (both (Apply ("at-most", [ a; Bound 0 ])) (Apply ("at-most", [ Bound 0; b ]))), body)
        | f -> f in
      owes known a @ owes known b @ owes known f
  | Apply (o, es) ->
      List.concat_map (owes known) es
      @ List.map (fun n ->
          let filled = List.filter_map (fun (o', at) -> if o' = o then
            Some (List.fold_left2 (fun acc x v -> both acc (Apply ("equal", [ x; v ]))) yes es at) else None) !takes in
          (known, List.fold_left (fun n f -> Apply ("or", [ n; f ])) n filled)) (needs o es)
  | Call (f, x) ->
      owes known f @ owes known x
      @ (match (match f with Name n -> Option.value ~default:f (List.assoc_opt n !defs) | _ -> f) with
         | Map (_, _, w, _) -> [ (known, instantiate x w) ]
         | f -> [ (known, Apply ("is-defined-at", [ f; x ])) ])
  | Map (h, t, w, b) ->
      let h = fresh h in
      let old = !env in env := (h, t) :: old;
      let v = instantiate (Name h) in
      let r = owes known (v w) @ owes (v w :: known) (v b) in
      let r = List.map (fun (k, o) -> (k, o)) r in
      let r = List.filter (fun (k, o) -> not (settled numeric k o)) r in
      env := old; r
  | Tuple_of es -> List.concat_map (owes known) es
  | Part (_, e) -> owes known e
  | By_case cs ->
      let cover = List.map fst cs |> function c :: r -> List.fold_left (fun a b -> Apply ("or", [ a; b ])) c r | [] -> yes in
      let rec apart = function c :: r -> List.map (fun d -> (known, no_ (both c d))) r @ apart r | [] -> [] in
      List.concat_map (fun (c, e) -> owes known c @ owes (c :: known) e) cs @ ((known, cover) :: apart (List.map fst cs))
and numeric e = match type_of [] e with t -> num t | exception Bad _ -> false

(* {1 Problems} *)

let problems = ref 0 and owed = ref 0
let say fmt = Printf.printf (fmt ^^ "\n")
let said = Hashtbl.create 50     (* a thing owed twice in one place is listed once *)
let owe line = if not (Hashtbl.mem said line) then (Hashtbl.add said line (); incr owed; say "%s" line)
let fault where m = incr problems; say "PROBLEM  %s: %s" where m
let list_owed ?(label = "owed") where known e =
  let known' = List.filter (( <> ) yes) known in
  List.iter (fun (k, o) ->
      owe (Printf.sprintf "%-8s %s: %s%s" label where (show o)
        (match List.filter (( <> ) yes) k with [] -> "" | k -> "\n         knowing " ^ String.concat ", " (List.sort_uniq compare (List.map show k)))))
    (List.sort_uniq compare (List.filter (fun (k, o) -> not (settled numeric k o)) (owes known' e)))
let attempt where f = try f () with Bad m -> fault where m
let statement where known s = let e = ex s in truth [] e; list_owed where known e; e
let declare n t = if List.mem_assoc n !env then bad "%s is declared twice" n; env := (n, t) :: !env

let levels = [ "proved"; "attested"; "tested"; "proposed" ]

let check_problem title sections =
  say "== %s" title; Hashtbl.reset said;
  env := []; defs := []; takes := []; declared := [];
  let known = ref [] and added = ref [] and unknowns = ref [] and condition = ref None and order = ref [] and answered = ref false in
  let given = function
    | L [ A "let-be"; A n; t ] -> declare n (ty t)
    | L [ A "declare-type"; A n ] -> declared := n :: !declared
    | L [ A "let"; A n; e ] -> let e = ex e in let t = type_of [] e in list_owed ("given " ^ n) !known e; declare n t; defs := (n, e) :: !defs
    | L [ A "suppose"; s ] -> let e = statement "suppose" !known s in known := !known @ [ e ]
    | L [ A "take"; L (A o :: args); v ] ->
        let args = List.map ex args in let e = Apply (o, args) in
        let v = ex v in if type_of [] e <> type_of [] v then bad "take: %s and %s are of different types" (show e) (show v);
        if List.for_all (settled numeric !known) (needs o args) then bad "take: %s already has a value" (show e);
        takes := (o, args) :: !takes
    | s -> bad "%s: write (let-be NAME TYPE), (let NAME VALUE), (suppose STATEMENT), (take EXPRESSION VALUE) or (declare-type NAME)" (show_s s) in
  (* A solution gives each unknown a value. Its parts are made in order. *)
  let solution where case parts =
    let env0 = !env and defs0 = !defs in
    let here = ref (case :: !known) and got = ref [] in
    let rec part = function
      | L [ A "is"; A n; e ] ->
          let e = ex e in let t = type_of [] e in
          list_owed (where ^ ", " ^ n) !here e;
          (match List.assoc_opt n !unknowns with
           | Some u -> if u <> t then bad "%s is %s, and is given %s" n (show_ty u) (show_ty t);
               if List.mem_assoc n !got then bad "%s is given two values in one solution" n; got := (n, e) :: !got
           | None -> declare n t; defs := (n, e) :: !defs)
      | L (A "pick" :: A n :: from :: w) ->
          let s = ex from in
          (match type_of [] s with
           | Set t -> list_owed (where ^ ", pick " ^ n) !here s;
               let whole = Map (n, t, yes, bind n (both (Apply ("in", [ Name n; s ])) (match w with [] -> yes | [ w ] -> ex w | _ -> bad "pick takes one condition"))) in
               truth [] (Apply ("there-is", [ whole ]));
               owe (Printf.sprintf "owed     %s, pick %s: there is one: %s" where n (show (Apply ("there-is", [ whole ]))));
               (match List.assoc_opt n !unknowns with
                | Some u -> if u <> t then bad "%s is %s, and is picked from %s" n (show_ty u) (show_ty (Set t)); got := (n, Name n) :: !got
                | None -> declare n t);
               here := !here @ (match whole with Map (_, _, _, b) -> parts_of (instantiate (Name n) b) | _ -> [])
           | t -> bad "pick %s: from a Set, and this is %s" n (show_ty t))
      | s -> bad "%s: write (is NAME VALUE) or (pick NAME SET CONDITION)" (show_s s)
    and parts_of e = List.filter (( <> ) yes) (match e with Apply ("and", [ a; b ]) -> [ a; b ] | e -> [ e ]) in
    attempt where (fun () ->
      List.iter part parts;
      (match List.filter (fun (n, _) -> not (List.mem_assoc n !got)) !unknowns with
       | [] -> () | (n, _) :: _ -> bad "%s is asked for and has no value here" n);
      (* The condition must be defined at the solution. *)
      Option.iter (fun c -> let c = List.fold_left (fun c (n, e) -> replace n e c) c !got in
        list_owed (where ^ ", put in the condition") !here c) !condition);
    env := env0; defs := defs0 in
  let solutions where case l = List.iteri (fun i s ->
    let where = if List.length l > 1 then Printf.sprintf "%s, solution %d" where (i + 1) else where in
    match s with
    | A "none" -> if List.length l > 1 then attempt where (fun () -> bad "none stands beside other solutions")
    | L (A "solution" :: parts) -> solution where case parts
    | s -> solution where case [ s ]) l in
  let reason = function L [ A ("by" | "cites"); Q _ ] -> () | s -> bad "%s: write (by \"...\") or (cites \"...\")" (show_s s) in
  let rec working known = List.iter (fun s -> attempt "working" (fun () -> match s with
    | L [ A "start"; e ] -> let e = ex e in ignore (type_of [] e); list_owed "working, start" known e
    | L (A ("same" | "may-add" | "may-lose" | "so" as r) :: st :: why) -> ignore (statement ("working, " ^ r) known st); List.iter reason why
    | L (A "equals" :: e :: why) -> let e = ex e in ignore (type_of [] e); list_owed "working, equals" known e; List.iter reason why
    | L [ A "try"; L parts; A ("holds" | "fails") ] ->
        List.iter (function L [ A "is"; A _; e ] -> let e = ex e in ignore (type_of [] e); list_owed "working, try" known e | s -> bad "%s: write (is NAME VALUE)" (show_s s)) parts
    | L (A "cases" :: cs) -> cases "working" (fun c lines -> working (c :: known) lines) known cs
    | L [ A "induction"; A n; L (A "first" :: a); L (A "next" :: b) ] ->
        if List.assoc_opt n !env <> Some Integer then bad "induction is on an Integer that is declared"; working known a; working known b
    | L [ A "let"; A n; e ] -> let e = ex e in let t = type_of [] e in list_owed ("working, " ^ n) known e; declare n t; defs := (n, e) :: !defs
    | s -> bad "%s is not a line of working" (show_s s)))
  and cases : 'a. string -> (expr -> s list -> unit) -> expr list -> s list -> unit = fun where body known cs ->
    let conditions = List.filter_map (function
      | L (A "when" :: c :: rest) -> let r = ref None in
          attempt (where ^ ", case " ^ show_s c) (fun () -> let c = statement (where ^ ", case") known c in r := Some c; body c rest); !r
      | s -> attempt where (fun () -> bad "%s: write (when CONDITION ...)" (show_s s)); None) cs in
    match conditions with
    | c :: r when List.length conditions = List.length cs ->
        let cover = List.fold_left (fun a b -> Apply ("or", [ a; b ])) c r in
        if not (settled numeric known cover) then owe (Printf.sprintf "owed     %s: the cases leave nothing out: %s" where (show cover))
    | _ -> () in
  let claim = function
    | L (A "claim" :: A ("answer" | "right" | "complete" | "covering") :: A l :: rest) when List.mem l levels ->
        List.iter (function Q _ | L [ A "rests-on"; Q _ ] -> () | s -> bad "%s: write \"how\" or (rests-on \"...\")" (show_s s)) rest
    | s -> bad "%s: write (claim answer|right|complete|covering proved|attested|tested|proposed \"how\")" (show_s s) in
  let section s =
    let place = match s with L (A n :: _) -> n | s -> show_s s in
    if List.mem place !order then fault place "is said twice"; order := place :: !order;
    match s with
    | L (A "given" :: gs) -> List.iter (fun g -> attempt "given" (fun () -> given g)) gs
    | L [ A "find"; L (A ("every" | "the" | "one") :: (_ :: _ as us)); c ] -> attempt "find" (fun () ->
        List.iter (function L [ A n; t ] -> declare n (ty t); unknowns := !unknowns @ [ (n, List.assoc n !env) ] | s -> bad "%s: write (NAME TYPE)" (show_s s)) us;
        let c = ex c in truth [] c; condition := Some c;
        added := List.filter_map (fun (k, o) -> if List.for_all (fun k -> List.mem k !known) k && not (settled numeric !known o) then Some o else None) (owes !known c);
        let before = !owed in list_owed ~label:"added" "to the condition" !known c; owed := before)
    | L [ A "decide"; c ] -> attempt "decide" (fun () -> ignore (statement "decide" !known c))
    | L [ A "answer"; A ("yes" | "no") ] when !unknowns = [] -> answered := true
    | L [ A "answer"; A "no"; L (A "for-instance" :: parts) ] when !unknowns = [] -> answered := true;
        List.iter (function
          | L [ A "is"; A n; e ] -> attempt "for instance" (fun () -> let e = ex e in let t = type_of [] e in list_owed ("for instance, " ^ n) !known e;
              match List.assoc_opt n !env with Some u when u <> t -> bad "%s is %s, and is given %s" n (show_ty u) (show_ty t) | _ -> ())
          | s -> attempt "for instance" (fun () -> bad "%s: write (is NAME VALUE)" (show_s s))) parts
    | L (A "answer" :: L [ A "not-known"; Q _ ] :: []) -> answered := true
    | L (A "answer" :: (L (A "when" :: _) :: _ as cs)) when !unknowns <> [] -> answered := true;
        cases "answer" (fun c sols -> if sols = [] then bad "a case with no solutions says none";
          solutions ("answer, when " ^ show c) c sols) !known cs
    | L (A "answer" :: (_ :: _ as sols)) when !unknowns <> [] -> answered := true; solutions "answer" yes sols
    | L (A "answer" :: _) -> fault "answer" (if !unknowns = [] then "this question is to `decide`, or its `find` could not be read. To decide, write yes, or no with (for-instance ...)" else "write solutions, or (when CONDITION SOLUTION ...), or none")
    | L (A "working" :: lines) -> let e0 = !env and d0 = !defs in working (!known @ !added) lines; env := e0; defs := d0
    | L (A "claims" :: cs) -> List.iter (fun c -> attempt "claims" (fun () -> claim c)) cs
    | s -> fault "problem" (Printf.sprintf "%s is not a part of a problem. The parts are given, find or decide, answer, working, claims" (show_s s)) in
  List.iter section sections;
  if not (List.mem "find" !order || List.mem "decide" !order) then fault "problem" "nothing is asked: write find or decide";
  if not !answered then say "open     there is no answer";
  if not (List.mem "claims" !order) then say "open     nothing says how far the answer is proved"

let () =
  if Array.length Sys.argv <> 2 then (prerr_endline "usage: check FILE"; exit 2);
  let text = In_channel.with_open_bin Sys.argv.(1) In_channel.input_all in
  (try List.iter (function
      | L (A "problem" :: Q t :: sections) -> check_problem t sections
      | s -> fault "file" (Printf.sprintf "%s: write (problem \"title\" ...)" (show_s s))) (match read_all text with [] -> bad "the file is empty" | l -> l)
   with Bad m -> fault "file" m);
  say "%s, %d owed" (if !problems = 0 then "well typed" else Printf.sprintf "%d problem%s" !problems (if !problems = 1 then "" else "s")) !owed;
  exit (if !problems = 0 then 0 else 1)
