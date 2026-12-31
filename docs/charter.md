# Charter

> Draft of 2026-12-30. Goals, scope and the order of work follow the maintainer's rulings
> ([decisions.md](decisions.md)). The wording of the use cases in §3 is proposed.

## 1. Purpose

A formal, fully typed model of mathematics problems, with tools to state them,
check them, solve them and show them. People and agents use it to agree on what a
problem says, to find an answer, and to know how far the answer can be trusted.

Good tools already exist for the parts. Computer algebra finds answers and seldom
says what it assumed. Proof assistants settle claims, in a form few people read.
Graphing tools show objects and not the problem they come from. What this project
adds is one model that holds the problem, the cases, the working, the standing of
each claim, and the pictures.

**Problems come first (M1).** Physics, 3D models and the other Vivace projects use
their own simpler mathematics, and adopt this only when it is ready and clearly
better.

## 2. Scope

**In:** algebra, calculus, geometry, set theory, and other branches as cases call
for them; geometry both ways, as problems to solve and as constructions to build and
see (M14); exact and approximate answers; working that is checked step by step; two-
and three-dimensional pictures, diagrams, and pictures whose parts move.

**Out, for now:** a full proof assistant; reading LaTeX (M16); mathematics with no
problem behind it; teaching plans and marking; performance; custom presentation, which
belongs to
[vivace-visualization](https://github.com/majodali/vivace-visualization).

## 3. Use cases

| # | Someone wants to | Examples |
|---|---|---|
| U1 | State a problem so that it has one meaning, and be told what is missing | All |
| U2 | Find every solution, with the cases it depends on | Quadratic; Two equations; Two triangles |
| U3 | Work out an exact value, or the best one | Open box; Area; Two triangles; Saddle |
| U4 | Decide whether a claim is true, with a case that breaks it if not | Sets; Odd numbers; Bridges |
| U5 | Check working by a person, an agent or a tool, and be told the first step that is wrong | Quadratic; Two equations; Open box |
| U6 | Know how far each part of an answer is proved, and what it rests on | All |
| U7 | See a problem, and move its parts | Open box; Semicircle; Saddle |
| U8 | Use a result or a construction that was proved before | Constructions; then from increment 4 |
| U9 | Construct a figure with given tools, see it built step by step, and know that it always works | Constructions |
| U10 | Say what a problem takes `1/0` or `0^0` to be, where that matters | Defined here |
| U11 | Find a solution step by step, in typeset notation, by choosing operations that the tool carries out (M19) | Quadratic; Two equations |
| U12 | Apply a theorem, or a conjecture, as an operation, and see what the result then rests on (M20) | Later: Semicircle; Two triangles |
| U13 | Propose a step, and have the tool prove it, break it, or say that it could not settle it within a set budget (M20) | Later |

## 4. Principles

1. **The model is the meaning.** Written text, typeset notation and pictures are views
   of it. Text with two readings is refused, never guessed at.
2. **Fully typed.** Every expression has one type, and the tool can always work it
   out. Types start simple (M9).
3. **No solver is trusted.** Whatever a solver, a person or an agent proposes is
   checked, and the report says how.
4. **Every answer says what it rests on.** Nothing the tool added or assumed is
   left unsaid.
5. **One core.** A branch of mathematics adds words, not machinery. A concept enters
   the core when an example needs it, and stays when a second one does.
6. **A picture proves nothing.** It is drawn from the model and shows no more than
   the model says.
7. **A failure is written for the person who wrote the problem,** in its own terms.
8. **Types give defaults, and a problem may override them (M13):** what a worked-out
   answer may use, and how things are shown.

## 5. Tools

OCaml, as in the other Vivace projects. Operations carry out most steps, and our own checker confirms
them with no solver at all. Beyond that, SymPy proposes answers and steps. Z3 looks
for a case that breaks a claim. Neither is believed on its word: our own checker
confirms what it can, and the rest is reported as resting on the tool that said it
(M4).

Known limits. Whether two real expressions are equal cannot always be decided, so
"not known" will remain a possible answer. Z3 is strong where only adding,
multiplying and comparing are involved, and weak on sines, exponentials and
induction.

## 6. Order of work

Each increment gives something that works from text to checked answer to picture,
and builds on the ones before. It ends with its examples passing, broken variants
included, and a short review. Only the next one is planned in detail.

| # | Increment | Builds on | Shown by |
|---|---|---|---|
| 0 | Charter, core model, examples | | The maintainer's review |
| 1 | A trial with agents, before the prototype | 0 | §7 |
| 2a | **Algebra by operations, as text.** Typed expressions, read and printed; where each is defined; cases; steps that are checked. Built (M20) | 1 | Quadratic; Two equations |
| 2b | **A small trial** of operations with agents ([operations.md](operations.md#order)) | 2a | Three limits (M21). Run: two hold and one does not ([result](../trials/operations-1/README.md#result)) |
| 2c | **The first page,** with typeset notation, operations to pick, and curves. Built (M22) | 2a | The same, and seven more ([equations.math](../examples/equations.math)). The first of Defined here is left for later |
| 3 | **Finite things.** Sets and graphs, settled by going through every case; region and graph diagrams | 2c | Sets; Bridges |
| 4 | **Calculus of one variable.** Slopes, areas, largest and smallest; results that are cited, then reused | 2c | Open box; Area |
| 5a | **Geometry: figures and measures.** Points, lines, circles, distances, angles; figures whose parts move | 2c | Semicircle; Two triangles |
| 5b | **Geometry: constructions.** Built step by step; a picked point must exist; one construction used in another | 5a | Constructions |
| 6 | **Space.** Surfaces and solids | 4 | Saddle; the solid view of Open box |
| 7 | **Every whole number.** Induction | 2a | Odd numbers; the second of Defined here |

Geometry needs only algebra, so 5a and 5b can come before 3 or 4 if wanted.

Theorems as operations (U12) are needed first by geometry. Proposed steps (U13) can come any time after 2a.

Later, in no order: approximate answers with guaranteed bounds, complex numbers,
vectors and matrices, structures such as groups, limits and series, differential
equations, probability, units, solid geometry, export to a proof assistant, and use by
another Vivace project.

## 7. The trial

It asks whether the model earns its place before anything is built on it. Agents work
in the core model directly, with no written view between. Views are tried only if they
struggle with it (M12). The design is proposed in
[trials/model-1/plan.md](../trials/model-1/plan.md).
