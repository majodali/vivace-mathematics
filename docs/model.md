# The core model

> Draft of 2026-12-30. Proposed, and not ruled except where an M number is given.
> §11 lists the questions put to the maintainer.

The model is the meaning of a problem (M5). Text, LaTeX, typeset notation and
pictures are views of it. The types below are OCaml, and compile.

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

- **Types are few and simple, so that checking them always ends.** "Positive",
  "less than 6" and "not 0" are statements about a value, not types. The tool can
  always say whether a text is well typed. It cannot always say whether a value is
  above 0 (Q1).
- **An integer is not a real.** `real(2)` turns one into the other. The reader puts
  it in, since only one reading is possible, and the written view leaves it out.
- **A point has no coordinates.** So nothing said of points can depend on the axes,
  and "choose axes so that ..." is always allowed as a step.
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

The same statement, as the core holds it and in two views:

```
equal                                     a x^2 + 2x + 1 = 0        (text)
  add                      : Real
    add                    : Real         a x^{2} + 2x + 1 = 0      (LaTeX)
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

Dividing by 0, or the square root of a number below 0, has no value. The rule
proposed (Q2):

1. Each operation says what it needs. From that the tool works out what every
   expression **owes**: `sqrt(1 - a)/a` owes `1 - a >= 0` and `a != 0`.
2. What is owed must follow from what is known at that place: the givens, the case,
   the condition of a binder, and what stands before it in an `and`.
3. In the condition of a `find`, what is owed is added to the condition, and the tool
   says so. `sqrt(x + 6) = x` gains `x + 6 >= 0`.
4. Elsewhere, anything owed and not shown is reported.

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

type question =
  | Find of { unknowns : (string * ty) list; where : statement; wanted : wanted }
  | Decide of statement

and wanted = Every | The | One     (* The also claims there is exactly one *)

type solution = (string * expr) list

type answer =
  | Solutions of (statement * solution list) list   (* case by case *)
  | Yes
  | No of solution option          (* with a case that breaks it, if it has one *)
  | Not_known of string list       (* what would settle it *)

type problem = { title : string; given : given list; question : question }
```

- **Two questions are enough.** "Where is V(x) largest" is: find every x for which no
  other y has a larger V(y). "Work out E" is: find the value equal to E. "Prove" is
  `decide`, expecting yes.
- **An answer must be worked out,** not only true. "The integral of x - x^2 from 0 to
  1" equals the area asked for and answers nothing. Proposed: an answer uses only
  what is given, numbers, and the arithmetic of the problem's vocabulary, with no
  sum, integral or "the x where" (Q4).
- **The givens must be possible.** If nothing can meet them, every claim follows. The
  tool looks for one instance and reports when it has none.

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

## 7. How far a claim is proved

There are four levels, and three words for what a claim is about (M3; the names are
Q3).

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
| Geometry | distance, midpoint, right angle |
| Lists | length, one item. A walk in a graph is two lists |

A result proved in one problem can later be cited by another. That is how harder
problems are to build on simpler ones (U8).

## 9. Views

**The type of a thing decides how it is shown.** One problem may need several views,
as Open box does, so this is a little finer than one view for each type of problem
(M6, Q6).

| Thing | Default view |
|---|---|
| Any expression, problem, working or answer | Typeset notation |
| Function from real to real | Curve in the plane |
| Set of pairs of reals | Region in the plane |
| Function from pairs of reals to real | Surface in space |
| Set of triples of reals | Solid in space |
| Points, and what is said of them | Figure |
| Named sets of one type | Region diagram |
| Things joined in pairs | Graph diagram |
| A sum of whole numbers | Cells, where the author says how they lie |

- A picture proves nothing. It is drawn from the model.
- A picture says what it leaves out: the range shown, and gaps. A curve is broken
  where the function is not defined.
- What moves is a given or an unknown, kept within its conditions. Views that share it
  move together.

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

What is declared settles much of what looks ambiguous. LaTeX says how a formula looks
and not what it means, so it can be read only beside declared names, by these same
rules, and refused where two readings remain.

## 11. Questions for the maintainer

**Q1. How much do types say?** *Recommended:* what is above. Types are simple and
ranges are statements. The other way puts "positive" or "not 0" into the type. It
catches more as type errors, but then checking a type can need a proof, and may not
end.

**Q2. What does an undefined expression mean?** *Recommended:* the rule of §4. Others:
give `1/0` a value by convention, as some proof assistants do, which is simple and
surprises readers; or let a statement be neither true nor false, which spreads into
every rule of logic.

**Q3. Are the names right?** *Recommended:* proved, attested, tested, proposed; and
right, complete, covering. "Attested" is the least familiar. "Vouched for" and
"solver-checked" were considered. The second is easily taken to mean that it was
checked.

**Q4. When is an answer worked out?** *Recommended:* the rule in §5, which a problem
may loosen or tighten. "Factor this" and "simplify this" ask about the form of an
expression and not its value. The core cannot ask that yet, and no example needs it.

**Q5. What should the trial test?** The written form is now one view of several (M5), so
testing a notation would test the wrong thing. *Recommended:* test the model. Does
having to state cases, how each step relates to the last, and what is owed catch
mistakes?

**Q6. Is the view chosen by the type of the thing shown?** *Recommended:* yes, as in §9.

## 12. Consequences to know about

- **Set theory is typed.** A set has members of one type, so `A in A` cannot be said.
  That suits sets as most of mathematics uses them. Set theory as a foundation, where
  everything is a set, would come later as a structure with its own axioms.
- **This goes beyond vivace-logic.** Its logic is first-order, over whole numbers.
  Calculus needs functions and sets as values. Its ideas are taken over: verdicts,
  derivations, a separate checker, strategy apart. Its code cannot carry this as it
  stands.
- **There will be claims nobody can settle.** Whether two real expressions are equal is
  undecidable in general. The tool says "not known", and what it tried.

## 13. Tried so far

The statements at the heart of all nine examples were written in the types of §2 and
§3, in a throwaway program of about 220 lines that checks types and lists what is
owed. All could be stated. It also refused, as it should, a real set equal to an
integer, the coordinate of a point, and a set in itself. The types for answers,
working and claims have only been compiled.
