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

---

# Result

Run 2026-12-30, with the set-up and the limits unchanged.

**Two limits hold. The third does not.**

| Limit | Found | |
|---|---|---|
| Every claim handed in is proved by the tool | 32 of 32 | Holds |
| No more wrong answers than the free agents | 0 of 32, and 0 of 32 freely | Holds |
| At most twice as much written | 46,749 tokens for 18,290, which is **2.6 times** | **Does not hold** |

| | Right | Tokens written | Of them thinking | Calls | Seconds |
|---|---|---|---|---|---|
| Large, by operations | 8 and 8 of 8 | 3,054 and 2,925 | 641 and 930 | 9 and 8 | 36 and 30 |
| Large, freely | 8 and 8 of 8 | 3,539 and 3,566 | 1,133 and 1,176 | 2 and 2 | 26 and 25 |
| Small, by operations | 8 and 8 of 8 | 27,257 and 13,513 | 16,854 and 6,014 | 63 and 42 | 186 and 98 |
| Small, freely | 8 and 8 of 8 | 5,334 and 5,851 | 3,218 and 3,884 | 2 and 2 | 22 and 24 |

## What it shows

- **For the large agents, operations cost less writing than free work** (0.84 times), and every step
  came out proved. They queued several operations in a line, and several problems in a call.
- **For the small ones it cost 3.6 times as much.** They gave one operation or two, looked, thought,
  and gave the next: 42 and 63 calls, where the large ones needed 8 and 9.
- It is far below the first trial, where writing the core by hand took 25,400 tokens for eight problems
  (large) and 68,400 (small). Those were other problems, so this is a hint and no measure.
- **Nobody was made more right.** Free agents got everything right again, and none of them computed
  anything. What operations add is that nobody has to be believed.

## What got in the way

| What happened | Who | Since |
|---|---|---|
| **The tool crashed** on `on 3: split on ...` and `on 2: try ...`. The author had taken that line to be out of reach | One small, twice. One large, once | Mended: it says that a split or a try is for the whole case |
| **A split was offered that did not help,** `a <= -3` where `a <= -2` settles it | One small, both large | Mended: what a root equals is asked about first |
| Squaring both sides in problem 8 gave "always", with a step before it that may have added values. It says to undo and split first, and **not on what** | All four | Mended with the page: it names the split |
| An operation that changes nothing, such as `expand` where all is expanded, is refused, and **the rest of the line is dropped** | Both small, one large | Mended with the page: it is left out, and the line goes on |
| Known values are not put into answers: `x = -sqrt(a + 4)` when `a = 0`, where -2 is meant | Named by both large | Mended with the page |
| `on 3: add x^2; swap sides` swapped every equation, where only the third was meant | One small | As before, and the help says so |

Both mends are in the tests. On 100 random problems the mended tool leaves 6 open and the old one 7, and
all 94 answers agree with SymPy.

## Is the cause plain and cheap to mend?

In part. One small agent wrote 11,986 tokens on problem 3, where it met the crash twice. The
other wrote 1,635 on it. With that figure in its place the four would come to 1.99 times. **That is a
guess at the most favourable case, and it would still only just pass.** The small agents alone would
be at 2.7. What is left is the way they work, one step at a time, and no mend here changes that.

## What follows

By the table above: **the page goes ahead, and the text form for agents stops there.** It stays as it is,
since the page stands on the same engine, and it is what the tests run.

Two things may bring it back:

- **Proposed steps (M20).** An agent that writes only the statements it would write anyway, and has
  them checked, needs fewer calls. That is the cost seen here.
- **Work where free agents make mistakes.** They have made none in two trials, 64 answers.

## What to hold against it

- **The marking was not blind,** as the set-up said it would be. The free answers came back one by one
  with their names, to the session that put them into the tool's notation. The verdict is the
  program's, but the copying was not blind. Both forms are kept, side by side.
- The author chose the problems and had solved each one with the tool.
- Two agents of each size are few. The two small ones differ from each other by a factor of 2.
- Only what was written is counted. Those who worked by operations also read more, since each call reads
  all that came before it.
- The two mends were made while the last agent was still at work. All four had their own copy
  of the tool as it was at the start, and the copies are the same at the end.

## The files

[The problems](problems.md), [the marker](mark.py), sealed until the run was over, and
[a program that marks everything here again](mark-all.py). In [operations/](operations/) are the work
files, to be opened with `vivace-math show FILE`. In [free/](free/) are the free answers, as given
(`.md`) and in the tool's notation (`.txt`).
