# Vivace mathematics

A prototype of a formal model of mathematics problems for
[Vivace](https://github.com/majodali/vivace): what is given, what is asked, the
answer, the working, how far each claim is proved, and pictures drawn from it.
Algebra, calculus, geometry, set theory and other branches are vocabularies over
one core.

| | |
|---|---|
| [docs/status.md](docs/status.md) | Where the work stands and what is next. Read first |
| [docs/charter.md](docs/charter.md) | Purpose, scope, use cases, order of work |
| [docs/model.md](docs/model.md) | The core model, and what in it is open to correction |
| [docs/operations.md](docs/operations.md) | Finding a solution by operations on the model: what is built, how it is checked, what comes next |
| [docs/decisions.md](docs/decisions.md) | The maintainer's rulings, M1 onward |
| [examples/](examples/README.md) | Thirteen problem files, with the answers expected |
| [trials/](trials/model-1/plan.md) | The first trial: its plan, its [pilot](trials/model-1/pilot/README.md), and what came of [using the core](trials/model-1/use/README.md) and of [review](trials/model-1/review/README.md). The second, [of operations](trials/operations-1/README.md) |

## The prototype

It solves equations in one unknown, step by step. You choose the operations, and the tool works out
each step, checks it, and says what has been proved. It needs OCaml 4.14 or later and dune 3.14.

```bash
dune build
```

```bash
dune exec vivace-math -- solve examples/quadratic.math
```

Then type `split on a = 0`, or `help`. `dune test` runs the tests.

**The page** shows the same working typeset, with parts to point at, operations to choose, and the curves
beside it. With js_of_ocaml installed (on Debian and Ubuntu, `js-of-ocaml` and `libjs-of-ocaml-dev`),
`dune build` makes it as one file, which opens from disk: `_build/default/web/vivace-math.html`.

| | |
|---|---|
| `lib/expr.ml`, `problem.ml` | The core model, as far as algebra needs it |
| `lib/text.ml`, `file.ml` | Ordinary notation and problem files, read and written |
| `lib/q.ml`, `poly.ml`, `signs.ml`, `check.ml` | The checker, and what it relies on |
| `lib/search.ml`, `algebra.ml`, `operation.ml` | What finds each step. Nothing here is relied on |
| `lib/session.ml`, `work.ml`, `bin/main.ml` | Cases, taking back, work files, commands |
| `lib/offer.ml`, `mathml.ml`, `plane.ml`, `page.ml` | What the page is told: what to offer for a part, notation, curves |
| `web/` | The page itself, and the engine behind it |
| `test/` | Sessions with their expected output, wrong steps, the example files, and random tests |
