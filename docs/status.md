# Status and next steps

Written 2026-12-30. Keep it current: a new session reads this first.

## Where things stand

The charter, the core model and twelve example files are written, and brought into line with
the maintainer's review (M1 to M16, [decisions.md](decisions.md)). The prototype has no code.

The first trial has run ([plan.md §8](../trials/model-1/plan.md#8-after-part-a)):

- Agents can write in the core directly, from one page of reference. No written view is needed
  for them.
- It did not make them more right. Working freely, they missed no trap in 32 answers and no
  planted mistake in 12 reviews.
- They wrote "proved" 67 times with nothing proved. The level of a claim has to come from a tool.
- The core has gaps, listed in [use](../trials/model-1/use/README.md#what-the-core-lacks).

A throwaway checker for the core's plain form was written for the trial only (M17).

Added in the maintainer's review: geometry problems and constructions, values that a problem defines for
itself, and types of problem that carry defaults.

The relationship with vivace-logic is agreed (M20): apart, one table of words, borrowing by copy.

## Waiting for the maintainer

- What the model is for, now that its first reason has no support: four choices, with a
  recommendation, in [plan.md §8](../trials/model-1/plan.md#8-after-part-a).
- Whether to build operations on the model first, for people and agents alike:
  [operations.md](operations.md). It would take the place of choice A in that plan.
- The mends proposed for the core, in [use](../trials/model-1/use/README.md#what-the-core-lacks).
- Anything to correct in [model.md §11](model.md#11-chosen-since-the-review-open-to-correction).

## Next

1. The ruling on what the model is for. The charter's purpose and order of work follow from it.
2. The mends to the core, once agreed.
3. The first build, planned in detail.

## Notes

- Building will need OCaml 5.3 and dune, as the other Vivace projects do, and Python
  with SymPy and Z3. None of it is set up for this repository yet.
- SymPy 1.14 gives the quadratic formula for `a x^2 + 2x + 1 = 0` without a word on
  `a = 0`. Z3 refuses that formula, naming `a = 0`, and proves the corrected cases.
