# Charter

> Draft of 2026-12-30. Goals and scope follow the maintainer's rulings
> ([decisions.md](decisions.md)). The use cases in §3 and the increments in §6 are
> proposed.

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
for them; exact and approximate answers; working that is checked step by step;
two- and three-dimensional pictures, and pictures whose parts move.

**Out, for now:** a full proof assistant; mathematics with no problem behind it;
teaching plans and marking; performance; custom presentation, which belongs to
[vivace-visualization](https://github.com/majodali/vivace-visualization).

## 3. Use cases

| # | Someone wants to | Examples |
|---|---|---|
| U1 | State a problem so that it has one meaning, and be told what is missing | All |
| U2 | Find every solution, with the cases it depends on | Quadratic; Two equations; Saddle |
| U3 | Work out an exact value, or the best one | Open box; Area |
| U4 | Decide whether a claim is true, with a case that breaks it if not | Sets; Odd numbers; Bridges |
| U5 | Check working by a person, an agent or a tool, and be told the first step that is wrong | Quadratic; Two equations; Open box |
| U6 | Know how far each part of an answer is proved, and what it rests on | All |
| U7 | See a problem, and move its parts | Open box; Semicircle; Saddle |
| U8 | Use a result that was proved before | From increment 4 |

## 4. Principles

1. **The model is the meaning.** Written text, LaTeX and typeset notation are views
   of it. Text with two readings is refused, never guessed at.
2. **Fully typed.** Every expression has one type, and the tool can always work it
   out.
3. **No solver is trusted.** Whatever a solver, a person or an agent proposes is
   checked, and the report says how.
4. **Every answer says what it rests on.** Nothing the tool added or assumed is
   left unsaid.
5. **One core.** A branch of mathematics adds words, not machinery. A concept enters
   the core when an example needs it, and stays when a second one does.
6. **A picture proves nothing.** It is drawn from the model and shows no more than
   the model says.
7. **A failure is written for the person who wrote the problem,** in its own terms.

## 5. Tools

OCaml, as in the other Vivace projects. SymPy proposes answers and steps. Z3 looks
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
| 1 | A trial with agents, before any code | 0 | §7 |
| 2 | **Algebra.** Typed expressions, read and printed; where each is defined; cases; steps; the first page with notation and curves | 1 | Quadratic; Two equations |
| 3 | **Finite things.** Sets and graphs, settled by going through every case; region and graph diagrams | 2 | Sets; Bridges |
| 4 | **Calculus of one variable.** Slopes, areas, largest and smallest; results that are cited, then reused | 2 | Open box; Area |
| 5 | **Figures.** Points, distances, right angles; parts that move | 2 | Semicircle |
| 6 | **Space.** Surfaces and solids | 4 | Saddle; the solid view of Open box |
| 7 | **Every whole number.** Induction | 2 | Odd numbers |

Later, in no order: approximate answers with guaranteed bounds, complex numbers,
vectors and matrices, structures such as groups, limits and series, differential
equations, probability, units, reading LaTeX, export to a proof assistant, and use
by another Vivace project.

## 7. The trial

It asks whether the model earns its place before anything is built on it. Agents
get problems with traps, such as a lost case, a false solution, or a division by
something that may be 0, and work in one of three ways: freely, with SymPy, or by
filling in the model's parts.

Measured: wrong answers, traps missed, wrong steps not noticed, and whether a
second reader can find a planted mistake. What each result would lead to is written
down before it is run. The design is the next thing to propose.
