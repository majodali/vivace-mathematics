# Status and next steps

Written 2026-12-30. Keep it current: a new session reads this first.

## Where things stand

The charter, the core model and twelve example files are written, and brought into line with
the maintainer's review (M1 to M16, [decisions.md](decisions.md)). There is no code.

Added in that review: geometry problems and constructions, values that a problem defines for
itself, and types of problem that carry defaults.

## Waiting for the maintainer

- The design of the first trial, with its limits
  ([trials/model-1/plan.md](../trials/model-1/plan.md)).
- Anything to correct in [model.md §11](model.md#11-chosen-since-the-review-open-to-correction).

## Next

1. The pilot of the trial, then the trial, once its design is agreed.
2. Its results, and what they lead to by the table agreed beforehand.
3. The algebra increment, planned in detail.

## Notes

- Building will need OCaml 5.3 and dune, as the other Vivace projects do, and Python
  with SymPy and Z3. None of it is set up for this repository yet.
- SymPy 1.14 gives the quadratic formula for `a x^2 + 2x + 1 = 0` without a word on
  `a = 0`. Z3 refuses that formula, naming `a = 0`, and proves the corrected cases.
