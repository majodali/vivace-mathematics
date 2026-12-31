# Finding a solution by operations

> Proposed 2026-12-30, from the maintainer's suggestion (M19). Two parts are built: the
> [engine, as text](#what-is-built) (M20), and [the page](#the-page) (M22). The rest is a plan.

## The idea

Whoever solves a problem, a person or an agent, no longer writes the next statement. They choose
an **operation**, and the tool works out the statement, says how it relates to the last one, and
says what the step needs. One engine has two faces:

- **a page for people:** typeset notation, where they pick a part and choose from what can be done to
  it;
- **a text form for agents:** the same statements in ordinary notation, and commands.

## How it looks, as text

What the tool prints for the quadratic. The lines with `>` are the operations chosen, and they are
all that was typed.

```
1   a x^2 + 2x + 1 = 0
> divide by a
    refused: a may be 0. You can split on a = 0.
> split on a = 0
  when a = 0
2     2x + 1 = 0                                    same as 1, since a = 0
  > solve
3     x = -1/2                                      same as 2
  when a != 0
1     a x^2 + 2x + 1 = 0                            again
  > complete the square
4     (a x + 1)^2 = 1 - a                           same as 1, since a != 0
  > take square roots
    refused: 1 - a may be below 0. You can split on a <= 1.
  > split on a <= 1
    when a <= 1
4       (a x + 1)^2 = 1 - a                         again
    > take square roots
5       a x + 1 = sqrt(1 - a) or a x + 1 = -sqrt(1 - a)  same as 4, since 1 - a >= 0
    > solve
6       x = (sqrt(1 - a) - 1)/a or x = (-sqrt(1 - a) - 1)/a  same as 5, since a != 0
    when a > 1
4       (a x + 1)^2 = 1 - a                         again
7       none                                        same as 4: a square is never below 0

answer:
  when a = 0:
    x = -1/2
  when a != 0 and a <= 1:
    x = (sqrt(1 - a) - 1)/a
    x = (-sqrt(1 - a) - 1)/a
  when a > 1:
    none
right, complete, covering: proved
```

The working, the relations between steps, the cases and the levels are all written by the tool.

## What it settles, and what it does not

| Found in the trial | With operations |
|---|---|
| "Proved" written 67 times, with nothing proved | A step made by an operation is checked when it is made. The tool gives the level |
| Half of what was written was working | It becomes short commands |
| 16 files refused for their form | A command can be mistyped. A statement cannot be badly formed |
| Two lengths given for one segment | Refused: the last step does not follow |
| A problem stated wrongly, or a question given back as its answer | **Not settled.** Stating a problem is still done by hand. What an answer may use has to be checked separately |

**An operation keeps a step right. It does not say which step to take.** That stays with the person or
the agent.

**An operation can have a mistake in it too.** So each result is checked again by a small, separate
checker, as for any solver.

## How much it would cover

The 111 reasons given for steps in the trial, sorted by hand, and roughly:

| Kind of step | Of 111 | Needs |
|---|---|---|
| Rearranging: both sides, factors, squares, roots | 38 | Operations of algebra |
| Putting in a value, using a definition, plain logic | 23 | A few general operations |
| Signs and sizes: "this is never below 0 here" | 27 | An operation that has Z3 or our own checker settle it |
| Geometry: cosine rule, triangle inequality, choosing axes | 23 | Results that can be cited, later |

So about half could be done with a first set of some fifteen operations, and three quarters with
the third row.

## For agents

It should help, for two reasons: they write less, and what they hand in is proved. Two cautions:

- **Each reply costs a turn.** So several operations can be sent at once. The tool stops at the first
  one refused.
- Agents are already right on short problems without any of this. What they gain there is proof
  and not speed. Operations may win time back on what the core cost them, and are not
  expected to beat writing freely.

Ordinary notation is worth having for them as well. It is about half as long as brackets, and
the tool now does most of the writing. The page needs the same notation, so it costs little.

## What is built

**Problems:** one equation in one real unknown, or several joined by `or`, with real numbers given
and conditions on them. Sums, products, fractions, whole powers and square roots.

| Operation | |
|---|---|
| `add E`, `subtract E`, `multiply by E`, `divide by E` | Both sides. The last two where E is not 0 |
| `swap sides`, `expand`, `collect`, `clear fractions` | The same equation, written another way |
| `factor`, `set factors to 0` | |
| `complete the square`, `take square roots` | |
| `square both sides` | May add solutions, so each is tried at the end |
| `solve` | Where the unknown stands once, times a number |
| `use a = 0` | Puts in a value that is known here |
| `split on C` | Two cases: C, and not C |
| `on 2: OPERATION` | On one of several joined by `or`, for that one operation. Without it, an operation is done on all that are not solved. A split or a try is for the whole case |
| `try E`, `undo` | |

The tool does four things unasked: it puts in a value when a case gives one, drops what cannot be,
tries each solution where one may be false, and moves on to the next case. It says each time. An
operation that changes nothing is left out, and the rest of the line goes on.

**To run it:** `dune build`, then `dune exec vivace-math -- help`. `solve FILE` is for typing.
`new`, `do` and `show` keep the work in a file, for agents, who come back once per command.

### How a step is checked

1. The operation gives a statement. The checker ([check.ml](../lib/check.ml)) works out by itself how
   it relates to the one before, by the rule in [model.md §6](model.md#6-working), and refuses it if
   it does not follow.
2. "Not 0 here" and "not below 0 here" are shown by contradiction: a sum of things that are not below
   0, one of them above 0, that comes to exactly 0. A search finds the sum
   ([search.ml](../lib/search.ml)) and the checker adds it up ([signs.ml](../lib/signs.ml)). So no
   outside solver is needed for these steps.
3. When every case is closed, the whole working is checked again from the question, and only then
   does the tool write "proved".

The checker rests on six files, about 820 lines, with nothing from outside. **One thing is shared:**
the operations and the checker use the same arithmetic of polynomials, so a mistake there could
pass both. The random tests are there for that. They work the values out by other code.

### How it was tested

| Test | Result |
|---|---|
| Ten example problems, by operations | The same answers as in their files, at every value tried |
| 150 random problems, by a small program that takes any operation that works and any split offered. Its answers compared with SymPy at 14 values of `a` | 141 solved, no difference at 1,974 places. 9 left unsolved |
| 8,000 rounds of random facts and steps given to the checker, many of them wrong. What it accepted was tried at 625 exact points | 1,349 statements and 5,939 steps accepted, none wrong |
| Six mistakes put into copies of the operations on purpose | All six refused by the checker |

The figures are of 2026-12-31, after the changes that came with the page. The first tests, a day before,
were as large and found nothing wrong either.

The first, and a short form of the third, run with `dune test`. The comparison with SymPy is run by
hand ([compare.py](../test/compare.py)).

Working unsolved problems by hand found two faults that these tests had missed. Both are mended, and
have tests of their own:

- **In the checker:** where no solution goes with some value of `a`, and that came out late, the case was
  left out of the answer while the cases were still called covering. No operation led there.
- **In the operations:** a split was offered and then refused, which left no way on.

### What it cannot do yet

- **Inequalities, several unknowns, sizes without sign, other roots.** They are refused with the reason.
- **A root equal to a line,** as in `sqrt(x + 4) = 2x + a`, is hard when it is squared at once: the
  conditions end in roots inside roots, which the search cannot settle. The case stays open and nothing
  is claimed. Splitting first on where the line is below 0 avoids it, and that split is offered now,
  both before squaring and after it has led nowhere.
- **A root over a fraction with the unknown under it,** as in `sqrt(1/x) = 2`. It cannot be squared yet.
- **Work is limited.** Each question gets a fixed amount of it, counted and not timed, so the answer
  is the same on every machine. The slowest of the 150 problems took 1.8 seconds, over many operations.
- **Steps that may lose solutions.** Operations never make one: they ask for a split instead.
- Large numbers are refused, never rounded: from 2,147,483,647 in a statement, and from 2^53 on the way.

### Chosen while building, open to correction

1. **Multiplying or dividing by what may be 0 is refused,** with a split offered. Only squaring may
   add solutions.
2. **A split takes its cases in order,** and the first has to be closed before the second.
3. **`solve` stops at a square.** There is no operation for the quadratic formula. It would be shorter
   and would show less.
4. **A condition is shown as it was typed.** `suppose a > b` comes back as `b < a`, because the core has
   one word for both.
5. **OCaml 4.14 and dune 3.14,** which are what could be installed here. The other Vivace projects use
   5.3, and nothing here should stand in the way of that.

## The page

One file, `web/vivace-math.html`, of about 350 KB. It holds the engine, turned into JavaScript, and its
fonts. Nothing is sent anywhere, and nothing has to be served: it opens from disk.

**To build it:** `dune build`, where js_of_ocaml is installed. It comes out as
`_build/default/web/vivace-math.html`. Without js_of_ocaml everything but the page is built.

| What one can do | |
|---|---|
| **Point at a part** of the open line | It is marked, and what can be done with it is offered. Again takes in more. The arrow keys do the same |
| **Choose an operation** | Each is offered with what would come of it. Where it needs a split first, that is what is offered. What is not possible is listed apart, with the reason |
| **Type an operation** | The same as in the terminal, several at once too |
| **Go back** | Undo, or go back to before any operation |
| **See the curves** | Of the question, of the open line, or of any line by its number. Solutions found are marked |
| **Move what is given** | The slider stops at the values where the answer changes, and keeps within what is supposed. It follows the case that is open |
| **Ask a question of one's own** | One equation, and what is supposed. A whole problem or work file can be pasted in |
| **Copy it as text** | A work file that the terminal reads |

**The page adds no mathematics.** What is offered, tried, refused and proved comes from the engine that
the terminal uses. The pictures are worked out with rounded numbers. They prove nothing, and the page
says so.

### How the page was tested

| Test | Result on 2026-12-31 |
|---|---|
| A browser solves the ten problems on the page, by typing. The answers are compared with the terminal's for the same work ([page.js](../test/page.js)) | The same |
| The same test points, chooses and undoes, by mouse and by keyboard, and asks its own questions, wrong ones too. It opens the page from 360 to 1600 wide, light and dark | As expected |
| About 2,700 presses at random on whatever was offered, and the working compared with the terminal's | No difference. Nothing was offered and then refused |
| The random tests above, run as JavaScript and as a native program | The same output |

This was in Chromium alone. **Firefox and Safari have not been tried,** nor a screen reader. The
notation is MathML, which both draw, though it may look different there.

### What the page does not do

- Only curves in the plane are drawn.
- **Functions that a problem defines for itself** (the first of
  [defined-here.math](../examples/defined-here.math)) were planned for this increment and are left for
  the next one that needs them. The engine cannot read them yet.
- Two people cannot work on one problem together, and nothing is kept but the last working, in the
  browser.

### Chosen for the page, open to correction

1. **One file and no server.** It makes the page easy to pass on. Each change means a new file.
2. **MathML with the STIX fonts,** and no library for typesetting.
3. **The best guess comes first, and no more advice is given.** The page does not say which operation
   leads to the answer.
4. **Each operation is shown with its result** before it is chosen. That helps to choose. It also takes away
   some of the thinking, which matters if the page is to teach.
5. **The sliders follow the case that is open,** so a value one has chosen can move.
6. **It starts at values where the two sides meet as often as possible,** so that there is something to see.
7. **It opens on the quadratic, partly solved,** to show what a working looks like.
8. **The solutions are shown as rounded numbers in the picture,** and exactly in the answer.

## Order

1. **Algebra in one unknown, as text.** Built.
2. **A small trial, before the page.** Run (M21): four agents on eight new problems by operations, and four
   freely. Every claim was proved by the tool and no answer was wrong. They wrote 2.6 times as much as
   the free agents, where at most twice was the limit
   ([result](../trials/operations-1/README.md#result)).
3. **The page for people:** the same engine, typeset, with parts to pick and operations offered
   for each, and the curve beside it. Built (M22, [above](#the-page)).
4. Then geometry. Not started, and not yet ruled on.

The page is an aim in itself (M19). The text form for agents stays as it is and gets no more work for
their sake, until proposed steps or harder problems give a reason to.

## Later (M20)

**Theorems as operations, and conjectures.** A theorem says what it needs and what it gives, which is
the shape of an operation. Choosing one asks for its conditions, as dividing by `a` asks that `a` is
not 0. What it is worth depends on how far the theorem is proved:

| Applied | The result is |
|---|---|
| A theorem proved here | Proved |
| A theorem that is cited | Proved, resting on that theorem |
| A conjecture | Proposed, resting on that conjecture, and so is all that follows from it |

The levels and "resting on" are in the model already
([model.md §7](model.md#7-how-far-a-claim-is-proved)). The prototype does not record what a claim
rests on yet, since nothing in step 1 cites anything.

**Proposed steps.** Someone writes the next statement, and the tool tries to show that it follows.
The checker can do that today for a statement close to the last one: it is how it checks the
operations, and its search has a fixed budget already. Further apart, it needs to search for the
steps between as well. The tool would answer in one of three ways: it follows, here is a value where it fails, or not settled
within the budget. The last says nothing against the step.
