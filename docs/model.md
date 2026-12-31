# The core model

> Draft of 2026-12-30. An M number marks what the maintainer has ruled
> ([decisions.md](decisions.md)). §11 lists what was chosen since and is open to
> correction.

The model is the meaning of a problem (M5). Written text, typeset notation and pictures
are views of it. The types below are OCaml, and compile.

## 1. The parts

| Part | Holds | Knows nothing of |
|---|---|---|
| **Expressions** | Types, values, statements | What is asked |
| **Vocabularies** | The operations of algebra, calculus, geometry, sets and so on | Each other, but for those they build on |
| **Problem** | What is given, and the question | How it is solved |
| **Answer and working** | Solutions by case, or yes or no; steps | Which tool found them |
| **Claims** | What is said to be so, and how far it is proved | |
| **Views** | What to show, and what moves | How it is drawn |
| **Strategy** | Which tools to ask, in what order, for how long | What the symbols mean |

As in [vivace-logic](https://github.com/majodali/vivace-logic), strategy stays apart:
it may change which answers are found, and never whether one is right.

## 2. Types

```ocaml
type ty =
  | Truth                          (* true or false *)
  | Integer
  | Real
  | Point                          (* of a plane; it has no coordinates of its own *)
  | Declared of string             (* a type a problem declares: land, bridge *)
  | Tuple of ty list
  | Set of ty
  | List of ty
  | Function of ty * ty
```

- **Types are few and simple, so that checking them always ends (M9).** "Positive",
  "less than 6" and "not 0" are statements about a value, not types. The tool can
  always say whether a problem is well typed. It cannot always say whether a value is
  above 0. Richer types come when a use case requires them.
- **An integer is not a real.** `real(2)` turns one into the other. The reader puts
  it in, since only one reading is possible, and the written view leaves it out.
- **A point has no coordinates.** So nothing said of points can depend on the axes,
  and "choose axes so that ..." is always allowed as a step.
- **A line or a circle is a set of points.** So "C is on the circle" is membership, and
  where two of them meet is an intersection.
- Complex numbers, vectors, matrices and structures such as groups come when an
  example needs them.

## 3. Expressions

```ocaml
type expr =
  | Name of string                 (* given, defined or unknown *)
  | Bound of int                   (* a bound variable, counted out to its binder *)
  | Whole of int
  | Apply of string * expr list    (* an operation of a vocabulary *)
  | Call of expr * expr            (* a function that is itself a value *)
  | Map of binder * expr           (* the only binder: x, where ..., gives ... *)
  | Tuple_of of expr list
  | Part of int * expr             (* one part of a tuple *)
  | By_case of (statement * expr) list   (* cases that do not overlap *)

and binder = { hint : string; over : ty; where : statement }
and statement = expr               (* an expression of type Truth *)

type operation = {
  name : string;
  takes : ty list;
  gives : ty;
  defined : statement;             (* about what it takes; often just true *)
}
```

- **One binder.** `for every`, `there is`, sums, integrals, slopes and sets described
  by a condition are all operations on a function. "The sum of 2k - 1 for k from 1
  to n" is `sum(1, n, k gives 2k - 1)`. Two expressions that differ only in the
  names of bound variables are the same expression.
- **A binder has a condition,** so a function carries what it is defined for.
  `(x^2 - 1)/(x - 1)` for x other than 1, and `x + 1` for every x, are different
  functions.
- **One name, one operation.** A whole-number power, a real power and a root are three
  operations. `(-8)^(1/3)` has several readings, and the core has no such thing.
- Operations such as equality exist for every type, always between two of one type.
- `true` and `false` are statements. A step that shows there is no solution gives `false`,
  written `none`.

The same statement, as the core holds it and in two views:

```
equal                                     a x^2 + 2x + 1 = 0        (text)
  add                      : Real
    add                    : Real         a x² + 2x + 1 = 0         (typeset)
      multiply             : Real
        a                  : Real
        power              : Real
          x                : Real
          2                : Integer
      multiply             : Real
        real(2)            : Real
        x                  : Real
    real(1)                : Real
  real(0)                  : Real
```

## 4. Where an expression is defined

Dividing by 0, or the square root of a number below 0, has no value unless the problem
gives it one (M10).

1. Each operation says what it needs. From that the tool works out what every
   expression **owes**: `sqrt(1 - a)/a` owes `1 - a >= 0` and `a != 0`.
2. What is owed must follow from what is known at that place: the givens, the case,
   the condition of a binder, and what stands before it in an `and`.
3. In the condition of a `find`, what is owed is added to the condition, and the tool
   says so. `sqrt(x + 6) = x` gains `x + 6 >= 0`.
4. Elsewhere, anything owed and not shown is reported.
5. The tool settles what is owed where it can, so that nobody has to write that `a^2 - 1` is not
   0 when `a` is neither 1 nor -1. What it cannot settle, it asks for.

A problem may define what is otherwise undefined, in two ways
([defined-here.math](../examples/defined-here.math)):

- **For one function,** by a case: `g(1) = 2`, where the rest of g divides by x - 1.
- **For an operation,** by `take 0^0 = 1`. It holds in that problem only. It may fill a
  gap and never change a value that exists, so every rule that was right stays right.

So every statement is true or false. "Not known" is said of our knowledge, never of
the statement.

This rule alone finds the fault in the usual quadratic formula given for every `a`:
it owes `a != 0`, and nothing given settles that.

## 5. Problems and answers

```ocaml
type given =
  | Let_be of string * ty          (* let a be a real number *)
  | Let of string * expr           (* let V(x) = ... *)
  | Suppose of statement
  | Take of { operation : string; at : expr list; value : expr }   (* take 0^0 = 1 *)

type question =
  | Find of { unknowns : (string * ty) list; where : statement; wanted : wanted }
  | Decide of statement

and wanted = Every | The | One     (* The also claims there is exactly one *)

type solution = part list

and part =
  | Is of string * expr            (* x = 2; or something made on the way *)
  | Pick of { name : string; from : expr; where : statement }
      (* any one member of a set. It owes that there is one *)
  | Any of { name : string; where : statement }
      (* every one that meets this. In 0 x = 0, every real x *)

type answer =
  | Solutions of (statement * solution list) list   (* case by case *)
  | Yes
  | No of solution option          (* with a case that breaks it, if it has one *)
  | Not_known of string list       (* what would settle it *)
```

- **Two questions are enough.** "Where is V(x) largest" is: find every x for which no
  other y has a larger V(y). "Work out E" is: find the value equal to E. "Prove" is
  `decide`, expecting yes. "Construct" is `find`, with an answer made in steps.
- **What is given is fixed** before what is looked for. An answer may use it, and may differ by
  case from one value of it to another.
- **An answer must be worked out,** not only true. "The integral of x - x^2 from 0 to
  1" equals the area asked for and answers nothing. What a worked-out answer may use
  depends on the type of the problem, below.
- **The givens must be possible.** If nothing can meet them, every claim follows. The
  tool looks for one instance and reports when it has none.

### Types of problem, and their defaults (M13)

A type of problem carries a default for what a worked-out answer may use, and for what
is shown. A problem may override either.

```ocaml
type view = {
  kind : kind_of_view;
  shows : expr list;
  marks : expr list;
  moves : (string * statement) list;   (* what may move, and within what *)
}

and kind_of_view = Notation | Plane | Space | Figure | Regions | Graph | Cells

type problem_type = {
  called : string;
  answer_uses : string list;       (* the operations allowed in an answer *)
  shown_as : kind_of_view list;    (* beside notation, which is always shown *)
}

type problem = {
  title : string;
  of_type : problem_type;
  given : given list;
  question : question;
  answer_uses : string list option;   (* None: as the type of problem says *)
  views : view list option;           (* None: as the types say *)
}
```

| Type of problem | A worked-out answer uses | Shown as |
|---|---|---|
| Equation | Numbers, what is given, arithmetic, square roots | Plane |
| Value | The same, and pi | By the type of what is measured |
| Best value | As for a value | Plane |
| Construction | What is given, lines, circles, and picking where they meet | Figure, built step by step |
| Claim | Yes or no, with a case that breaks it | By the types of the things in it |

### Constructions

A construction is an answer whose parts are made in order, each from what is given and
from earlier parts, by the tools allowed: by default a straightedge (a line through two
points) and compasses (a circle with a centre, through a point).

- **Picking a point owes that there is one.** Two circles may not meet. Euclid's first
  construction leaves this out, and the model asks for it.
- **Any pick must do.** Two circles usually meet twice. The answer is right only if it
  is right for whichever is picked, or if `where` says which.
- A construction proved right can be a tool in the next one, as the bisector is in
  [constructions.math](../examples/constructions.math).

## 6. Working

```ocaml
type relation =
  | Same                           (* each follows from the other *)
  | May_add                        (* the new follows from the old; `so` in a proof *)
  | May_lose                       (* the old follows from the new *)
  | Equals                         (* between values, not statements *)

type reason = { rule : string; cites : string list }

type working = line list

and line =
  | Start of expr
  | Step of { relation : relation; gives : expr; by : reason }
  | Try of { solution : solution; holds : bool }
  | Cases of (statement * working) list
  | Induction of { on : string; first : working; next : working }
```

Most mistakes in algebra are a step taken as `same` that is not. So every step says
which it is. After `may add`, each solution is tried in the first line. After
`may lose`, what was left out is tried by itself.

**The checker works the relation out for itself,** and does not take it from whoever wrote the
step. In algebra it does so by one rule. An equation holds where the difference of its sides is 0,
and several joined by `or` hold where the product of their differences is 0. Where one of
these is the other times something that is never 0 there, the two statements say the same. Where that
something may be 0, only one of them follows from the other.

## 7. How far a claim is proved

There are four levels, and three words for what a claim is about (M3, M11). **Only a tool gives a
claim a level.** What a person or an agent writes counts as proposed, whatever they call it. In the
trial, agents wrote "proved" 67 times with nothing proved.

```ocaml
type support =
  | Proved of string               (* how *)
  | Attested of string             (* by which tool, and its version *)
  | Tested of string               (* on what *)
  | Proposed of string             (* by whom *)

type finding =
  | Holds of support
  | Fails of support
  | Not_known of string list       (* what would settle it *)

type claim = { says : statement; finding : finding; rests_on : string list }
```

| Level | Means | Does not mean |
|---|---|---|
| **Proved** | Our checker confirmed every step. It says how: by calculation, by the working, by every case, by induction, or by example | That what it cites was proved here |
| **Attested** | A named tool says so, and we could not check its reasoning. Z3 finding no case that breaks a claim is this | That it is doubtful. It rests on the tool |
| **Tested** | It held in every case tried, and the cases are stated | That it holds in the others |
| **Proposed** | Someone or something says so, and nothing has been checked | |

- **Fails** needs one case that breaks the claim. A tool may find it. Once our
  checker has confirmed it by calculation, "it fails" is proved.
- **Resting on.** A claim names every cited result, tool and assumption it uses.
  "Proved, resting on the fundamental theorem of calculus" is not the same as
  "proved".
- **A proof is no stronger than the claims it uses.** One attested step makes the
  whole attested.
- **Rounded arithmetic only tests.** Arithmetic with guaranteed bounds can prove that a
  value lies between two others. "About 0.739" always says how near.

An answer to `find` makes up to three claims, and each has its own level:

| Claim | Says |
|---|---|
| **Right** | Each solution meets the condition |
| **Complete** | There are no others |
| **Covering** | The cases leave nothing out |

Right is usually easy to check, and complete is usually the hard one. Solvers often
give the first and are silent on the second.

## 8. Vocabularies

A vocabulary declares operations, what each needs in order to be defined, and the
rules a step may use.

| Vocabulary | Used in the examples |
|---|---|
| Logic | and, or, not, implies, for every, there is, equal |
| Numbers | add, multiply, divide, whole-number power, square root, compare, prime |
| Sets | member, union, intersect, minus, size, the set of things where |
| Calculus | slope of a function, integral, area of a region, a plane that touches a graph |
| Geometry | distance, angle, midpoint, line, circle |
| Lists | length, one item. A walk in a graph is two lists |

A result proved in one problem can later be cited by another. That is how harder
problems are to build on simpler ones (U8).

## 9. Views

**The type of a thing gives its default view (M13).** A problem that states its own
`views:` gets those in place of the defaults, as many as it needs, and so may one
working. Notation is always shown.

| Thing | Default view |
|---|---|
| Any expression, problem, working or answer | Typeset notation |
| Function from real to real | Curve in the plane |
| Set of pairs of reals | Region in the plane |
| Function from pairs of reals to real | Surface in space |
| Set of triples of reals | Solid in space |
| Points, lines, circles, and what is said of them | Figure |
| Named sets of one type | Region diagram |
| Things joined in pairs | Graph diagram |
| A sum of whole numbers | Cells, where the author says how they lie |

- A picture proves nothing. It is drawn from the model.
- A picture says what it leaves out: the range shown, and gaps. A curve is broken
  where the function is not defined.
- What moves is a given or an unknown, kept within its conditions. Views that share it
  move together.

**Built so far:** curves in the plane, for a problem with one unknown. Of `views:` the tool reads
`plane:` with the curves and the range, `marks: the solutions`, and `moves:`. Any other view is
refused with the reason, and the problem can still be solved. Without `views:` it draws both sides of
the equation from -5 to 5, and every given moves over the same range.

### Figures

- **What is given and what is made look different,** and a construction can be stepped
  through, one part at a time.
- **What moves follows from the model.** A point that is only given moves anywhere. One
  given to be on a line or circle moves along it. Everything made follows. When a pick no
  longer exists, the figure says so.
- **What is known is marked:** equal lengths, right angles, and lengths that are given.
  What only looks so in the drawing is not marked.
- **Every solution is shown,** as both triangles are in
  [two-triangles.math](../examples/two-triangles.math).
- A figure that is described and not constructed, such as "a triangle with area 5", has to
  be found by a solver before it can be drawn. At first it is drawn once and does not
  move.

## 10. Reading text

Proposed, for the plain written view:

| Text | Read as |
|---|---|
| `2x`, `a x^2`, `x (12 - 2x)` | A product, when the name before the bracket is a number |
| `V(x)` | V used on x, when V is a function |
| `-x^2` | The opposite of x^2 |
| `a - b + c` | From the left |
| `1/2x`, `a/b/c`, `2^3^2`, `sin x cos y`, `x^(1/3)` | Refused, with the ways it could be written |
| A name that is not declared | Refused |

What is declared settles much of what looks ambiguous. LaTeX is not read (M16).

### The core, written directly

For use with no written view between, as in the trial (M12), the core has a plain form
with one reading by construction: every operation stands first in its brackets.

```
(problem "A quadratic with a parameter"
  (given (let-be a Real))
  (find (every (x Real))
    (equal (add (add (multiply a (power x 2)) (multiply (real 2) x)) (real 1)) (real 0)))
  (answer
    (when (equal a (real 0))
      (x (divide (real -1) (real 2))))
    (when (and (at-most a (real 1)) (not (equal a (real 0))))
      (x (divide (add (real -1) (sqrt (subtract (real 1) a))) a))
      (x (divide (subtract (real -1) (sqrt (subtract (real 1) a))) a)))
    (when (less (real 1) a) none)))
```

## 11. Chosen since the review, open to correction

1. `take` may fill a gap and never change a value that exists (§4).
2. A line or a circle is a set of points, not a type of its own (§2).
3. A construction is an answer to `find`, not a third kind of question (§5).
4. A pick must do whichever point is picked (§5).
5. The types of problem and their defaults, in the table of §5.
6. A problem's own views replace the defaults and are not added to them (§9).
7. The plain form of the core (§10), for the trial.
8. `true`, `false` and `Any` (§3, §5). An equation can hold for every value, and no answer could
   say so.
9. A written level counts as proposed (§7).

Not in the model: "factor this" and "simplify this" ask about the form of an expression
and not its value. The core cannot ask that yet, and no example needs it.

## 12. Consequences to know about

- **Set theory is typed.** A set has members of one type, so `A in A` cannot be said.
  That suits sets as most of mathematics uses them. Set theory as a foundation, where
  everything is a set, comes later as a structure with its own axioms (M15).
- **This goes beyond vivace-logic.** Its logic is first-order, over whole numbers.
  Calculus needs functions and sets as values. Ideas are borrowed as needed: verdicts,
  derivations, a separate checker, strategy apart. The two have no defined relationship,
  and may be merged later (M15). That would be easier if both kept to the same words for
  the same things.
- **There will be claims nobody can settle.** Whether two real expressions are equal is
  undecidable in general. The tool says "not known", and what it tried.

## 13. Tried so far

In a throwaway program of about 250 lines, which checks types and lists what is owed:

- The statements at the heart of the first nine examples were written in the types of
  §2 and §3. All could be stated. It refused, as it should, a real set equal to an
  integer, the coordinate of a point, and a set in itself.
- Three problems were written whole in the plain form of §10 and read back: the
  quadratic, the bisector and the two triangles.

In the prototype, for algebra in one unknown ([operations.md](operations.md)):

- Expressions, what they owe, `Let_be` and `Suppose`, `Find` of every real, cases, steps, tries, and
  the three claims about an answer.
- The working written by hand in two example files was given to the checker. It confirmed the
  quadratic and the first of Two equations. The second has a `may lose` step, which it does not
  handle yet.

Not tried: `By_case`, `Take`, problem types, views, and claims other than those about an answer.
Their types have only been compiled.
