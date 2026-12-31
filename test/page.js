// Drives the page in a browser, as a person would: it points, chooses and types, and
// then compares what the page says with what the program for the terminal says.
//
//   dune build && node test/page.js [the page]
//
// It needs Playwright with Chromium, so it is not a part of `dune test`.

const { chromium } = require("playwright"), { execFileSync } = require("child_process");
const fs = require("fs"), os = require("os"), path = require("path");
const built = path.join(__dirname, "..", "_build", "default");
const page_file = path.resolve(process.argv[2] || path.join(built, "web", "vivace-math.html"));

let wrong = 0;
const expect = (what, ok, more) => { if (!ok) wrong++; console.log(`${ok ? "ok   " : "WRONG"}  ${what}${ok || more === undefined ? "" : ": " + JSON.stringify(more)}`); };

/* The answer in the text that the terminal shows for a work file. */
const terminal = work => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "vivace-")), file = path.join(dir, "work.math");
  fs.writeFileSync(file, work);
  const shown = execFileSync(path.join(built, "bin", "main.exe"), ["show", file], { encoding: "utf8" });
  fs.unlinkSync(file); fs.rmdirSync(dir);
  return shown.slice(shown.indexOf("answer:"));
};

async function opened(browser, options = {}) {
  const page = await browser.newPage({ viewport: { width: 1280, height: 900 }, reducedMotion: "reduce", ...options });
  page.setDefaultTimeout(8000);
  /* What the engine raises is a list, so it is taken apart here to be read. */
  await page.addInitScript(() => addEventListener("error", e => { if (e.error) console.error("raised: " + JSON.stringify(e.error, (k, v) => v && typeof v === "object" && "c" in v ? v.c : v) + " " + e.message); }));
  page.on("console", m => { if (m.type() === "error") expect("no error in the page", false, m.text()); });
  page.on("pageerror", e => expect("no error in the page", false, e.message));
  await page.goto("file://" + page_file);
  /* Whatever was asked for is done, and all that can be done next has been tried. */
  page.quiet = async () => { await page.waitForTimeout(30); await page.waitForFunction(() => document.querySelector("#title").textContent && !document.querySelector("[aria-busy]"), null, { timeout: 30000 }); };
  page.type_in = async text => { await page.fill("#operation", text); await page.click("#do"); await page.quiet(); };
  page.open = async title => { await page.selectOption("#problem", { label: title }); await page.quiet(); };
  page.see = selector => page.locator(selector).evaluateAll(l => l.filter(e => e.offsetParent !== null || e.closest("svg, math")).map(e => e.textContent.replace(/\s+/g, " ").trim()));
  page.lines = () => page.locator(".line").count();
  page.work = () => page.evaluate(() => page_state().text);
  await page.quiet();
  return page;
}

const problems = {
  "A quadratic with a parameter": ["split on a = 0; solve", "complete the square", "split on a <= 1", "take square roots; solve"],
  "Two straight lines": ["split on a = 1; split on b = 0; solve"],
  "Three solutions, or one": ["collect; factor; set factors to 0; split on a >= 0; take square roots"],
  "A root on one side": ["split on x >= 0; square both sides; collect; complete the square; split on 1 + 4a >= 0; take square roots; solve; split on a <= 0"],
  "Two fractions": ["clear fractions; collect; split on a = 0; solve; complete the square; take square roots; solve"],
  "A solution that is not always one": ["clear fractions; collect; split on a >= -4; take square roots; split on a = 0"],
  "Always true, for one value": ["clear fractions; collect; split on a = 0; solve"],
  "A square under a root": ["split on a - 2x >= 0"],
  "Working that adds a solution": ["square both sides; collect; factor; set factors to 0; solve"],
  "Working that loses a solution": ["collect; factor; set factors to 0; solve"]
};

const parts = {
  async "Each problem, typed, gives the answer of the terminal"(browser) {
    const page = await opened(browser);
    const titles = await page.locator("#problem option:not([hidden])").allTextContents();
    expect("every problem on the page is tried here", titles.length === Object.keys(problems).length && titles.every(t => problems[t]), titles);
    for (const [title, operations] of Object.entries(problems)) {
      await page.open(title);
      if (await page.locator("#again").isEnabled()) { await page.click("#again"); await page.quiet(); }
      for (const o of operations) await page.type_in(o);
      const work = await page.work(), shown = terminal(work);
      const cells = await page.evaluate(() => page_state().found.map(c => (c.when ? "when " + c.when.text + ":" : "") + (c.found.length ? c.found.map(f => f.text).join("") : "none")).join(""));
      const same = shown.slice(7, shown.search(/\nright/)).replace(/\s/g, "") === cells.replace(/\s/g, "");
      expect(title, same && await page.locator("#answer").isVisible(), [cells, shown]);
    }
    await page.close();
  },

  async "A solution by pointing and choosing only"(browser) {
    const page = await opened(browser);
    const choose = async name => { await page.locator(".offer", { has: page.locator(`.name:text-is("${name}")`) }).first().click(); await page.quiet(); };
    await page.click("#again"); await page.quiet();
    expect("starting over leaves the question alone", await page.lines() === 1);
    /* the a in a x^2, and then what it stands in */
    await page.locator('.now [data-at="0.0.0.0.0"]').click(); await page.quiet();
    expect("a letter can be pointed at", (await page.see(".now .pick"))[0] === "a");
    expect("and has its own operations", (await page.locator(".offer").count()) === 2);
    await page.locator('.now [data-at="0.0.0.0.0"]').click(); await page.quiet();
    expect("pointing at it again takes in more", (await page.see("#picked"))[0].startsWith("With a"));
    await page.keyboard.press("Escape"); await page.quiet();
    expect("escape lets it go", await page.locator(".now .pick").count() === 0);
    await page.locator('.now [data-at="0.0.1"]').click(); await page.quiet();
    await page.locator(".offer").first().click(); await page.quiet();
    expect("1 is subtracted from both sides", (await page.see(".line.now .m"))[0].replace(/\W/g, "") === "ax22x1", await page.see(".line.now .m"));
    await page.click("#undo"); await page.quiet();
    expect("and that is undone", await page.lines() === 1);
    /* What it needs is offered first */
    await page.locator(".offer.no").first().click(); await page.quiet();
    expect("a split that is needed is offered in its place", (await page.see(".case h2"))[0].startsWith("When a"));
    for (let i = 0; i < 12 && !await page.locator("#answer").isVisible(); i++) {
      const names = await page.see(".offer .name");
      const next = ["solve", "take square roots", "complete the square"].find(n => names.includes(n));
      await page.locator(".offer").nth(names.indexOf(next)).click(); await page.quiet();
    }
    expect("the first of a few operations leads to the answer", await page.locator("#answer .cell").count() === 3);
    await page.close();
  },

  async "What is refused, and what is undone"(browser) {
    const page = await opened(browser);
    await page.open("A square under a root");
    const before = await page.work();
    for (const [typed, said] of [["divide by a", "may be 0"], ["frobnicate", "is not an operation"], ["add 1/0", ""], ["add <img src=x>", "a value is wanted"]]) {
      await page.type_in(typed);
      const why = (await page.see("#said"))[0];
      expect(`${typed}: ${why}`, why.startsWith("Not done") && why.includes(said) && await page.work() === before);
    }
    expect("nothing typed in becomes a part of the page", await page.locator("#said img").count() === 0);
    await page.type_in("multiply by 1");
    expect("what changes nothing is left out", (await page.see("#said"))[0].startsWith("That changes nothing") && await page.work() === before, await page.see("#said"));
    await page.type_in("square both sides");
    expect("squaring leads nowhere here, and the page says why", (await page.see(".said")).some(s => s.includes("squaring before this may have added")));
    await page.locator(".said button").click(); await page.quiet();
    expect("one press undoes it and splits first", (await page.work()).includes("operations:\n  split on a - 2x >= 0\n") && await page.locator("#answer").isVisible());
    await page.locator(".chose").first().hover();
    await page.locator(".chose .back").first().click(); await page.quiet();
    expect("one can go back to before an operation", await page.work() === before);
    await page.type_in("swap sides"); await page.keyboard.press("Tab"); await page.keyboard.press("Control+z"); await page.quiet();
    expect("control and z undo", await page.work() === before);
    await page.close();
  },

  async "By keyboard"(browser) {
    const page = await opened(browser);
    await page.open("Two straight lines");
    await page.locator(".now .m").focus();
    const picked = async () => (await page.see(".now .pick"))[0];
    const at = [];
    for (const k of ["ArrowRight", "ArrowRight", "ArrowLeft", "ArrowDown", "ArrowRight", "ArrowUp"]) { await page.keyboard.press(k); await page.quiet(); at.push(await picked()); }
    expect("the arrows go to each part", JSON.stringify(at.map(t => t.replace(/[^a-z+]/g, ""))) === JSON.stringify(["ax+b", "x", "ax+b", "ax", "b", "ax+b"]), at);
    await page.locator("#move-a").focus();
    const a = () => page.evaluate(() => document.querySelector(".slider output").textContent);
    const first = await a(); await page.keyboard.press("ArrowRight");
    expect("and move the slider", first !== await a());
    await page.close();
  },

  async "The picture"(browser) {
    const page = await opened(browser);
    await page.open("A solution that is not always one");
    for (const o of problems["A solution that is not always one"]) await page.type_in(o);
    const marks = () => page.see("#svg .mark");
    const to = async v => { await page.evaluate(v => { const s = document.getElementById("move-a"); s.value = v; s.oninput(); }, v); return marks(); };
    expect("the solutions for a = 5", JSON.stringify(await to(5)) === '["x = −3","x = 3"]', await marks());
    expect("at a = 0 there is one, and a hole", JSON.stringify(await to(0)) === '["x = −2"]' && await page.locator('#svg circle[r="4.5"]').count() === 1, await marks());
    expect("the slider rests at a value where the answer changes", JSON.stringify(await to(0.03)) === '["x = −2"]');
    expect("below -4 there is none", (await to(-5)).length === 0 && (await page.see("#here"))[0].includes("no real x"));
    expect("the case that holds is marked in the answer", (await page.see("#answer .cell.at")).length === 1 && (await page.see("#answer .cell.at"))[0].includes("<"));
    expect("the values where it changes can be pressed", JSON.stringify(await page.see(".stops button")) === '["−4","0"]', await page.see(".stops button"));
    await page.locator(".stops button").first().click();
    expect("at -4 both are the same", JSON.stringify(await marks()) === '["x = 0"]', await marks());
    /* Two givens, and every x at one pair of values */
    await page.open("Two straight lines");
    await page.type_in(problems["Two straight lines"][0]);
    await page.evaluate(() => { for (const [n, v] of [["a", 1], ["b", 0]]) { const s = document.getElementById("move-" + n); s.value = v; s.oninput(); } });
    expect("where every x is an answer, the line is marked as a whole", (await page.see("#here"))[0].includes("every real x") && await page.locator('#svg path[stroke-width="9"]').count() === 1, await page.see("#here"));
    /* A line from squaring crosses where nothing is solved */
    await page.open("Working that adds a solution");
    await page.type_in("square both sides; collect; factor; set factors to 0; solve");
    await page.locator('.line .n[data-n="2"]').click();
    expect("a squared line is drawn with one dot, and says so", (await marks()).length === 1 && (await page.see("#proviso"))[0].includes("came from squaring"));
    await page.close();
  },

  async "A question of one's own"(browser) {
    const page = await opened(browser);
    const ask = async (where, suppose = "") => { await page.click("#own-open"); await page.fill("#own-where", where); await page.fill("#own-suppose", suppose); await page.click("#own-start"); await page.quiet(); };
    await ask("k x^2 = m", "k > 0");
    expect("its letters are given", (await page.see("#given"))[0].replace(/ /g, "").startsWith("Letkbearealnumber.Letmbearealnumber.Supposek>0"), await page.see("#given"));
    await page.type_in("divide by k; split on m >= 0; take square roots");
    expect("and it is solved", await page.locator("#answer").isVisible() && await page.locator(".slider").count() === 2);
    const k = v => page.evaluate(v => { const s = document.getElementById("move-k"); s.value = v; s.oninput(); return document.querySelector(".slider output").textContent; }, v);
    expect("what is given moves only as far as is supposed", (await k(2)).includes("2") && /=\s2$/.test(await k(-2)) && (await page.see("#proviso"))[0].startsWith("k stops here"), await k(-2));
    await ask("k x = 1", "k > 100");
    expect("what is supposed may lie outside of the slider, and that is said", (await page.see("#here"))[0].startsWith("Outside of what is supposed"));
    for (const [where, said] of [["ax = 1", "write a x"], ["x^2 + 1", "comparison"], ["1/2x = 3", "under it or beside it"], ["x < 1", "only an equation"], ["", "Write an equation first"]]) {
      await ask(where);
      expect(`${where || "nothing"}: ${(await page.see("#own-why"))[0]}`, ((await page.see("#own-why"))[0] || "").includes(said) && await page.locator("#own-why").isVisible());
      await page.click("#own-close");
    }
    await ask("3 = 4");
    expect("one that is never true is closed at once", await page.locator("#answer").isVisible());
    await ask("x^2 = 2x + 3");
    await page.type_in("collect; factor; set factors to 0");
    const work = await page.work();
    await page.reload(); await page.quiet();
    expect("it is still there when the page is opened again", await page.work() === work);
    await page.close();
  },

  async "On narrow screens, and in the dark"(browser) {
    for (const [width, height] of [[360, 740], [400, 800], [700, 900], [1000, 800], [1600, 1000]]) for (const colorScheme of ["light", "dark"]) {
      const page = await opened(browser, { viewport: { width, height }, colorScheme });
      await page.open("A root on one side");
      await page.type_in(problems["A root on one side"][0]);
      const size = await page.evaluate(() => [document.documentElement.scrollWidth, innerWidth, document.querySelector("#svg").clientHeight]);
      expect(`${width} wide, ${colorScheme}: nothing goes past the side, and there is a picture`, size[0] <= size[1] && size[2] > 150, size);
      await page.close();
    }
  },

  async "Inside another page, with little allowed"(browser) {
    const outer = await browser.newPage(); outer.setDefaultTimeout(8000);
    const rules = "default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; font-src data:; worker-src 'none'";
    await outer.route("http://page.test/**", r => r.request().url().endsWith("/page")
      ? r.fulfill({ body: fs.readFileSync(page_file, "utf8"), contentType: "text/html; charset=utf-8", headers: { "content-security-policy": rules } })
      : r.fulfill({ body: '<!DOCTYPE html><iframe sandbox="allow-scripts" src="/page" style="width: 1200px; height: 800px"></iframe>', contentType: "text/html" }));
    await outer.goto("http://page.test/");
    const page = outer.frame({ url: /page$/ });
    await page.waitForFunction(() => document.querySelectorAll(".offer").length > 1);
    await page.fill("#operation", "split on a <= 1; take square roots; solve"); await page.press("#operation", "Enter");
    await page.waitForFunction(() => document.querySelectorAll("#answer .cell").length === 3);
    expect("it solves without a worker, storage or forms", true);
    await page.click("#own-open"); await page.fill("#own-where", "2x = 6"); await page.press("#own-where", "Enter");
    await page.waitForFunction(() => document.querySelector("#title").textContent === "Your own question");
    expect("and takes a question", true);
    await outer.close();
  },

  async "Without a worker"(browser) {
    const page = await browser.newPage(); page.setDefaultTimeout(8000);
    await page.addInitScript(() => { window.Worker = class { constructor() { throw new Error("not allowed"); } }; });
    await page.goto("file://" + page_file);
    await page.waitForFunction(() => document.querySelectorAll(".offer").length > 1);
    await page.fill("#operation", "split on a <= 1"); await page.click("#do");
    await page.waitForFunction(() => document.querySelectorAll(".case").length === 3);
    expect("the page does the work itself", true);
    await page.close();
  }
};

(async () => {
  const browser = await chromium.launch();
  /* Each part has its own page, so they can go side by side. */
  await Promise.all(Object.entries(parts).map(async ([name, part]) => {
    const context = await browser.newContext(), log = [], own = { newPage: async o => { const c = await browser.newContext(o); const p = await c.newPage(); const close = p.close.bind(p); p.close = async () => { await close(); await c.close(); }; return p; } };
    try { await part(own); } catch (e) { expect(name, false, e.message.split("\n").slice(0, 3)); }
    await context.close();
  }));
  await browser.close();
  console.log(wrong ? `${wrong} WRONG` : "all as expected");
  process.exit(wrong ? 1 : 0);
})();
