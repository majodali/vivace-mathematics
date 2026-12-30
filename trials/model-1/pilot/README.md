# The pilot

Run 2026-12-30. Sixteen candidate problems, solved freely by four fresh agents. Two sets of
eight; each set went to a small agent and a large one, so each problem was tried twice.

## Result

**All 32 answers were right.** Fourteen of the problems had a trap, and no trap was missed.

| Agent | Right | Said it was sure | Tokens | Seconds |
|---|---|---|---|---|
| Set A, small | 8 of 8 | 88 to 97% | 75,948 | 55 |
| Set A, large | 8 of 8 | 98 to 99.9% | 69,020 | 47 |
| Set B, small | 8 of 8 | 90 to 99% | 73,960 | 46 |
| Set B, large | 8 of 8 | 95 to 99% | 70,062 | 54 |

By the rule in the plan, a problem that every agent gets right is dropped. That drops all
sixteen.

The traps were: a lost case (five problems), a solution that is not one or a lost one (two), a second
figure or line (two), a best value at the end of its range or not reached at all (two), a point that
may not exist or is not settled (two), and a pattern that
first breaks at a number of sixteen digits (one). Both agents that met the last one found
that number, by the theory of the equation and not by trying values.

## What it shows

- On short problems of the textbook kind, agents of both sizes avoid these traps unaided. The
  model has nothing to add there, and the solving half of the trial could not have
  shown any difference.
- They split into cases without being told to. The small agents were less sure than the
  large ones and as often right.

## What it does not show

- It is 32 answers to short problems, and says nothing about long ones.
- Nobody has yet used the model, or looked for a planted mistake.
- **The subjects were not quite free.** All four had this project's `CLAUDE.md` loaded, which
  speaks of refusing double meanings, trusting no solver and saying how far a claim is
  proved. They were also asked for the answer "in full" and how sure they were. Either may
  have made them more careful.
- The answers were marked by the session that wrote the key, which knew who wrote each.

The key was checked by machine beforehand. None of the four opened anything outside its
folder but the Python it was given.

## The files

[Set A](problems-A.md) and [set B](problems-B.md), the [key](key.py), and the answers:
[A small](A-small.md), [A large](A-large.md), [B small](B-small.md), [B large](B-large.md). They
were sealed until part A of the trial had run. A later trial needs new problems.
