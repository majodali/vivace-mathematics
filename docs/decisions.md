# Decisions

Rulings by the maintainer. Numbered M, to keep them apart from the D, L and V of
the other projects. M1 to M8 answer the first plan, M9 to M16 the first draft, and
M17 to M19 the first trial. All of 2026-12-30.

## M1. Problems first

The project is for defining, analyzing and solving mathematics problems. "The other
projects will implement their own simpler math tools as needed and will only adopt
this one when it's ready and there is clear advantage."

## M2. Incremental, against use cases

"The project should be incremental, making continual progress against defined use
cases and building more complex capabilities on simpler ones." The order of work is
agreed: charter, model and examples; then a trial with agents; then a prototype,
algebra first ([charter §6](charter.md#6-order-of-work)).

## M3. Several kinds of "proved", clearly named

"We support different kinds of 'proved' depending on need and approach. We need to
define and name them clearly." The names: M11.

## M4. Engine

OCaml. SymPy proposes; Z3 and our own checker test.

## M5. A typed core model, and views of it

"We should define a core unambiguous logical representation (i.e. the 'model' or
more precisely the 'metamodel') and written and displayed representations are views
of that. The core model should be fully typed." Input may be simple text "and
possibly LaTeX". LaTeX is since left out (M16).

This replaces the earlier recommendation, which began from the written notation.

## M6. Simple rendering for each type of problem

"E.g. graphical 2D and 3D spaces for curves and surfaces, notation for
equation/theorems, graph diagrams, others as needed." Custom presentation belongs to
vivace-visualization.

## M7. Not a 3D modeling project

The words "3D modeling metamodel" in the first request were a slip. 2D and 3D
rendering are required.

## M8. Issues are raised when seen

The maintainer asks to be told of "any issues, contradictions or gaps", now "or at
any time in the future".

## M9. Simple types to start

Types are simple, and ranges are conditions, as recommended. "More complex types may be
added as use cases require."

*Set aside for now:* types that carry conditions, such as "positive".

## M10. Undefined, unless the problem defines it

What `1/0` means is "problem dependent and is either undefined or defined per problem".

*Chosen in writing it up, open to correction:* undefined is the default; and a problem may
fill a gap and never change a value that exists
([model.md §4](model.md#4-where-an-expression-is-defined)).

## M11. Four levels

Proved, attested, tested, proposed
([model.md §7](model.md#7-how-far-a-claim-is-proved)).

## M12. The trial is of the core model

"Testing should focus on the core model and only move to renderings if we find agents
struggle using the model directly."

## M13. Defaults by type, which a problem may override

An answer has to be worked out and not only true, and a view follows from the type of the
thing shown, both as recommended. "The type of a problem or thing can have default criteria
and views, which may be overridden in a specific problem statement." A problem or a solution
can define several views.

## M14. Geometry, solved and constructed

"We should support geometry problems be solved and geometry constructions be viewed in
diagrams." The first draft had one theorem of geometry and no construction.

## M15. Set theory as a foundation comes later; vivace-logic is only borrowed from

There is "no defined relationship" with vivace-logic. "Continue to borrow as needed. We may
merge the two projects later."

## M16. LaTeX is not read

"No need for reading LaTeX."

## M17. A throwaway checker, and a pilot first

The trial may have a small checker written for it, before any code of the prototype. It is
trial material, and the prototype does not start from it. A pilot of four agents comes first.

*This bends M2,* which put the trial before any code: agents cannot use the core directly
with nothing to read it.

## M18. After the pilot: use first, then review

Choice A of [plan.md §7](../trials/model-1/plan.md#7-after-the-pilot): six agents, four writing in
the core and two reviewing freely.

## M19. Solutions are found interactively, by operations on the model

"One objective for this project was to create an interactive solution finding system for human
users displaying typeset notation, with the core model as the underlying data model and having
interactive stepwise operations." The charter did not say so before.

*Then under discussion:* the same operations for agents, as text. Settled in M20.

## M20. Operations are built, algebra first

"Your plan is good, go ahead and build step 1": algebra in one unknown, as text, with the
mends to the core that it needs ([operations.md](operations.md)). The steps after it are not
ruled on yet.

Two goals to add later:

- **Theorems as operations, or even conjectures.** "An important goal is to apply theorems as
  operations (or even conjectures)."
- **Proposed steps.** "Another goal is to propose reasoning steps and have the system check/prove
  them - for some problems, this may speed up an agent's work, but only when it operates within a
  narrow solution search budget."

## M21. The trial of operations is run, with the three limits

Every claim handed in is proved by the tool; no more wrong answers than the free agents; at most
twice as much written ([trials/operations-1](../trials/operations-1/README.md)).

*Run the same day. The first two hold, and the third does not: 2.6 times as much. As agreed
beforehand, the page goes ahead and the text form for agents stops there.*

## M22. The page is started, with what the trial left open

"Start the page": step 3 of [operations.md](operations.md#order), and with it the four things that the
trial left open, since people would meet them too.

*Three of the four are mended.* The fourth is how `on 3: add x^2; swap sides` is read. The number goes with
the first operation alone, as before, and the help says so. On the page the question does not come up.

*Not in the page, though the charter had it there:* functions that a problem defines for itself.
