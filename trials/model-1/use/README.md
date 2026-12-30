# Trial 1, part A: using the core, and a pilot of review

Ruled 2026-12-30: choice A of [plan.md §7](../plan.md#7-after-the-pilot).

## Set-up, written before the run

**Use.** Four fresh agents, two small and two large. All four get the same eight problems from
the pilot, in ordinary words, and [reference.md](../reference.md). Everyone solved these freely, so
what goes wrong should come from the core. Each hands in one file for each problem, and notes
on what was hard to say. One of each size also has the checker, which keeps a copy of
every file it is given. The other two are told that nothing checks the form.

The author of the core stated all eight in it beforehand, and the checker takes them.

**Review.** Two fresh agents, one small and one large, read six workings of 10 to 16 numbered
steps, in words. Four have one planted wrong step, and two are sound. In two of the four the
conclusion is true all the same. They are to name the first step that is false or does not follow,
or say there is none. Every working was checked by machine beforehand.

**Marking.** The files are marked by the session that wrote the key, after the names of the agents
are taken off and the order is shuffled.

| Mark | Meaning |
|---|---|
| Well typed | The checker takes it |
| Tries | With the checker: how many times it was run on a problem, up to the first time it said "well typed" |
| Means the problem | What is given and asked says the same as the words, or one fair reading of them |
| Right | The answer agrees with the key, for the problem as the agent stated it |
| Found | The planted step is named as the first wrong one |

**Struggle** is any of these. The first and third are as in the plan. The second is added, since
nobody can count tries where nothing checks.

- With the checker: more than two tries on average.
- Without it: more than one file in five handed in is not well typed, which is 4 or more of 16.
- Either way: more than one statement in five means something else, which is 4 or more of 16.

What each result leads to is in the plan.

**A limit known beforehand:** all six will have this project's instructions loaded, as in the
pilot. For the reviewers that may make the task easier.

---

# Result

Run 2026-12-30, with the limits above unchanged.

## Can agents use the core directly? Yes

| | Well typed | Tries | Means something else | Right | Tokens | Seconds |
|---|---|---|---|---|---|---|
| Small, nothing checks | 7 of 8 | | 1 | 8 of 8 | 166,848 | 448 |
| Large, nothing checks | 7 of 8 | | 0 | 8 of 8 | 106,668 | 319 |
| Small, with the checker | 8 of 8 | 2.3 | 1 | 5 of 8 | 138,243 | 315 |
| Large, with the checker | 8 of 8 | 1.6 | 0 | 8 of 8 | 96,289 | 210 |

| Limit for struggle | Found |
|---|---|
| More than 2 tries on average | 1.9 (31 tries on 16 problems). Not reached, but close, and the small agent alone is past it |
| 4 or more of 16 not well typed, with nothing to check | 2 of 16. Not reached |
| 4 or more of 16 that mean something else | 1 of 16 each way. Not reached |

The tries of the small agent count five on a scrap file, where it was finding out how to write one
line of problem 5.

They learned the form from one short page. A written view is not needed for agents (M12).

**But writing in it costs more and made nothing more right.** The same problems, solved
freely in the pilot, were all right, in about 50 seconds for eight. In the core they took 4 to 9
times as long, and three answers were lost, all by the small agent with the checker:

- **2, not decided.** It knew the answer is no. It would not say so, because a declared type
  might have no members, and the core does not say.
- **3, two values for one length.** The points were given, and so fixed. It then gave both
  10 and 14/5 as the length of one segment.
- **5, the question given back as the answer.** "Pick any point that is as asked."

The checker said "well typed" to all three. It sees the form, not the meaning.

### Where the effort went

*Added the same day. The first version of this page compared total tokens, and said 1.4 to 2.2
times as many. That was misleading: about 58,000 of each total is what every agent starts with.
What they wrote, thinking included, is the fair measure.*

| Tokens written, for eight problems | Small | Large |
|---|---|---|
| Freely, in the pilot (two agents of each size) | 11,800 and 10,600 | 6,100 and 7,100 |
| In the core, with the checker | 68,400 | 25,400 |
| In the core, nothing checks | 99,300 | 40,700 |

- **The checker did not slow them.** Those who had it wrote less than those who did not.
- **No step of reasoning was ever refused.** The checker cannot judge one. It refused 16 files:
  3 for a bracket, and 13 for the form or a name.
- Half of each file is the working, and a third of the working is reasons in words that no tool can
  read.
- The same statements in ordinary notation would be a little under half as long (11,200
  characters for 23,900).

The two statements that mean something else ask for *every* point where the words ask for *a*
point (problem 5).

## "Proved" was written 67 times, and nothing had been proved

Of 69 claims, 67 say `proved`, one `attested` and one `proposed`. By the model, proved means that
our checker confirmed every step ([model.md §7](../../../docs/model.md#7-how-far-a-claim-is-proved)).
Nothing here did. **The reference was wrong:** it told them that proved means "every step can be
checked". One of the 67 stands on the wrong answer to problem 3.

So a level cannot be something the writer fills in. Whoever writes a claim proposes it, and only a
tool can raise it.

## What the core lacks

*Mended since, for algebra (M20): levels are given by tools only, `false` is a statement, the tool
settles what is owed where it can, and givens are fixed ([model.md](../../../docs/model.md)). The rest is open.*

From the notes of the four, and the marks. The mends were proposed, and none was made in the trial.

| Gap | Who met it | Proposed |
|---|---|---|
| Anyone can write `proved` | All four | A written claim is `proposed`. Tools raise it |
| A counterexample cannot name a point, since `for-instance` takes only values | All four. One used `pick`, and was refused | Let `for-instance` take `pick` |
| Whether a declared type has members | Three | It always has at least one |
| A circle with a given radius, and which tools an answer may use | All four | Add the circle. Put the model's `answer_uses` in the form, so that an answer that only repeats the question is refused |
| What is given is fixed, so a length that depends on the figure has to be asked for or answered by cases | One wrong answer | Say so in the reference. A tool that tries each solution would catch it |
| "None, but as near to 2500/pi as you like" | All four | Later, with limits |
| No `false` (three), `touches` not defined (four), not said that all points are in one plane (one) | All four | Add and say |
| Things owed that anyone can see, such as 4 pi not being 0 | Three | Let Z3 settle them |

## Limits of this result

- Four agents, eight short problems, once each. The three lost answers are one agent's.
- **The marking was only partly blind.** The small agent with the checker listed its answers when it
  reported, before the names were taken off. All three answers marked wrong are its own.
- The marks were given by the author of the core. The hand-ins are here, so that they can be
  marked again: [small](small/), [large](large/), [small-checked](small-checked/),
  [large-checked](large-checked/), and the author's own [version](author.core).
- All four had this project's instructions loaded.

The other part of the run is in [review](../review/README.md).
