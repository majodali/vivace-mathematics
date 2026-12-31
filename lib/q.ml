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

(* Whole numbers are held as floats below 2^53, which hold every one of them exactly.
   It is the same in a browser, where a whole number of OCaml has only 32 bits. Where
   the true sum or product is 2^53 or more, so is the rounded one, and it is refused.
   Below that nothing is rounded. *)
type t = { n : float; d : float }             (* d > 0, in lowest terms *)

let limit = 9007199254740992.
let safe c = if Float.abs c < limit then c else raise Too_large
let add_whole a b = safe (a +. b)
let mul_whole a b = safe (a *. b)
let rec gcd a b = if b = 0. then Float.abs a else gcd b (Float.rem a b)

let over n d =
  if d = 0. then invalid_arg "Q.over";
  let g = gcd n d in
  let g = if d < 0. then -.g else g in
  { n = n /. g +. 0.; d = d /. g }            (* + 0 so that there is no -0 *)
let int n = { n = safe (float_of_int n); d = 1. }
let make n d = over (int n).n (int d).n
let zero = int 0
let one = int 1
let add a b =
  if a.d = 1. && b.d = 1. then { n = add_whole a.n b.n; d = 1. }
  else over (add_whole (mul_whole a.n b.d) (mul_whole b.n a.d)) (mul_whole a.d b.d)
let neg a = { a with n = 0. -. a.n }
let sub a b = add a (neg b)
let mul a b =
  if a.d = 1. && b.d = 1. then { n = mul_whole a.n b.n +. 0.; d = 1. } else
  let g = gcd a.n b.d and h = gcd b.n a.d in
  over (mul_whole (a.n /. g) (b.n /. h)) (mul_whole (a.d /. h) (b.d /. g))
let inv a = over a.d a.n
let div a b = mul a (inv b)
let sign a = Float.compare a.n 0.
let abs a = { a with n = Float.abs a.n }
let is_zero a = a.n = 0.
let is_whole a = a.d = 1.
let compare a b = sign (sub a b)
let to_float a = a.n /. a.d

(* The numbers written in a statement are below 2^31. *)
let most = 2147483647
let to_int n = if Float.abs n <= float_of_int most then int_of_float n else raise Too_large
let top a = to_int a.n
let bottom a = to_int a.d

(* The largest fraction that goes a whole number of times into both. *)
let common a b = over (gcd a.n b.n) (mul_whole a.d b.d /. gcd a.d b.d)
(* The smallest whole number that clears the fractions of all. *)
let clears l = { n = List.fold_left (fun m q -> mul_whole m q.d /. gcd m q.d) 1. l; d = 1. }

(* sqrt a = r sqrt m, with m whole and holding no square. Only for a >= 0. *)
let square_part a =
  let rec go r m p =
    if p > 100_000. then raise Too_large
    else if p *. p > m then (r, m)
    else if Float.rem m (p *. p) = 0. then go (r *. p) (m /. (p *. p)) p
    else go r m (p +. 1.) in
  if a.n = 0. then (zero, one)
  else let r, m = go 1. (mul_whole a.n a.d) 2. in (over r a.d, { n = m; d = 1. })
let primes a =
  let rec go n p =
    if n = 1. then [] else if p > 1_000_000. then raise Too_large
    else if p *. p > n then [ to_int n ] else if Float.rem n p = 0. then to_int p :: go (n /. p) p else go n (p +. 1.) in
  go a.n 2.
