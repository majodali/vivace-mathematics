# Trial 1: working in the core model

> Proposed 2026-12-30. The pilot has been run ([pilot](pilot/README.md)), and every answer
> was right. So the solving task in §3 cannot go on as written. §7 proposes what to do
> instead. The rest is as it was before the pilot.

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
It is written, and is trial material only (M17): [checker](checker/check.ml), about 460 lines.
Its cases, sound and faulty, are run by `checker/run-cases.sh`. The form it reads is in
[reference.md](reference.md).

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

## 7. After the pilot: proposed

**Two flaws in this plan** came out with it.

- Choosing problems because Free fails at them favours the other two ways. Problems that are
  easy to do freely and hard in the core would be dropped, and nobody would see them.
- The second question, whether agents can use the core, does not need hard problems. It is
  better asked with easy ones: when the subject can solve the problem anyway, whatever
  goes wrong comes from the core.

| Choice | Cost | For and against |
|---|---|---|
| **A. Ask about use first, then review** (recommended) | About 6 agents, 0.5 to 0.7 million tokens | Four agents write the pilot's problems in the core, two with the checker and two without. Two more look freely for planted mistakes in longer workings, as a pilot for review. It answers M12's question now, and gives up on showing that the model helps solve short problems |
| **B. Write harder problems** until eight are missed | 4 agents, about 0.3 million tokens, for each round, and nobody knows how many rounds | Keeps the trial as planned, with the first flaw above |
| **C. No more trials.** Begin algebra | None now | Quickest. The core would be built before anyone but its author has written in it |

For A, struggle keeps its meaning from §5. What follows:

| Result of A | Then |
|---|---|
| No struggle, with or without the checker | Build algebra on the core as it is |
| No struggle with the checker, struggle without | The same, with the checker built first |
| Struggle both ways | Mend what they trip on. If it is the form and not the model, try a written view (M12) |
| Free review finds every planted mistake | The model's worth is not in catching mistakes in short work either. Rethink what it is for, before building |
| Free review misses some | Run the review comparison as in §3 |

Before any comparison with Free, subjects should run where this project's instructions are not
loaded.
