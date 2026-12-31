# Examples

Twelve files, chosen to pull the core model ([docs/model.md](../docs/model.md)) in
different directions, and one of equations for the page. The text is a **sketched** written view
of the model. The prototype reads the three files of algebra marked below, and none of the others yet.

| Example | Branch | What it tests |
|---|---|---|
| [quadratic.math](quadratic.math) | Algebra, read | Cases on a parameter; where an expression is defined |
| [two-equations.math](two-equations.math) | Algebra, read | Steps that add or lose solutions |
| [equations.math](equations.math) | Algebra, read | Seven equations whose answer changes with what is given, each with a trap |
| [open-box.math](open-box.math) | Calculus, geometry | The best value; two workings of different strength; linked 2D and 3D views |
| [area-between.math](area-between.math) | Calculus | An exact value; true against worked out; cited results |
| [semicircle.math](semicircle.math) | Geometry | Points without coordinates; choosing axes; a figure that moves |
| [two-triangles.math](two-triangles.math) | Geometry | A length to work out; a figure that shows every solution |
| [constructions.math](constructions.math) | Geometry | Constructions step by step; a point that has to exist; one built with another |
| [sets.math](sets.math) | Set theory | Going through every case; a case that breaks a claim |
| [odd-numbers.math](odd-numbers.math) | Whole numbers | Induction; tested against proved |
| [saddle.math](saddle.math) | Calculus, two variables | A surface and a plane in space |
| [bridges.math](bridges.math) | Graphs | Types a problem declares; a graph diagram |
| [defined-here.math](defined-here.math) | Algebra | What a problem defines for itself, where there would be no value |

`bridges.math` was added to the eight first proposed because graph diagrams were asked
for (M6). `two-triangles.math` and `constructions.math` came with geometry (M14), and
`defined-here.math` with M10. `equations.math` came with the page (M22).

## The parts of a file

| Part | Holds |
|---|---|
| `type:` | The type of problem, which gives defaults for the next two (M13) |
| `answer uses:` | What a worked-out answer may use, where it is not the default |
| `views:` | Pictures, and what moves in them. Left out, the defaults are used, as in the first of `sets.math` |
| `given:` | `let` gives a name its type or its value. `suppose` states what is taken to hold. `take` gives a value to what has none |
| `find:` or `decide:` | The question. `every` asks for all of them; `the` also claims there is just one |
| `answer:` | The solutions, case by case; or yes, or no; or the parts of a construction, in order |
| `working:` | Steps. Each says how it relates to the one before: `same`, `may add`, `may lose`, `so`, or `=` |
| `support:` | How far each claim is proved. The tool would write this; here it is what we expect it to say |
| `expect:` | Claims that must come out true |
| `refused:` | Wrong answers and steps that must be refused, and why |

## Checked so far

The answers, the values and identities in the working, and the reasons under
`refused:` were checked with SymPy, Z3 and small programs on 2026-12-30, and those of `equations.math`
with Z3 on 2026-12-31, for every value of what is given. The wording
of the steps, and what `support:` expects, were checked by reading only.

`dune test` also runs the three files of algebra through the prototype. It finds the same
answers by operations. Its checker accepts the working in the files, but for the one with a `may lose`
step, which it does not handle yet. The other files need words that the prototype does not have.
