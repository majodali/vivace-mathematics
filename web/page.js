"use strict";
{
const $ = id => document.getElementById(id);
const el = (name, cls, text) => { const e = document.createElement(name); if (cls) e.className = cls; if (text !== undefined) e.textContent = text; return e; };
/* Only for what the engine has set: it has escaped every name and word in it. */
const set = (e, html) => { e.innerHTML = html; return e; };
const upper = s => s[0].toUpperCase() + s.slice(1);
const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
const show = v => { const r = Math.round(v * 1000) / 1000; return (Math.abs(r - v) > 1e-9 ? r.toFixed(2) : String(r)).replace("-", "\u2212"); };

/* ---- The engine. It holds the session in a worker, so that the page stays quick. ---- */

const engine = (() => {
  const direct = (name, args) => new Promise(done => setTimeout(() => done(vivace[name](...args)), 0));
  let worker = null, waiting = new Map(), last = 0;
  try {
    const code = $("engine").textContent + `
      ;onmessage = e => { const { id, name, args } = e.data; let answer;
        try { answer = vivace[name](...args); } catch (why) { answer = JSON.stringify({ came: "broken", why: String(why) }); }
        postMessage({ id, answer }); };`;
    worker = new Worker(URL.createObjectURL(new Blob([code], { type: "text/javascript" })));
    worker.onmessage = e => { waiting.get(e.data.id).done(e.data.answer); waiting.delete(e.data.id); };
    /* Where a worker is not allowed, the page does the work itself. */
    worker.onerror = () => { worker = null; const all = [...waiting.values()]; waiting.clear(); (async () => { for (const w of all) w.done(await direct(w.name, w.args)); })(); };
  } catch (_) { worker = null; }
  return async (name, ...args) => JSON.parse(worker
    ? await new Promise(done => { waiting.set(++last, { done, name, args }); worker.postMessage({ id: last, name, args }); })
    : await direct(name, args));
})();

/* ---- What is open ---- */

let source = null;                      /* { text, number, title } */
let state = null;
let turn = 0;                           /* goes up with each thing done, so that late answers are left out */
let busy = false, waiting = Promise.resolve();
/* One thing at a time: while one is being done, a new one waits for it, or is let go. */
const alone = f => waiting = waiting.catch(() => {}).then(async () => {
  busy = true; document.body.setAttribute("aria-busy", "true");
  try { return await f(); } finally { busy = false; document.body.removeAttribute("aria-busy"); }
});
const at = {};                          /* the value of each given, for the picture */
let drawn = "question";                 /* "question", "open", or the number of a line */
let view = null;                        /* { x, y, w }: the middle of the plane, and how much of x is seen */

window.page_state = () => state;
const keep = () => { try { localStorage.setItem("vivace-mathematics", JSON.stringify({ source, operations: state.operations })); } catch (_) {} };

const open = (from, operations = []) => alone(async () => {
  let came = await engine("open", from.text, from.number);
  if (came.came !== "done") return came;
  turn++;
  if (operations.length) came = await engine("perform", operations.join("; "));
  source = from; state = came.state; drawn = "question"; $("said").replaceChildren();
  for (const k in at) delete at[k];
  begin();
  sliders(); home(); fresh();
  $("problem").value = String(from.index ?? "own");
  return came;
});

/* Values to begin with: such as are supposed, and at which the two sides meet as often as may be. */
function begin() {
  const moves = state.view.moves, share = moves.length < 3 ? [.8, .65, .35, .2, .5, 1, 0] : [.8, .35, 1];
  let some = [{}];
  for (const m of moves) some = some.flatMap(v => share.map(t => ({ ...v, [m.name]: Math.round((m.from + (m.to - m.from) * t) * 2) / 2 || 0 }))).slice(0, 500);
  let best = -1, chosen = some[0];        /* what is supposed may lie outside of all of them */
  for (const v of some) {
    Object.assign(at, v);
    if (!supposed()) continue;
    const meet = vivace.changes(names(), values(), state.x, state.events[0].where.text, state.view.from, state.view.to).length;
    if (meet > best) { best = meet; chosen = v; }
  }
  Object.assign(at, chosen);
}

/* Shows the state as it now is. */
function fresh() {
  halted = null; keep(); working(); into_case(); offers(null); draw();
}

/* ---- The working ---- */

let now = null;                         /* where the open line is set */
let within = {};                        /* the conditions of the case that each line is in */

function line(e) {
  const row = el("div", "line"), n = el("button", "n", String(e.n)), m = el("div", "m");
  n.type = "button"; n.title = "Draw this line"; n.setAttribute("aria-label", `Line ${e.n}. Draw it`); n.dataset.n = e.n;
  n.onclick = () => { drawn = drawn === e.n ? "question" : e.n; draw(); };
  if (e.statement.text === "none" || e.statement.text === "always") {
    m.append(set(el("span", "word"), e.statement.text === "none" ? `no ${unknown()} at all` : `every ${unknown()}`)); n.disabled = true;
  } else set(m, e.statement.html);
  row.append(n, m);
  const why = el("p", "why");
  if (e.how === "again") why.textContent = "again";
  if (e.how === "same") set(why, `same as ${e.from}` + (e.note ? (e.note.startsWith("since ") ? ", " : ": ") + e.note : ""));
  if (e.how === "follows") { why.classList.add("adds"); why.textContent = `follows from ${e.from}, and may add solutions`; }
  if (why.childNodes.length) row.append(why);
  return row;
}

const button = (text, act, cls) => { const b = el("button", cls, text); b.type = "button"; b.onclick = act; return b; };
function split_button(split, back) {
  const b = set(button("", () => back ? undo_and_split(back, split.text) : perform("split on " + split.text)), (back ? "Undo that, and split on " : "Split on ") + split.html);
  return b;
}

function working() {
  $("title").textContent = state.title;
  const first = $("first"), lines = $("lines");
  first.replaceChildren(); lines.replaceChildren();
  let places = [lines], row = null, path = [];
  within = { 1: [] };
  const last = state.events.length - 1;
  state.events.forEach((e, i) => {
    const place = places[places.length - 1];
    if (e.is === "asked") {
      const given = set($("given"), [...e.given, "find every real " + e.x.html + " where"].map(upper).join(". "));
      row = line({ n: 1, statement: e.where, how: "asked" });
      first.append(row);
    } else if (e.is === "line") { row = line(e); place.append(row); within[e.n] ??= path; within.open = path; }
    else if (e.is === "chose") {
      const c = set(el("div", "chose"), "<span>" + e.html + "</span>");
      c.append(button("Back to before this", () => act("back", e.number), "back"));
      place.append(c);
    } else if (e.is === "said") {
      const p = set(el("div", "said"), upper(e.html) + ".");
      if (e.split && state.here && i === last) p.append(split_button(e.split, e.back));
      (state.events.length > 1 && !lines.childNodes.length && e.depth === 2 && !e.split && row.parentNode === first ? first : place).append(p);
    } else if (e.is === "when") {
      places = places.slice(0, e.depth); path = [...path.slice(0, e.depth - 1), e];
      const c = el("section", "case");
      c.append(set(el("h2"), "When " + e.condition.html));
      places[places.length - 1].append(c); places.push(c);
    }
  });
  now = null;
  if (state.here) {
    /* the open line is the last one shown */
    row.classList.add("now");
    for (let c = row.closest(".case"); c; c = c.parentNode.closest(".case")) c.classList.add("open");
    now = row.querySelector(".m");
    if (!row.querySelector(".n").disabled) set(now, state.here.options.join('<span class="word"> or </span>'));
    now.tabIndex = 0; now.setAttribute("role", "group");
    now.setAttribute("aria-label", "The open line. Point at a part of it, or move with the arrow keys");
    pick(null, false); fits();
  }
  $("next").hidden = !state.here;
  $("undo").disabled = $("again").disabled = !state.operations.length;
  answer();
}

/* The open line is set as large as there is room for. */
function fits() {
  if (!now) return;
  now.style.fontSize = "";
  const most = parseFloat(getComputedStyle(now).fontSize);
  for (let size = most; size > 18 && now.scrollWidth > now.clientWidth + 1; size -= 1.5) now.style.fontSize = size + "px";
}

const levels = {
  right: () => "every value found answers the question",
  complete: () => "there are no others",
  covering: () => `no value of ${state.names.join(" or ")} is left out`
};
function answer() {
  const found = state.events[state.events.length - 1], box = $("answer");
  box.hidden = found.is !== "found";
  if (box.hidden) return box.replaceChildren();
  box.replaceChildren(el("h2", "", "Answer"));
  for (const c of found.cells) {
    const row = el("div", c.when ? "cell" : "cell alone"), is = el("div", "is");
    if (c.when) { row.append(set(el("div", "if"), "when " + c.when.html)); row.dataset.when = c.when.text; }
    if (!c.found.length) is.append(set(el("span", "none"), `no real ${unknown()}`));
    for (const f of c.found) is.append(set(el("span", f.where ? "every" : ""), f.html));
    row.append(is); box.append(row);
  }
  const p = el("p", "levels");
  for (const [name, level] of found.levels) {
    p.append(el("b", "", `${upper(level)} ${name}`), `: ${levels[name]()}. `);
  }
  box.append(p);
}

/* ---- Doing things ---- */

const act = (name, ...args) => busy ? null : alone(async () => {
  turn++;
  const inside = $("next").contains(document.activeElement) && document.activeElement !== $("operation");
  const came = await engine(name, ...args);
  if (came.state) state = came.state;
  tell(came);
  fresh();
  if (inside && now) now.focus({ preventScroll: true });
  const see = state.here ? $("next") : $("answer"), r = see.getBoundingClientRect();
  if (r.top > innerHeight - 220 || r.top < 60) see.scrollIntoView({ block: state.here ? "center" : "end", behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth" });
  return came;
});
const perform = text => act("perform", text);
async function undo_and_split(back, on) { await act("back", back); return perform("split on " + on); }

function tell(came) {
  const said = $("said"); said.replaceChildren(); said.className = "";
  if (came.came === "refused" || came.came === "broken") {
    said.className = "refused";
    set(said, (came.operation ? "Not done: " : "") + (came.came === "broken" ? "the page itself failed at this. Undo, and please report it" : came.why) + ".");
    if (came.left) said.append(` Not tried after that: ${came.left}.`);
    if (came.split) said.append(split_button(came.split));
  } else if (came.came === "nothing") {
    for (const e of came.told || []) if (e.is === "said") said.append(set(el("p"), upper(e.html) + "."));
  }
}

/* ---- What can be done next ---- */

async function offers(place) {
  const mine = turn, list = $("offers");
  const asked = offers.asked = (offers.asked || 0) + 1;
  const late = () => mine !== turn || asked !== offers.asked;
  if (!state.here) { list.replaceChildren(); list.removeAttribute("aria-busy"); return; }
  list.setAttribute("aria-busy", "true");
  const f = await engine("offers", place);
  if (late()) return;
  const head = $("picked"); head.replaceChildren();
  if (place) {
    head.append(set(el("span"), "With " + f.part.html), button("Let go", () => pick(null)));
    if (up(place)) head.append(button("Take in more", () => pick(up(place))));
  } else head.textContent = "Point at a part of the equation, or choose:";
  list.replaceChildren();
  const wait = el("p", "wait", "Trying what can be done"), not = [], seen = new Set();
  list.append(wait);
  for (const o of f.offers) {
    const p = await engine("preview", o.text);
    if (late()) return;
    const key = p.gives ? p.gives.text : o.text;
    if (p.came === "nothing" || (p.came === "done" && seen.has(key))) continue;
    if (p.came === "refused" && !p.split) { not.push([o, p]); continue; }
    if (p.came === "refused") { if (seen.has("split on " + p.split.text)) { not.push([o, p]); continue; } }
    seen.add(key);
    list.insertBefore(offer(o, p), wait);
  }
  wait.remove(); list.removeAttribute("aria-busy");
  if (!list.childNodes.length) list.append(el("p", "wait", place ? "Nothing is offered for this part alone. Take in more, or type an operation." : "Nothing more is offered here. Type an operation."));
  if (not.length) {
    const d = el("details"), ul = el("ul");
    d.append(el("summary", "", "Not possible on this line, and why"), ul);
    for (const [o, p] of not) ul.append(set(el("li"), `<b>${o.html}</b>: ${p.why}`));
    list.append(d);
  }
}

function offer(o, p) {
  const b = button("", () => perform(p.came === "refused" ? "split on " + p.split.text : o.text), "offer");
  b.append(set(el("span", "name"), o.html));
  const gives = el("span", "gives");
  if (p.came === "refused") { b.classList.add("no"); set(gives, `<span class="needs">First split on ${p.split.html}: ${p.why}</span>`); }
  else if (p.cases) set(gives, `<span class="needs">into the case ${p.cases[0].html} and the case ${p.cases[1].html}</span>`);
  else if (p.gives) {
    if (p.gives.text === "none" || p.gives.text === "always") gives.append(set(el("span", "needs"), p.gives.text === "none" ? `no ${unknown()} at all` : `true for every ${unknown()}`));
    else set(gives, p.gives.html);
    if (p.adds) gives.append(el("small", "", "may add solutions, so each is tried at the end"));
  } else if (p.came === "unknown") gives.append(el("small", "", "this takes longer to work out"));
  b.append(gives);
  return b;
}

/* ---- Pointing at a part ---- */

let picked = null;
const part = p => now.querySelector(`[data-at="${p}"]`);
const up = p => { const q = p.slice(0, p.lastIndexOf(".")); return q.includes(".") ? q : null; };
function pick(place, ask = true) {
  if (now) for (const e of now.querySelectorAll(".pick, .touch")) e.classList.remove("pick", "touch");
  picked = place;
  if (place && now) part(place).classList.add("pick");
  if (ask) offers(place);
}
/* What a press on this would pick: the smallest part, and one that is picked already takes in more. */
function meant(target) {
  const e = target.closest && target.closest("[data-at]");
  if (!e || !now || !now.contains(e)) return undefined;
  let p = e.getAttribute("data-at");
  if (!p.includes(".")) return null;
  if (picked && (p === picked || p.startsWith(picked + "."))) return up(picked);
  return p;
}
$("ask").parentNode.addEventListener("click", e => { const p = meant(e.target); if (p !== undefined && !busy) pick(p); });
$("ask").parentNode.addEventListener("pointerover", e => {
  if (!now || e.pointerType === "touch") return;
  for (const t of now.querySelectorAll(".touch")) t.classList.remove("touch");
  const p = meant(e.target);
  if (p) part(p).classList.add("touch");
});
document.addEventListener("keydown", e => {
  if ((e.ctrlKey || e.metaKey) && e.key === "z" && !e.shiftKey && !/^(INPUT|TEXTAREA)$/.test(e.target.tagName)) { e.preventDefault(); if (state.operations.length) act("undo"); return; }
  if (e.key === "Escape" && picked) { pick(null); return; }
  if (!now || e.target !== now) return;
  const all = [...now.querySelectorAll("[data-at]")].map(x => x.getAttribute("data-at")).filter((p, i, l) => p.includes(".") && l.indexOf(p) === i);
  const parent = p => p.slice(0, p.lastIndexOf("."));
  const beside = by => { const l = all.filter(p => picked ? parent(p) === parent(picked) : p.split(".").length === 2); return picked ? l[l.indexOf(picked) + by] : l[0]; };
  let to;
  if (e.key === "ArrowRight") to = beside(1); else if (e.key === "ArrowLeft") to = beside(-1);
  else if (e.key === "ArrowUp") to = picked && up(picked); else if (e.key === "ArrowDown") to = picked ? all.find(p => parent(p) === picked) : beside(0);
  else return;
  e.preventDefault(); if (to) pick(to);
});

/* ---- The plane ---- */

const names = () => [...state.names, state.x];
const values = () => state.names.map(n => at[n]);
const holds = text => vivace.holds(names(), values(), text);
const supposed = () => state.suppose.every(holds);

function home() {
  const v = state.view; view = { x: (v.from + v.to) / 2, y: 0, w: (v.to - v.from) * 1.04 };
}

/* The curves that are drawn: pairs of sides, one pair for each alternative. */
function curves() {
  let n = drawn;
  if (n === "open") n = state.here ? state.here.n : null;
  if (typeof n === "number" && n > 1 && state.lines[n]) return { n, list: state.lines[n] };
  return { n: 1, list: state.view.curves };
}

/* What is found for the values the sliders are at. */
function solutions() {
  const cell = state.found.find(c => !c.when || holds(c.when.text));
  if (!cell) return null;
  const points = [], bands = [];
  for (const f of cell.found) {
    if (f.where) bands.push(f);
    else { const v = vivace.value(names(), values(), f.value); if (Number.isFinite(v)) points.push({ x: v, text: f.text, html: f.html }); }
  }
  return { cell, points, bands };
}

function step(span, room) { const s = span / room, p = 10 ** Math.floor(Math.log10(s)); return [1, 2, 5, 10].map(k => k * p).find(k => k >= s) || 10 * p; }

let frame = null;
function draw() {
  if (!state) return;
  const svg = $("svg"), W = svg.clientWidth, H = svg.clientHeight;
  if (!W || !H) return;
  const k = W / view.w, x0 = view.x - view.w / 2, x1 = view.x + view.w / 2, y1 = view.y + H / k / 2, y0 = view.y - H / k / 2;
  const X = x => (x - x0) * k, Y = y => (y1 - y) * k;
  frame = { X, Y, k, x0, x1, y0, y1, W, H };
  const s = step(view.w, W / 64), out = [];
  const fixed = v => String(Math.round(v * 1e6) / 1e6).replace("-", "\u2212");
  for (let i = Math.ceil(x0 / s); i * s <= x1; i++) out.push(`<path d="M${X(i * s).toFixed(1)} 0V${H}" stroke="var(--grid)"/>`);
  for (let i = Math.ceil(y0 / s); i * s <= y1; i++) out.push(`<path d="M0 ${Y(i * s).toFixed(1)}H${W}" stroke="var(--grid)"/>`);
  const ax = clamp(X(0), 0, W), ay = clamp(Y(0), 0, H);
  out.push(`<path d="M${ax} 0V${H}M0 ${ay}H${W}" stroke="var(--axis)" stroke-width="1.5"/>`);
  for (let i = Math.ceil(x0 / s); i * s <= x1; i++) { const p = X(i * s); if (i && p > 14 && p < W - 14) out.push(`<text x="${p.toFixed(1)}" y="${clamp(ay + 17, 16, H - 8)}" text-anchor="middle">${fixed(i * s)}</text>`); }
  for (let i = Math.ceil(y0 / s); i * s <= y1; i++) { const p = Y(i * s); if (i && p > 14 && p < H - 14) out.push(ax > 34 ? `<text x="${ax - 7}" y="${(p + 4).toFixed(1)}" text-anchor="end">${fixed(i * s)}</text>` : `<text x="${ax + 7}" y="${(p + 4).toFixed(1)}">${fixed(i * s)}</text>`); }

  const { n, list } = curves(), at_x = [];
  for (const c of list) {
    const got = vivace.curve(names(), values(), c.text, x0, x1), color = `var(--${c.side})`;
    let d = "";
    for (const r of got.runs) for (let i = 0; i < r.length; i += 2) d += (i ? "L" : "M") + X(r[i]).toFixed(2) + " " + clamp(Y(r[i + 1]), -4000, H + 4000).toFixed(2);
    out.push(`<path d="${d}" fill="none" stroke="${color}" stroke-width="2.5" stroke-linejoin="round" stroke-linecap="round"/>`);
    for (let i = 0; i < got.holes.length; i += 2) out.push(`<circle cx="${X(got.holes[i]).toFixed(1)}" cy="${Y(got.holes[i + 1]).toFixed(1)}" r="4.5" fill="var(--field)" stroke="${color}" stroke-width="2"/>`);
    at_x.push(x => vivace.value(names(), [...values(), x], c.text));
  }
  /* A line in a case that holds for some x only is faded elsewhere. */
  const mine = drawn === "open" && state.here ? within.open : within[n] || [], cases = mine.filter(c => c.on_x).map(c => c.condition.text);
  if (cases.length) {
    const e = vivace.bands(names(), values(), cases.map(c => `(${c})`).join(" and "), x0, x1);
    let from = x0;
    for (let i = 0; i <= e.length; i += 2) { const to = i < e.length ? e[i] : x1; if (to > from) out.push(`<rect x="${X(from).toFixed(1)}" y="0" width="${((to - from) * k).toFixed(1)}" height="${H}" fill="var(--field)" opacity=".78"/>`); from = e[i + 1]; }
  }
  /* A solution stands where the two sides meet, or on the axis where only one is drawn. */
  const height = x => {
    if (at_x.length === 1) return at_x[0](x);
    let best = null;
    for (let i = 0; i + 1 < at_x.length; i += 2) { const l = at_x[i](x), r = at_x[i + 1](x), gap = Math.abs(l - r); if (Number.isFinite(gap) && (!best || gap < best.gap)) best = { gap, y: l }; }
    return best && best.gap < 1e-6 * Math.max(1, Math.abs(best.y)) ? best.y : 0;
  };
  const found = solutions(), marks = [], outside = [];
  if (found) {
    for (const b of found.bands) {
      const e = vivace.bands(names(), values(), b.where, x0, x1);
      for (let i = 0; i < e.length; i += 2) {
        let d = "", pen = false;
        for (let j = 0; j <= 160; j++) { const x = e[i] + (e[i + 1] - e[i]) * j / 160, y = height(x + (j === 0 ? 1e-7 : j === 160 ? -1e-7 : 0)); if (!Number.isFinite(y)) { pen = false; continue; } d += (pen ? "L" : "M") + X(x).toFixed(1) + " " + clamp(Y(y), -4000, H + 4000).toFixed(1); pen = true; }
        out.push(`<path d="${d}" fill="none" stroke="var(--ink)" stroke-width="9" stroke-linecap="round" opacity=".28"/>`);
      }
    }
    for (const p of found.points) {
      if (marks.some(m => Math.abs(m.x - p.x) < 1e-9)) continue;
      const y = height(p.x);
      (p.x < x0 || p.x > x1 || y < y0 || y > y1 ? outside : marks).push({ x: p.x, y });
    }
    marks.sort((a, b) => a.x - b.x);
    marks.forEach((m, i) => {
      const px = X(m.x), py = Y(m.y);
      out.push(`<path d="M${px.toFixed(1)} ${py.toFixed(1)}V${ay}" stroke="var(--ink)" stroke-width="1" stroke-dasharray="3 3"/>`);
      out.push(`<circle cx="${px.toFixed(1)}" cy="${py.toFixed(1)}" r="6" fill="var(--ink)" stroke="var(--field)" stroke-width="2"/>`);
      /* above it or below it, clear of the numbers on the axis and of the labels before */
      const free = y => y > 14 && y < H - 6 && Math.abs(y - ay - 17) > 15 && !marks.some((o, j) => j < i && Math.abs(X(o.x) - px) < 84 && Math.abs(o.label - y) < 16);
      m.label = [-14, 26, -32, 44].map(d => py + d).find(free) ?? py - 14;
      out.push(`<text class="mark" x="${clamp(px, 40, W - 44).toFixed(1)}" y="${m.label.toFixed(1)}" text-anchor="middle">${state.x} = ${show(m.x)}</text>`);
    });
  }
  set(svg, out.join(""));
  legend(n, list); here(found, outside, n, mine);
  for (const b of document.querySelectorAll(".line .n")) b.setAttribute("aria-pressed", String(+b.dataset.n === n));
  for (const c of document.querySelectorAll("#answer .cell[data-when]")) c.classList.toggle("at", holds(c.dataset.when));
}

function legend(n, list) {
  const key = [n, drawn, state.here && state.here.n, list.map(c => c.text)].join("|");
  if (legend.key === key) return;
  legend.key = key;
  const box = $("legend"); box.replaceChildren();
  const shown = list.length > 2 ? [["left", "the left sides"], ["right", "the right sides"]] : list.map(c => [c.side, c.html]);
  for (const [side, html] of shown) { const s = set(el("span", "key"), html); s.style.setProperty("--c", `var(--${side})`); box.append(s); }
  const what = el("div", "what");
  const choice = (text, value, on) => { const b = button(text, () => { drawn = value; draw(); }); b.setAttribute("aria-pressed", String(on)); return b; };
  what.append(choice("The question", "question", n === 1));
  if (state.here && state.here.n > 1) what.append(choice("The open line", "open", n === state.here.n));
  if (n !== 1 && !(state.here && n === state.here.n)) what.append(choice(`Line ${n}`, n, true));
  if (what.childNodes.length > 1) box.append(what);
}

function here(found, outside, n, mine) {
  const box = $("here"), bad = state.suppose.filter(s => !holds(s));
  box.replaceChildren();
  const say = html => box.append(set(el("span"), html));
  if (bad.length) box.textContent = `Outside of what is supposed: ${bad.map(plainly).join(", ")}.`;
  else if (!found) box.textContent = state.names.length ? "Not worked out yet for this value." : "Not worked out yet.";
  else {
    const { cell } = found;
    if (cell.when) say(`<span class="if">In the case ${cell.when.html}:</span> `);
    say(cell.found.length ? cell.found.map(f => f.html).join(", ") : `no real ${unknown()}`);
    if (outside.length) {
      box.append(el("span", "if", outside.length === 1 ? ". One lies outside the picture" : `. ${outside.length} lie outside the picture`),
        button("Show", () => { fit(outside); draw(); }));
    }
  }
  const follows = state.events.filter(e => e.is === "line" && e.how === "follows").map(e => e.n), notes = [];
  const other = mine.filter(c => !c.on_x && !holds(c.condition.text)).map(c => c.condition.html);
  if (other.length) notes.push(`This line is about the case ${other.join(" and ")}, and that does not hold now.`);
  if (mine.some(c => c.on_x)) notes.push("The faded part belongs to another case.");
  if (follows.some(f => n >= f)) notes.push("This line came from squaring, so its curves may also meet where the question does not hold. Only the dots are solutions.");
  if (halted) notes.push(`${halted} stops here, since ${state.suppose.map(plainly).join(" and ")} is supposed.`);
  if (!notes.length) notes.push("The dots come from the working. The curves are drawn from rounded values, and prove nothing.");
  set($("proviso"), notes.join(" "));
}
function fit(points) {
  const { W, H } = frame, xs = [view.x - view.w / 2, view.x + view.w / 2, ...points.map(p => p.x)], ys = [0, ...points.map(p => p.y)];
  const x0 = Math.min(...xs), x1 = Math.max(...xs), y0 = Math.min(...ys), y1 = Math.max(...ys);
  view = { x: (x0 + x1) / 2, y: (y0 + y1) / 2, w: Math.max((x1 - x0) * 1.15, (y1 - y0) * 1.3 * W / H, view.w) };
}

/* ---- The sliders ---- */

function sliders() {
  const box = $("sliders"); box.replaceChildren();
  for (const m of state.view.moves) {
    const row = el("div", "slider"), out = el("output"), input = el("input"), right = el("div"), stops = el("div", "stops");
    input.type = "range"; input.id = "move-" + m.name; input.min = m.from; input.max = m.to; input.step = "any";
    input.setAttribute("aria-label", "The value of " + m.name); out.htmlFor = input.id;
    input.oninput = () => {
      let v = +input.value; const near = (m.to - m.from) / 90;
      const stop = (stops.at || []).find(s => Math.abs(s - v) < near);
      move(m.name, stop !== undefined ? stop : Math.round(v * 100) / 100);
    };
    input.onkeydown = e => {
      const by = { ArrowLeft: -1, ArrowDown: -1, ArrowRight: 1, ArrowUp: 1 }[e.key];
      if (!by) return;
      e.preventDefault(); move(m.name, clamp(Math.round((at[m.name] + by * (e.shiftKey ? .5 : .05)) * 100) / 100, m.from, m.to));
    };
    right.append(input, stops); row.append(out, right); box.append(row);
    row.show = () => {
      input.value = at[m.name]; set(out, m.html + " = " + show(at[m.name]));
      const all = new Set();
      for (const c of [...state.conditions, ...state.suppose]) for (const v of vivace.changes(names(), values(), m.name, c, m.from, m.to)) all.add(v);
      stops.at = [...all].sort((a, b) => a - b);
      const key = stops.at.join();
      if (stops.key === key) return;
      stops.key = key; stops.replaceChildren();
      for (const v of stops.at) {
        const b = button(show(v), () => move(m.name, v)), t = (v - m.from) / (m.to - m.from);
        b.style.left = `${t * 100}%`; b.title = `The answer changes at ${m.name} = ${show(v)}`; stops.append(b);
      }
    };
  }
}
/* What is given moves only as far as is supposed. */
let halted = null;
function move(name, v) {
  const old = at[name], was = supposed();
  at[name] = v;
  halted = was && !supposed() ? name : null;
  if (halted) at[name] = old;
  moved(); draw();
}
const unknown = () => state.events[0].x.html;
const plainly = text => text.replace(/>=/g, "\u2265").replace(/<=/g, "\u2264").replace(/!=/g, "\u2260").replace(/-/g, "\u2212");
const moved = () => { for (const r of $("sliders").children) r.show(); };

/* The picture goes along with the case that is open. */
function into_case() {
  moved();
  if (!state.here) return;
  const facts = state.here.facts.map(f => f.text).filter(t => state.conditions.includes(t));
  const fits = () => facts.every(holds) && supposed();
  if (!facts.length || fits()) return;
  for (const r of state.view.moves) {
    /* rather a value inside the case than one at its edge */
    const old = at[r.name], stops = [r.from, ...$("move-" + r.name).nextSibling.at, r.to], near = l => l.sort((a, b) => Math.abs(a - old) - Math.abs(b - old));
    const inside = stops.slice(1).flatMap((v, i) => [Math.round((v + stops[i]) * 5) / 10, (v + stops[i]) / 2]), tries = [...near(inside), ...near([...stops])];
    for (const v of tries) { at[r.name] = v; if (fits()) { moved(); return; } }
    at[r.name] = old;
  }
}

/* ---- Moving about in the plane ---- */

{
  const plane = $("plane"), svg = $("svg"), tip = $("tip");
  let from = null;
  const read = e => {
    const r = svg.getBoundingClientRect(), px = e.clientX - r.left;
    if (!frame || from) { tip.hidden = true; return; }
    const x = frame.x0 + px / frame.k, { list } = curves();
    tip.replaceChildren(el("div", "", `${state.x} = ${show(Math.round(x * 100) / 100)}`));
    for (const c of list.slice(0, 6)) {
      const v = vivace.value(names(), [...values(), Math.round(x * 100) / 100], c.text), row = el("div"), i = el("i");
      i.style.setProperty("--c", `var(--${c.side})`);
      row.append(i, el("b", "", Number.isFinite(v) ? show(Math.round(v * 100) / 100) : "no value"), c.side === "left" ? "left side" : "right side");
      tip.append(row);
    }
    tip.hidden = false;
    const w = tip.offsetWidth; tip.style.left = clamp(px + 14 + w > frame.W ? px - w - 14 : px + 14, 4, frame.W - w - 4) + "px";
    let hair = $("hair");
    if (!hair) { hair = document.createElementNS("http://www.w3.org/2000/svg", "path"); hair.id = "hair"; hair.setAttribute("stroke", "var(--axis)"); hair.setAttribute("stroke-dasharray", "2 3"); svg.append(hair); }
    hair.setAttribute("d", `M${px} 0V${frame.H}`);
  };
  const leave = () => { tip.hidden = true; if ($("hair")) $("hair").remove(); };
  svg.addEventListener("pointerdown", e => { from = { px: e.clientX, py: e.clientY, x: view.x, y: view.y }; svg.setPointerCapture(e.pointerId); leave(); });
  svg.addEventListener("pointermove", e => {
    if (!from) return read(e);
    view.x = from.x - (e.clientX - from.px) / frame.k;
    if (e.pointerType !== "touch") view.y = from.y + (e.clientY - from.py) / frame.k;
    draw();
  });
  for (const t of ["pointerup", "pointercancel"]) svg.addEventListener(t, () => { from = null; });
  svg.addEventListener("pointerleave", leave);
  const by = f => () => { view.w = clamp(view.w * f, 1e-3, 1e5); draw(); };
  $("zoom-in").onclick = by(1 / 1.5); $("zoom-out").onclick = by(1.5); $("zoom-back").onclick = () => { home(); draw(); };
  const watch = new ResizeObserver(() => requestAnimationFrame(() => { draw(); fits(); })); watch.observe(plane);
}

/* ---- The rest of the controls ---- */

const listed = [];
problems.forEach(text => {
  for (const [i, m] of [...text.matchAll(/^problem:\s*(.*)$/gm)].entries()) listed.push({ text, number: i + 1, title: m[1].trim() });
});
listed.forEach((p, i) => { p.index = i; const o = el("option", "", p.title); o.value = i; $("problem").append(o); });
{ const o = el("option", "", "Your own question"); o.value = "own"; o.hidden = true; $("problem").append(o); }
$("problem").onchange = e => { own(false); open(listed[+e.target.value]); };

function own(on) { $("own").hidden = !on; $("own-open").setAttribute("aria-expanded", String(on)); if (on) $("own-where").focus(); }
$("own-open").onclick = () => own($("own").hidden);
$("own-close").onclick = () => own(false);
/* A whole file loses its line ends in a field of one line, so they are kept as they are put in. */
let whole = null;
$("own-where").addEventListener("paste", e => { const t = (e.clipboardData || { getData: () => "" }).getData("text"); if (/^find:/m.test(t)) { e.preventDefault(); whole = t; $("own-where").value = "(a whole file)"; } });
$("own-where").addEventListener("input", () => { whole = null; });
/* The button and not the form: a page shown inside another may not be allowed to send a form. Enter
   in a field presses the button too. */
$("own-start").onclick = async e => {
  e.preventDefault();
  const why = $("own-why"); why.hidden = true;
  let text = whole;
  if (!text) {
    if (!$("own-where").value.trim()) { why.textContent = "Write an equation first."; why.hidden = false; return; }
    const q = await engine("question", $("own-x").value.trim() || "x", $("own-where").value, $("own-suppose").value);
    if (q.came !== "done") { set(why, q.why + "."); why.hidden = false; return; }
    text = q.text;
  }
  const came = await open({ text, number: 1 });
  if (came.came !== "done") { set(why, (came.why || "This cannot be read") + "."); why.hidden = false; return; }
  own(false);
};
$("do").onclick = async e => {
  e.preventDefault();
  const field = $("operation"), text = field.value.trim();
  if (!text) return;
  const came = text === "undo" ? await act("undo") : await perform(text);
  if (came && came.came !== "refused") field.value = "";
  field.focus({ preventScroll: true });
};
$("undo").onclick = () => act("undo");
$("again").onclick = () => act("back", 1);
$("copy").onclick = async () => {
  let ok = true;
  try { await navigator.clipboard.writeText(state.text); } catch (_) {
    const t = el("textarea"); t.value = state.text; document.body.append(t); t.select();
    try { ok = document.execCommand("copy"); } catch (_) { ok = false; } t.remove();
  }
  $("copied").textContent = ok ? "Copied" : "Copying is not allowed here"; setTimeout(() => { $("copied").textContent = ""; }, 3000);
};
/* Some browsers leave a gap after a root. It is measured, and taken away. */
{
  const m = set(el("span"), "<math><msqrt><mrow><mn>1</mn></mrow></msqrt></math>"); m.style.cssText = "position:absolute;visibility:hidden;font-size:100px";
  document.body.append(m);
  document.fonts.load("20px 'STIX Two Math'").finally(() => {
    const root = m.querySelector("msqrt"), size = parseFloat(getComputedStyle(root).fontSize), gap = (root.getBoundingClientRect().right - root.firstElementChild.getBoundingClientRect().right) / size;
    if (gap > .1) document.documentElement.style.setProperty("--after-root", `${(.04 - gap).toFixed(3)}em`);
    m.remove();
  });
}
$("help-text").textContent = vivace.help();

(async () => {
  let kept = null;
  try { kept = JSON.parse(localStorage.getItem("vivace-mathematics")); } catch (_) {}
  if (kept && kept.source) {
    const same = listed.find(p => p.text === kept.source.text && p.number === kept.source.number);
    try { if ((await open(same || { ...kept.source, index: undefined }, kept.operations)).came !== "refused") return; } catch (_) {}
  }
  await open(listed[0], ["split on a = 0", "solve", "complete the square"]);
})();
}
