(* Exact fractions. A number too large to hold is reported, never rounded. *)

exception Too_large

(* How much work may still be done. It is counted and not timed, so that the same
   question gets the same answer on every machine. *)
let left = ref max_int
let spend n = left := !left - n; if !left < 0 then raise Too_large
let within budget f =
  let before = !left in
  let given = min budget before in
  left := given;
  Fun.protect ~finally:(fun () -> left := before - (given - !left)) f

type t = { n : int; d : int }                 (* d > 0, in lowest terms *)

let safe c = if c = min_int then raise Too_large else c
let add_int a b =
  let c = a + b in
  if a >= 0 = (b >= 0) && c >= 0 <> (a >= 0) then raise Too_large else safe c
let mul_int a b =
  if a = 0 || b = 0 then 0
  else if abs a > max_int / abs b then raise Too_large
  else safe (a * b)
let rec gcd a b = if b = 0 then abs a else gcd b (a mod b)

let make n d =
  if d = 0 then invalid_arg "Q.make";
  let g = gcd n d in
  let g = if d < 0 then -g else g in
  { n = n / g; d = d / g }
let int n = { n; d = 1 }
let zero = int 0
let one = int 1
let add a b =
  if a.d = 1 && b.d = 1 then int (add_int a.n b.n)
  else make (add_int (mul_int a.n b.d) (mul_int b.n a.d)) (mul_int a.d b.d)
let neg a = { a with n = -a.n }
let sub a b = add a (neg b)
let mul a b =
  if a.d = 1 && b.d = 1 then int (mul_int a.n b.n) else
  let g = gcd a.n b.d and h = gcd b.n a.d in
  let g = max g 1 and h = max h 1 in
  make (mul_int (a.n / g) (b.n / h)) (mul_int (a.d / h) (b.d / g))
let inv a = make a.d a.n
let div a b = mul a (inv b)
let sign a = compare a.n 0
let is_zero a = a.n = 0
let compare a b = sign (sub a b)
let to_float a = float_of_int a.n /. float_of_int a.d

(* n = r^2 m, with m holding no square. Only for n >= 0. *)
let square_part n =
  let rec go r m p =
    if p > 100_000 then raise Too_large
    else if p * p > m then (r, m)
    else if m mod (p * p) = 0 then go (r * p) (m / (p * p)) p
    else go r m (p + 1) in
  if n = 0 then (0, 1) else go 1 n 2
let primes n =
  let rec go n p =
    if n = 1 then [] else if p > 1_000_000 then raise Too_large
    else if p * p > n then [ n ] else if n mod p = 0 then p :: go (n / p) p else go n (p + 1) in
  go n 2
