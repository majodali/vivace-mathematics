# The pilot of review

Run 2026-12-30, with the set-up in [use](../use/README.md). Two fresh agents read six
[workings](workings.md). Four have one planted wrong step, and two are sound.

| Working | Planted | Small | Large |
|---|---|---|---|
| 1. A pair of equations | Step 10: two of four sign choices lost | Found | Found |
| 2. Square roots within roots | None | None | None |
| 3. An integral | Step 9: a function with a jump, used as if it had none | Found | Found |
| 4. An inequality | Step 2: "unchanged when two letters are swapped". The conclusion is true | Found | Found |
| 5. Going to 0 uniformly | Step 8: "for every x there is an N" turned round. The conclusion is true | Found | Found |
| 6. Exactly three solutions | None | None | None |

**Every planted step was found, and no sound step was called wrong.** Both also said rightly, for
all six, whether the conclusion is true. They were 92 to 99% sure. It took 81,056 tokens and 61
seconds, and 69,725 tokens and 29 seconds.

By the table agreed beforehand, the model's worth is not in catching mistakes in short work either.

**Limits.** Workings of 10 to 16 steps, with mistakes of well-known kinds, read by agents that knew
there might be some and that had this project's instructions loaded. It says nothing about
long work, or about people.
