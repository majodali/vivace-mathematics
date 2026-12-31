# vivace-mathematics: session notes

Read `docs/status.md` first, then `docs/charter.md` and `docs/model.md`.

- Decisions on goals, scope, meaning and notation are the maintainer's. Put
  options with their costs and a recommendation, and log the ruling in
  `docs/decisions.md` (M1, M2, ...). Choices made while working are listed as
  open to correction, never presented as settled.
- Raise issues, contradictions and gaps when they are seen (M8).
- Text with more than one reading is refused with a reason, never guessed at.
- No solver is trusted. Say how far each claim is proved, by the names in
  `docs/model.md` §7.
- Check the mathematics of an example by machine before committing it, wrong
  answers under `refused:` included.
- The model comes first: a written or displayed form is a view of it (M5).
- The model, the examples and later the code change together.
- The other Vivace projects are read, never changed. Copied code keeps a header
  that says where it came from.
- `dune build` and `dune test` before each commit. After a change in output that
  is meant, read the difference and then update `test/run.expected`.
- After a change to the page or the engine, `node test/page.js` too. It needs js_of_ocaml for the build
  (`docs/status.md`, Notes), and a look at the page itself, on a phone's width as well.
- The page adds no mathematics: what it offers and says comes from `lib/`.
- What the checker relies on (`q`, `expr`, `poly`, `signs`, `problem`, `check` in
  `lib/`) stays small. A change there needs the random tests run at length
  (`test/soak.ml`), and `test/compare.py`.
