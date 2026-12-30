# Status and next steps

Written 2026-12-30. Keep it current: a new session reads this first.

## Where things stand

The charter, the core model and nine examples are drafted, and wait for the
maintainer's review. There is no code. The rulings so far are M1 to M8
([decisions.md](decisions.md)).

## Waiting for the maintainer

- The six questions of [model.md §11](model.md#11-questions-for-the-maintainer).
- The use cases and increments of the [charter](charter.md), §3 and §6.
- The sketched text of the [examples](../examples/README.md).

## Next

1. Take in the review.
2. Propose the design of the trial with agents ([charter §7](charter.md#7-the-trial)).
3. After the trial, plan the algebra increment in detail.

## Notes

- Building will need OCaml 5.3 and dune, as the other Vivace projects do, and Python
  with SymPy and Z3. None of it is set up for this repository yet.
- SymPy 1.14 gives the quadratic formula for `a x^2 + 2x + 1 = 0` without a word on
  `a = 0`. Z3 refuses that formula, naming `a = 0`, and proves the corrected cases.
