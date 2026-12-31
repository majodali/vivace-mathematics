# Status and next steps

Written 2026-12-31. Keep it current: a new session reads this first.

## Where things stand

**Algebra in one unknown works, as text and as a page.** A person points at a part of an equation or
chooses an operation. The tool works out the step, checks it, keeps the cases, draws the curves, and
says what has been proved. What it does, how it was tested and what it cannot do are in
[operations.md](operations.md): [the engine](operations.md#what-is-built) (M20) and
[the page](operations.md#the-page) (M22).

Also done:

- The charter, the core model and thirteen example files, in line with the maintainer's rulings (M1 to
  M22, [decisions.md](decisions.md)).
- The first trial ([plan.md §8](../trials/model-1/plan.md#8-after-part-a)). Agents can write in the core
  directly. It did not make them more right, and they wrote "proved" 67 times with nothing proved. So
  operations came next, and levels are now given only by the tool.
- The trial of operations (M21, [result](../trials/operations-1/README.md#result)). All 32 answers were
  right and proved by the tool. Large agents wrote less than when working freely, and small ones 3.6
  times as much. Together that is 2.6 times, over the limit of twice. So the text form for agents gets
  no more work for now.

## Waiting for the maintainer

- **What to correct in the page,** after using it. What was chosen while building it is
  [listed](operations.md#chosen-for-the-page-open-to-correction).
- **What comes next.** Geometry is recommended, with theorems as operations (M20).
- Anything to correct in what was chosen for the engine
  ([operations.md](operations.md#chosen-while-building-open-to-correction)) and in
  [model.md §11](model.md#11-chosen-since-the-review-open-to-correction).

## Next

1. Geometry, with theorems as operations (M20). It needs most of the mends to the core listed in
   [use](../trials/model-1/use/README.md#what-the-core-lacks), so it starts with a plan to agree on.
2. Proposed steps can come any time.

## Known gaps

- Functions that a problem defines for itself were planned for the page, and are not read yet.
- Steps that may lose solutions are in the model, and the checker does not handle them yet. The second
  problem of Two equations has one in its hand-written working.
- What a claim rests on is in the model and not recorded by the prototype. Theorems and conjectures
  will need it.
- A root equal to a line is sometimes left unsolved when it is squared at once.
- The page has been tried in Chromium only.

## Notes

- `dune build`, `dune test`. This environment has OCaml 4.14.1. A new session has to install the rest
  again: `apt-get install ocaml-dune js-of-ocaml libjs-of-ocaml-dev`.
- `node test/page.js` drives the page in a browser. It needs Playwright with Chromium.
- `test/compare.py` needs Python with SymPy, in an environment of its own.
- SymPy 1.14 gives the quadratic formula for `a x^2 + 2x + 1 = 0` without a word on
  `a = 0`. Z3 refuses that formula, naming `a = 0`, and proves the corrected cases.
