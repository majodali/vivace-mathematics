(* Ordinary notation, read and written: a x^2 + 2x + 1 = 0. Text that has more
   than one reading is refused, with the ways it could be written
   (docs/model.md, section 10). *)

open Expr

exception Refused of string
let refuse fmt = Printf.ksprintf (fun s -> raise (Refused s)) fmt

(* {1 Writing} *)

(* How tightly each form holds: a sum 1, a product or quotient 2, a power 3, the rest 4. *)
let rec level = function
  | Apply (("add" | "subtract" | "negate"), _) -> 1
  | Apply ("real", [ e ]) -> level e
  | Whole n when n < 0 -> 1
  | Apply (("multiply" | "divide"), _) -> 2
  | Apply ("power", _) -> 3
  | _ -> 4

let is_digit c = c >= '0' && c <= '9'
let is_letter c = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')

let rec show e =
  let at n e = if level e < n then "(" ^ show e ^ ")" else show e in
  match e with
  | Name n -> n
  | Whole n -> string_of_int n
  | Apply ("real", [ e ]) -> show e
  | Apply ("add", [ a; b ]) -> show a ^ " + " ^ at 2 b
  | Apply ("subtract", [ a; b ]) -> show a ^ " - " ^ at 2 b
  | Apply ("negate", [ a ]) -> "-" ^ at 2 a
  | Apply ("multiply", [ a; b ]) ->
      let l = (match a with Apply ("divide", _) -> "(" ^ show a ^ ")" | _ -> at 2 a) and r = at 3 b in
      let last = l.[String.length l - 1] and first = r.[0] in
      if is_digit first then l ^ "*" ^ r
      else if last = ')' && first = '(' then l ^ r
      else if String.for_all is_digit l && is_letter first && level b < 4 || (String.for_all is_digit l && (match b with Name _ -> true | _ -> false)) then l ^ r
      else l ^ " " ^ r
  | Apply ("divide", [ a; b ]) ->
      (match a with Apply ("divide", _) -> "(" ^ show a ^ ")" | _ -> at 2 a) ^ "/" ^ at 3 b
  | Apply ("power", [ a; b ]) -> at 4 a ^ "^" ^ at 4 b
  | Apply ("sqrt", [ a ]) -> "sqrt(" ^ show a ^ ")"
  | Apply ("equal", [ a; b ]) -> show a ^ " = " ^ show b
  | Apply ("not", [ Apply ("equal", [ a; b ]) ]) -> show a ^ " != " ^ show b
  | Apply ("less", [ a; b ]) -> compare_ a "<" ">" b
  | Apply ("at-most", [ a; b ]) -> compare_ a "<=" ">=" b
  | Apply ("not", [ a ]) -> "not (" ^ show a ^ ")"
  | Apply ("and", [ a; b ]) -> join "or" a ^ " and " ^ join "or" b
  | Apply ("or", [ a; b ]) -> join "and" a ^ " or " ^ join "and" b
  | Apply (op, []) -> op
  | Apply (op, args) -> op ^ "(" ^ String.concat ", " (List.map show args) ^ ")"
  | _ -> "?"
(* 0 < a is easier to read as a > 0 *)
and compare_ a op back b =
  if names a = [] && names b <> [] then show b ^ " " ^ back ^ " " ^ show a
  else show a ^ " " ^ op ^ " " ^ show b
and join other e = match e with Apply (o, _) when o = other -> "(" ^ show e ^ ")" | _ -> show e

(* {1 Mathematics inside a message}

   It stands between two marks, so that a page can set it as mathematics. The text
   form takes the marks out. *)

let said e = "\001" ^ show e ^ "\002"
let plain = String.map (function '\001' | '\002' -> '\000' | c -> c)
let plain s = String.concat "" (String.split_on_char '\000' (plain s))

type piece = Words of string | Mathematics of string
let pieces s =
  String.split_on_char '\001' s
  |> List.mapi (fun i part -> if i = 0 then [ Words part ] else match String.index_opt part '\002' with
      | Some k -> [ Mathematics (String.sub part 0 k); Words (String.sub part (k + 1) (String.length part - k - 1)) ]
      | None -> [ Words part ])
  |> List.concat |> List.filter (( <> ) (Words ""))

(* {1 Reading} *)

type token = Num of int | Id of string | Sym of string | End

let tokens text =
  let n = String.length text in
  let sub i j = String.sub text i (j - i) in
  let rec upto f i = if i < n && f text.[i] then upto f (succ i) else i in
  let rec go i acc =
    if i >= n then List.rev (End :: acc)
    else
      let two = if succ i < n then sub i (i + 2) else "" in
      match text.[i] with
      | ' ' | '\t' -> go (succ i) acc
      | c when is_digit c ->
          let j = upto is_digit i in
          if j < n && text.[j] = '.' then refuse "%s: write a fraction, as 3/2. A decimal point is not read" (sub i (upto (fun c -> is_digit c || c = '.') i));
          (match int_of_string_opt (sub i j) with
           | Some v when v <= Q.most -> go j (Num v :: acc)
           | _ -> refuse "%s is too large a number" (sub i j))
      | c when is_letter c ->
          let j = upto (fun c -> is_letter c || is_digit c || c = '_' || c = '\'') i in
          go j (Id (sub i j) :: acc)
      | _ when List.mem two [ "<="; ">="; "!=" ] -> go (i + 2) (Sym two :: acc)
      | ('+' | '-' | '*' | '/' | '^' | '(' | ')' | '=' | '<' | '>') as c -> go (succ i) (Sym (String.make 1 c) :: acc)
      | '|' -> refuse "|...|: sizes without sign are not read yet. Split into the case above 0 and the case below"
      | c -> refuse "%c is not read here" c in
  go 0 []

let show_token = function Num n -> string_of_int n | Id s | Sym s -> s | End -> "the end"

(* Reads with the names that are declared. [`Statement] or [`Value]. *)
let parse names text =
  let rest = ref (tokens text) in
  let peek () = List.hd !rest and next () = rest := List.tl !rest in
  let expect s = if peek () = Sym s then next () else refuse "%s: %s is wanted before %s" text s (show_token (peek ())) in
  let starts_factor () = match peek () with Num _ | Id ("and" | "or") -> false | Id _ | Sym "(" -> true | _ -> false in
  let rec sum () =
    let first = if peek () = Sym "-" then (next (); minus (product ())) else product () in
    let rec more acc = match peek () with
      | Sym "+" -> next (); no_sign (); more O.(acc + product ())
      | Sym "-" -> next (); no_sign (); more O.(acc - product ())
      | _ -> acc in
    more first
  and minus = function Apply ("real", [ Whole n ]) -> real (-n) | e -> neg e
  and no_sign () = match peek () with
    | Sym (("-" | "+") as s) -> refuse "%s: put brackets round what has its own sign, as in 1 - (-a), not %s after a sign" text s
    | _ -> ()
  and product () =
    let rec more acc =
      if peek () = Sym "*" then (next (); no_sign (); more O.(acc * pow ()))
      else if starts_factor () then more O.(acc * pow ())
      else acc in
    let top = more (pow ()) in
    if peek () <> Sym "/" then (match peek () with Num _ -> refuse "%s: a number stands right after another part. Write * between them" text | _ -> top)
    else begin
      next (); no_sign ();
      let below = pow () in
      if peek () = Sym "/" then refuse "%s: a/b/c has two readings. Write (a/b)/c or a/(b/c)" text;
      if peek () = Sym "*" || starts_factor () then
        refuse "%s: what follows the / may be under it or beside it. Write (%s/%s) times the rest, or put all that is under it in brackets"
          text (show top) (show below);
      O.(top / below)
    end
  and pow () =
    let base = atom () in
    if peek () <> Sym "^" then base
    else begin
      next ();
      let up = match peek () with
        | Num n -> next (); n
        | _ -> refuse "%s: a power is a whole number for now, as in x^2. For x^(-1) write 1/x, and for x^(1/2) write sqrt(x)" text in
      if peek () = Sym "^" then refuse "%s: a^b^c has two readings. Write (a^b)^c or a^(b^c)" text;
      power base up
    end
  and atom () = match peek () with
    | Num n -> next (); real n
    | Id "sqrt" ->
        next ();
        if peek () <> Sym "(" then refuse "%s: write sqrt with brackets, as in sqrt(x + 1)" text;
        next (); let e = sum () in expect ")"; sqrt e
    | Id ("and" | "or" | "not" | "none" as w) -> refuse "%s: a value is wanted where %s stands" text w
    | Id n ->
        if not (List.mem_assoc n names) then begin
          let letters = List.init (String.length n) (fun i -> String.make 1 n.[i]) in
          if String.length n > 1 && List.for_all (fun l -> List.mem_assoc l names) letters then
            refuse "%s is not declared. For a product, write %s" n (String.concat " " letters)
          else refuse "%s is not declared%s" n (match names with [] -> "" | l -> ". What is: " ^ String.concat ", " (List.map fst l))
        end;
        next (); Name n
    | Sym "(" -> next (); let e = sum () in expect ")"; e
    | t -> refuse "%s: a value is wanted before %s" text (show_token t) in
  let comparison () =
    let a = sum () in
    let build op a b = match op with
      | "=" -> equal a b | "!=" -> not_ (equal a b) | "<" -> less a b | "<=" -> at_most a b
      | ">" -> less b a | _ -> at_most b a in
    let ops = [ "="; "!="; "<"; "<="; ">"; ">=" ] in
    match peek () with
    | Sym op when List.mem op ops ->
        next (); let b = sum () in
        (match peek () with
         | Sym op' when List.mem op' ops ->
             let up = [ "<"; "<=" ] and down = [ ">"; ">=" ] in
             if not ((List.mem op up && List.mem op' up) || (List.mem op down && List.mem op' down)) then
               refuse "%s: write the two comparisons apart, with `and` between" text;
             next (); let c = sum () in
             both (build op a b) (build op' b c)
         | _ -> build op a b)
    | t -> refuse "%s: a comparison is wanted, as in x = 2, before %s" text (show_token t) in
  let rec statement () =
    let first = one () in
    let rec more op acc = match peek () with
      | Id (("and" | "or") as o) ->
          if op <> "" && op <> o then refuse "%s: `and` and `or` stand side by side. Put brackets round one of them" text;
          next (); let b = one () in more o (Apply (o, [ acc; b ]))
      | _ -> acc in
    more "" first
  and one () =
    if peek () = Id "not" then (next (); expect "("; let s = statement () in expect ")"; not_ s)
    else
      let back = !rest in
      try comparison ()
      with Refused _ as why when peek () <> End && List.hd back = Sym "(" ->
        rest := back; next ();
        (match statement () with
         | s when peek () = Sym ")" -> next (); s
         | _ -> raise why
         | exception Refused _ -> raise why) in
  let finish e = if peek () <> End then refuse "%s: %s is not wanted here" text (show_token (peek ())) else e in
  (fun () -> finish (statement ())), (fun () -> finish (sum ()))

let statement names text = let s = fst (parse names text) () in ignore (type_of names s); s
let value names text = let e = snd (parse names text) () in ignore (type_of names e); e
