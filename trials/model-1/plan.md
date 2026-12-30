# Trial 1: working in the core model

> Proposed 2026-12-30. Nothing has been run. The limits in §5 are to be agreed before
> it is, and not changed after.

## 1. What it asks

1. Do agents make fewer mistakes when they have to fill in the model: cases, how each step
   relates to the last, what is owed, how far each claim is proved?
2. Can they work in the core directly, or do they struggle (M12)?

## 2. Three ways of working

Every agent has Python, SymPy and Z3, since that is what it would have in practice.

| Way | Hands in |
|---|---|
| **Free** | An answer and its working, in any form, saying how sure it is |
| **Model** | The same in the core's plain form ([model.md §10](../../docs/model.md#the-core-written-directly)), from a short reference. Nothing checks it |
| **Checked** | As Model, with a command that says whether it is well typed and lists what is owed |

The third is there because a model has two possible uses: writing it may make an agent
think, and a tool may catch what the agent missed. Only a comparison tells them apart.

**It needs a small program before the prototype.** The order of work puts the trial before
any code (M2), and an agent cannot use the core directly with nothing to read it (M12).
Proposed: a throwaway one, of about 300 lines, kept here as trial material. A sketch of it
has read three problems.

## 3. Tasks

**Solve.** Ten problems, in ordinary words. Eight have a trap of the kinds in the examples: a
lost case, a false solution, a lost one, something that may be 0, a best value that does not
exist, a second figure, a point that may not exist, a pattern that breaks late. Two have
none, to see whether an agent invents one. None is taken from `examples/`.

**Review.** Six workings, four with one planted wrong step and two sound. One reader gets
them in words, another in the core. Find the first wrong step, or say there is none.

A **pilot** comes first: sixteen candidate problems, solved freely. Those that every agent
gets right tell nothing and are dropped. If fewer than eight are left, harder ones are
written.

The problems and answers are checked by machine, and are pushed only after the run, so that
no subject can find them.

## 4. Subjects and measures

Fresh agents of two sizes, a small and a large. Each solver takes five problems in one way,
and each reviewer takes all six workings in one form: 12 solvers and 4 reviewers, after a
pilot of 4. The nine designers in vivace-visualization's comparison used about 113,000 tokens
each. At that rate this is about 2.3 million tokens.

| Measure | How |
|---|---|
| Wrong answers, and traps missed | Against the key |
| False confidence | Says it is complete, or sure, and is not |
| Struggle | Tries until well typed; statements that mean something other than the problem says; tokens; time |
| Mistakes found in review | Planted steps found, and sound steps called wrong |

Answers are marked by an agent that is not told which way made them, where the form does not
give it away.

## 5. What each result would lead to

**Struggle** means either of these: more than two tries on average before a problem is well
typed, or more than one statement in five that does not mean what the problem says.

| Result | Then |
|---|---|
| Model and Checked both miss at least a third fewer traps than Free, with no struggle | Build algebra as planned |
| Fewer traps missed, with struggle | Keep the model, and try a written view next |
| Only Checked is better | The checker is what matters. Algebra begins with it, and less is asked of the writer |
| No better at solving, and better at review or in honest confidence | The model is for stating and checking, not for finding. The charter's use cases are put in a new order |
| No better anywhere | Stop, and rethink before building |

## 6. What it will not show

- It is small. A difference of one or two problems could be chance.
- Agents are not people. It says nothing about whether people can read any of this.
- We choose the problems and the traps, and they suit the model.
- The subjects may see this project's instructions, which speak of cases and of what is owed.
- It covers short problems, and no pictures.
