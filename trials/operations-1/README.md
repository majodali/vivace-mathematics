# Trial: solving by operations, and freely

Ruled 2026-12-30 (M21). Step 2 of [operations.md](../../docs/operations.md#order).

## Set-up, written before the run

**Who.** Eight fresh agents: four work by operations and four freely. In each four, two are small and
two are large.

**What.** All eight get the same eight new problems: equations in one unknown, with one real number
given. Every problem has a case that is easy to miss, or a solution that is not one.

**This project's instructions are not loaded.** The kind of agent used is given none of them, which
was tried beforehand. Its own instructions say that it searches files and changes nothing. They are the
same for all eight.

| | By operations | Freely |
|---|---|---|
| Given | The problems, each as a work file already stated, and the tool with its `help` | The problems |
| May use | The tool, and nothing else | Anything in reach, Python with SymPy and Z3 included |
| Hands in | The work files, and which problems are finished | For each: the answer, the working, how sure |

**The tool is the one committed as `1105912`,** unchanged. It was not mended on these problems.

**Marking.** By a program that asks Z3 whether the question and the answer hold for the same `a` and
`x`, for every real value of both. It was tried on eight right answers and eight wrong ones, and told
them apart. Free answers are put into the tool's notation first, with the names off and the order
shuffled. The answers themselves will be kept here, so that this can be checked.

**Tokens written** are counted as in [the first trial](../model-1/use/README.md#where-the-effort-went),
thinking included.

### The limits

As ruled, and how each is read:

| Limit | Holds when |
|---|---|
| Every claim they hand in is proved by the tool | Each problem that an agent calls finished has a work file which, run again, ends in "proved" |
| No wrong answers beyond those of the free agents | Out of 32 each, no more are wrong by operations than freely. **A problem left unfinished counts as wrong.** Otherwise handing in nothing would pass |
| They write at most twice as much as the free agents | All four together, against the other four together. Each size is shown as well |

### What each result leads to

| Result | Then |
|---|---|
| All three hold | Keep the text form for agents, and build the page on the same engine |
| The first or second does not | Find out what in the tool led there, and mend it before the page is built on it |
| Only the third does not | The page goes ahead. The text form for agents stops there, unless the cause is plain and cheap to mend |

### Limits of the trial, known beforehand

- **Every problem can be solved with the tool.** The author did each one with it first. So this says
  nothing of problems outside its reach.
- **The problems are already stated for those who work by operations.** Whether agents state a problem
  rightly was tried in the first trial.
- They are short, and the first trial found that free agents get such problems right.
- Eight agents are few. A difference of one or two answers means little.

The problems and the marker are sealed until the run is over. SHA-256: problems
`aec69753c5f319780a68a86c6a58389b959c93e5c94110f118602c8f87d8835e`, marker
`cd0a5163fee09740b6429926cdb6a4afef90ee19b6963920830fe365ccdda85a`.
