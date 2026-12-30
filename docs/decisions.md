# Decisions

Rulings by the maintainer. Numbered M, to keep them apart from the D, L and V of
the other projects. All of 2026-12-30.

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
define and name them clearly." Names are proposed in
[model.md §7](model.md#7-how-far-a-claim-is-proved) and not yet ruled.

## M4. Engine

OCaml. SymPy proposes; Z3 and our own checker test.

## M5. A typed core model, and views of it

"We should define a core unambiguous logical representation (i.e. the 'model' or
more precisely the 'metamodel') and written and displayed representations are views
of that. The core model should be fully typed." Input may be simple text "and
possibly LaTeX".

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
