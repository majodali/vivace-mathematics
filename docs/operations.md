# Finding a solution by operations

> Proposed 2026-12-30, from the maintainer's suggestion (M19). Nothing is built.

## The idea

Whoever solves a problem, a person or an agent, no longer writes the next statement. They choose
an **operation**, and the tool works out the statement, says how it relates to the last one, and
says what the step needs. One engine has two faces:

- **a page for people:** typeset notation, where they pick a part and choose from what can be done to
  it;
- **a text form for agents:** the same statements in ordinary notation, and commands.

## How it would look, as text

```
1   a x^2 + 2 x + 1 = 0

> divide both sides by a
    refused: a may be 0. You can split on a = 0.

> split on a = 0
  when a = 0
2     2 x + 1 = 0                       same as 1, since a = 0
  > subtract 1; divide by 2
3     x = -1/2                          same as 2
  when a != 0
  > multiply by a; complete the square in x
4     (a x + 1)^2 = 1 - a               same as 1, since a != 0
  > split on 1 - a < 0
    when 1 - a < 0
5       none                            a square is never below 0
    when 1 - a >= 0
    > take square roots; subtract 1; divide by a
6       x = (-1 + sqrt(1 - a))/a  or  x = (-1 - sqrt(1 - a))/a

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

## Proposed order

1. **Algebra in one unknown, as text.** Statements shown in ordinary notation, about fifteen
   operations, a separate check of each step, and levels given by the tool. Cases: Quadratic, and
   Two equations. The mends to the core that these need come first.
2. **A small trial, before the page.** Four agents on new problems of this kind, by operations, and
   four freely, where this project's instructions are not loaded. Limits proposed, to be agreed
   before it is run:
   - every claim they hand in is proved by the tool;
   - no wrong answers beyond those of the free agents;
   - they write at most twice as much as the free agents. In the trial it was 4 to 9 times.
3. **The page for people:** the same engine, typeset, with parts to pick and operations offered
   for each, and the curve beside it.
4. Then geometry, and the results that can be cited.

The page is an aim in itself (M19), so 1 is not wasted if agents gain little from it. If
agents do gain little, only their text form stops there.
