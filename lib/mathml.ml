(* Mathematics set for a browser, as MathML. With [at], every part carries its place
   in the statement, so that a page can tell which part was pointed at. *)

open Expr

let tag ?(attrs = "") name inside = Printf.sprintf "<%s%s>%s</%s>" name attrs inside name
let escape s =
  String.concat "" (List.map (function
    | '<' -> "&lt;" | '>' -> "&gt;" | '&' -> "&amp;" | '"' -> "&quot;" | c -> String.make 1 c) (List.of_seq (String.to_seq s)))

let mo ?(attrs = "") s = tag ~attrs "mo" s
let minus = mo "\u{2212}"
let sign = mo ~attrs:" form=\"prefix\"" "\u{2212}"
let bracket s = mo "(" ^ s ^ mo ")"

(* x1 and x_1 are set with the number below. *)
let name attrs n =
  let k = String.length n in
  let rec from i = if i > 1 && Text.is_digit n.[i - 1] then from (i - 1) else i in
  let i = from k in
  if i = k then tag ~attrs "mi" (escape n)
  else
    let first = String.sub n 0 (if n.[i - 1] = '_' && i > 1 then i - 1 else i) in
    tag ~attrs "msub" (tag "mi" (escape first) ^ tag "mn" (String.sub n i (k - i)))

(* A fraction and a root hold together by themselves, but not under a power. *)
let level = function Apply (("divide" | "sqrt"), _) -> 4 | e -> Text.level e
let rec starts_with_digit = function
  | Whole n -> n >= 0
  | Apply ("real", [ e ]) -> starts_with_digit e
  | Apply (("add" | "subtract" | "multiply" | "divide" | "power"), a :: _) -> starts_with_digit a
  | _ -> false
let rec is_number = function
  | Whole _ -> true | Apply ("real", [ e ]) -> is_number e | Apply ("divide", [ a; b ]) -> is_number a && is_number b | _ -> false

let rec show ?at e =
  let attrs = match at with None -> "" | Some p -> Printf.sprintf " data-at=\"%s\"" p in
  let part i a = show ?at:(Option.map (fun p -> Printf.sprintf "%s.%d" p i) at) a in
  let row l = tag ~attrs "mrow" (String.concat "" l) in
  let held n i a = if level a < n then tag ~attrs:(match at with None -> "" | Some p -> Printf.sprintf " data-at=\"%s.%d\"" p i) "mrow" (bracket (part i a)) else part i a in
  match e with
  | Name n -> name attrs n
  | Whole n when n < 0 -> tag ~attrs "mrow" (sign ^ tag "mn" (string_of_int (-n)))
  | Whole n -> tag ~attrs "mn" (string_of_int n)
  | Apply ("real", [ e ]) -> show ?at e
  | Apply ("add", [ a; b ]) -> row [ part 0 a; mo "+"; held 2 1 b ]
  | Apply ("subtract", [ a; b ]) -> row [ part 0 a; minus; held 2 1 b ]
  | Apply ("negate", [ a ]) -> row [ sign; held 2 0 a ]
  | Apply ("multiply", [ a; b ]) ->
      let dot = starts_with_digit b || (is_number a && match b with Apply ("divide", _) -> true | _ -> false) in
      row [ held 2 0 a; (if dot then mo "\u{22C5}" else mo "&#x2062;"); held 3 1 b ]
  | Apply ("divide", [ a; b ]) -> tag ~attrs "mfrac" (part 0 a ^ part 1 b)
  | Apply ("power", [ a; b ]) ->
      let base = match a with Apply (("divide" | "sqrt"), _) -> tag "mrow" (bracket (part 0 a)) | _ -> held 4 0 a in
      tag ~attrs "msup" (base ^ part 1 b)
  | Apply ("sqrt", [ a ]) -> tag ~attrs "msqrt" (part 0 a)
  | Apply ("equal", [ a; b ]) -> row [ part 0 a; mo "="; part 1 b ]
  | Apply ("not", [ Apply ("equal", [ a; b ]) ]) -> row [ show a; mo "\u{2260}"; show b ]
  | Apply ("less", [ a; b ]) -> compare_ a "&lt;" "&gt;" b
  | Apply ("at-most", [ a; b ]) -> compare_ a "\u{2264}" "\u{2265}" b
  | Apply ("not", [ a ]) -> row [ word "not"; bracket (show a) ]
  | Apply (("and" | "or") as o, [ a; b ]) -> row [ join o a; word o; join o b ]
  | Apply ("true", []) -> tag "mtext" "always"
  | Apply ("false", []) -> tag "mtext" "none"
  | e -> tag "mtext" (escape (Text.show e))
and compare_ a op back b =
  tag "mrow" (if names a = [] && names b <> [] then show b ^ mo back ^ show a else show a ^ mo op ^ show b)
and join o e = match e with Apply (("and" | "or") as p, _) when p <> o -> tag "mrow" (bracket (show e)) | _ -> show e
and word w = "<mspace width=\"0.5em\"/>" ^ tag "mtext" w ^ "<mspace width=\"0.5em\"/>"

let math ?at e = tag "math" (show ?at e)

(* {1 Messages} *)

(* The mathematics in a message is what [Text.show] wrote, so it is read back and set.
   What cannot be read back is left as it is. *)
let message names s =
  String.concat "" (List.map (function
    | Text.Words w -> escape w
    | Text.Mathematics m -> (
        match (try Text.statement names m with _ -> Text.value names m) with
        | e -> math e
        | exception _ -> tag "span" (escape m))) (Text.pieces s))
