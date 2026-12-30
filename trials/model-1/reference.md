# The plain form of the core model

Everything is in brackets, with the operation first: `(add x (real 1))` is x + 1. A
semicolon starts a comment. A file holds one or more problems.

```
(problem "Two numbers"
  (given
    (let-be s Real)
    (suppose (equal s (real 10))))
  (find (every (x Real) (y Real))
    (and (equal (add x y) s) (equal (subtract x y) (real 4))))
  (answer
    (solution (is x (real 7)) (is y (real 3))))
  (working
    (start (and (equal (add x y) s) (equal (subtract x y) (real 4))))
    (same (and (equal (multiply (real 2) x) (real 14)) (equal (subtract x y) (real 4)))
      (by "add the two equations"))
    (same (and (equal x (real 7)) (equal y (real 3)))
      (by "divide by 2, then take y from it")))
  (claims
    (claim right proved "put in: 7 + 3 is 10, and 7 - 3 is 4")
    (claim complete proved "every step of the working is `same`")))
```

## Types

`Truth`, `Integer`, `Real`, `Point`, `(Tuple T T ...)`, `(Set T)`, `(List T)`,
`(Function T T)`, and a name the problem declares with `(declare-type NAME)`.

Every expression has one type, and nothing is converted for you. A whole number written `2`
is an Integer. The real number is `(real 2)`, and `(real n)` for an Integer n. A point has no
coordinates. A range is a condition, not a type.

## Parts of a problem

| Part | Holds |
|---|---|
| `given` | `(let-be NAME TYPE)`, `(let NAME VALUE)`, `(suppose STATEMENT)`, `(declare-type NAME)`, `(take EXPRESSION VALUE)`, which gives a value to what has none |
| `find` | `(find (every (x Real) ...) STATEMENT)`. `the` in place of `every` when there should be exactly one, `one` when any will do |
| `decide` | `(decide STATEMENT)`, in place of `find` |
| `answer` | To `find`: solutions, or cases of solutions. To `decide`: `(answer yes)`, `(answer no)`, or `(answer no (for-instance (is NAME VALUE) ...))`. To either: `(answer (not-known "why"))` |
| `working` | Lines, below |
| `claims` | How far each part is proved, below |

A **solution** is `(is x VALUE)`, or `(solution PART PART ...)` when there is more than one
part, or `none`. Parts are made in order, and a part may name something on the way that was
not asked for. `(pick P SET)` and `(pick P SET CONDITION)` take any member of a set.

**Cases** are `(when STATEMENT SOLUTION SOLUTION ...)`, one after another.

## Working

| Line | Says |
|---|---|
| `(start E)` | Where the working begins |
| `(same STATEMENT (by "why"))` | This and the line before each follow from the other |
| `(may-add STATEMENT (by "why"))` | This follows from the line before. It may have solutions that one has not |
| `(so STATEMENT (by "why"))` | The same relation, in a proof |
| `(may-lose STATEMENT (by "why"))` | The line before follows from this. Solutions may be lost |
| `(equals E (by "why"))` | The same value as the line before |
| `(try ((is x VALUE)) holds)` or `fails` | A value put in the first line |
| `(cases (when STATEMENT LINE ...) ...)` | Each case by itself |
| `(induction n (first LINE ...) (next LINE ...))` | On an Integer n |
| `(let NAME VALUE)` | A name used in the lines after it |

`(cites "a known result")` may follow `(by ...)`.

## Claims

`(claim WHAT LEVEL "how" (rests-on "a known result"))`. The last part may be left out.

- WHAT is `answer`, for a `decide`; or `right` (what is given is a solution), `complete`
  (there is no other), `covering` (the cases leave nothing out).
- LEVEL is `proved` (every step can be checked), `attested` (a tool says so), `tested` (it held
  wherever it was tried), or `proposed` (someone says so).

## What is owed

Some operations have a value only sometimes. Whoever writes one owes a reason that it has a
value there. Something known from `suppose`, from the case it is in, or from what stands before
it in an `and` or before an `implies` is reason enough.

| Written | Owes |
|---|---|
| `(divide a b)` | b is not 0 |
| `(sqrt a)` | a is at least 0 |
| `(log a)`, `(real-power a b)` | a is more than 0 |
| `(power a n)` | a is not 0, or n is more than 0 |
| `(line P Q)`, `(circle P Q)` | P and Q are different |
| `(angle P Q R)` | P and R are different from Q |
| `(item l k)` | k is from 1 to the length of l |
| `(size S)` | S is finite |
| `(integral a b f)`, `(area S)` | It has one |
| `(call f x)` | f is defined at x |
| `(pick P S)` | S has a member |
| `by-case`, and cases in an answer | They leave nothing out. In `by-case`, no two overlap |

In a condition to `find`, what is owed is added to the condition: x = 0 is no solution of an
equation that divides by x.

## Operations

| | |
|---|---|
| Numbers | `add` `multiply` (two or more) `subtract` `negate` `abs` `divide` `power` (to an Integer) `real-power` `sqrt` `sin` `cos` `exp` `log` `pi` `real` |
| Comparing | `equal` `less` `at-most`. For x > 0 write `(less (real 0) x)` |
| Statements | `true` `not` `and` `or` `implies` `iff` |
| Names that range | `(for-every MAP)` `(there-is MAP)` `(set-of MAP)` `(sum FROM TO MAP)` |
| Maps | `(map (x TYPE) BODY)`, `(map (x TYPE CONDITION) BODY)`, `(call f x)` |
| Other values | `(tuple a b)` `(part 1 t)` `(by-case (when STATEMENT VALUE) ...)` |
| Sets and lists | `in` `union` `intersect` `minus` `product` `size` `(empty TYPE)` `(item l k)` `length` |
| Whole numbers | `prime` `even` `(divides a b)` |
| Calculus | `(derivative f)` `(integral a b f)` `(area S)` `(touches f g x)` |
| Geometry | `(distance P Q)` `(angle P Q R)` in radians, the corner second; `(midpoint P Q)` `(line P Q)`, and `(circle P Q)` with centre P through Q. Lines and circles are Sets of Points |
