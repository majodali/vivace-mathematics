# Status and next steps

Written 2026-12-30. Keep it current: a new session reads this first.

## Where things stand

**The first piece of the prototype works:** algebra in one unknown, by operations, as text (M20). A
person or an agent chooses an operation. The tool works out the step, checks it, keeps the cases, and
says what has been proved. It solves the quadratic with a parameter and both problems of Two
equations. What it does, how it was tested and what it cannot do are in
[operations.md](operations.md#what-is-built).

Also done:

- The charter, the core model and twelve example files, in line with the maintainer's rulings (M1 to
  M20, [decisions.md](decisions.md)).
- The first trial ([plan.md §8](../trials/model-1/plan.md#8-after-part-a)). Agents can write in the core
  directly. It did not make them more right, and they wrote "proved" 67 times with nothing proved. So
  operations came next, and levels are now given only by the tool.

## Waiting for the maintainer

- **The trial of operations with agents:** whether to run it, and its three limits
  ([operations.md](operations.md#order), step 2).
- Anything to correct in what was chosen while building
  ([operations.md](operations.md#chosen-while-building-open-to-correction)) and in
  [model.md §11](model.md#11-chosen-since-the-review-open-to-correction).
- The mends to the core that algebra did not need, in
  [use](../trials/model-1/use/README.md#what-the-core-lacks). Geometry needs most of them.

## Next

1. The trial, once its limits are agreed.
2. The page for people: the same engine, typeset, with operations to pick and curves beside it.
3. Geometry, with theorems as operations (M20). Proposed steps can come any time.

## Known gaps

- Steps that may lose solutions are in the model, and the checker does not handle them yet. The second
  problem of Two equations has one in its hand-written working.
- What a claim rests on is in the model and not recorded by the prototype. Theorems and conjectures
  will need it.
- A root equal to a line is often left unsolved when it is squared at once.

## Notes

- `dune build`, `dune test`. This environment has OCaml 4.14.1. dune 3.14 was installed with
  `apt-get install ocaml-dune`, which a new session has to do again.
- `test/compare.py` needs Python with SymPy, in an environment of its own.
- SymPy 1.14 gives the quadratic formula for `a x^2 + 2x + 1 = 0` without a word on
  `a = 0`. Z3 refuses that formula, naming `a = 0`, and proves the corrected cases.
