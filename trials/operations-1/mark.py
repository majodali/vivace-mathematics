"""Marks an answer against its problem, for every real a and x at once, with Z3.

An answer is written as the tool prints it: `when CONDITION: x = ..., x = ...` in lines, or
`every x where ...`, or `none`. It is right when the question and the answer hold for the same
pairs (a, x), and every solution named has a value where its case holds. Where Z3 cannot settle
all a at once, it is asked at many values of a, the special ones included, and that is said.

    python mark.py            tries the marker on right and wrong answers
"""
import re, sys
from fractions import Fraction
from z3 import *

QUESTIONS = {
    1: "x/(x - a) + a/(x + a) = 1",
    2: "a/(x - 2) = x + 2",
    3: "sqrt(2x + a) = x - 1",
    4: "1/(x - 1) + 1/(x - a) = 2",
    5: "x^4 - (a + 1) x^2 + a = 0",
    6: "(x - a) sqrt(1 - x^2) = 0",
    7: "sqrt(x + a) - sqrt(x) = 1",
    8: "sqrt(4x^2 - 4a x + a^2) = a - 2x",
}
VALUES = [Fraction(v) for v in "0 1 -1 2 -2 3 -3 4 -4 -5 1/2 -1/2 3/2 7/3 -9 10 -25 5/4 -5/2 -7/2 -9/4 8/9".split()]
X, A = Real("x"), Real("a")

class Reader:
    """Values with what they need, kept in self.owed and self.roots."""
    def __init__(self, text):
        self.t = re.findall(r"sqrt|\d+|[xa]|!=|<=|>=|[-+*/^()=<>]", text)
        assert "".join(self.t) == re.sub(r"\s", "", text), text
        self.i, self.owed, self.roots = 0, [], []
    def peek(self): return self.t[self.i] if self.i < len(self.t) else None
    def next(self): self.i += 1; return self.t[self.i - 1]
    def sum(self):
        s = -1 if self.peek() == "-" and self.next() else 1
        v = s * self.product()
        while self.peek() in ("+", "-"):
            v = v + self.product() if self.next() == "+" else v - self.product()
        return v
    def product(self):
        v = self.power()
        while True:
            if self.peek() == "*": self.next(); v = v * self.power()
            elif self.peek() == "/":
                self.next(); d = self.power(); self.owed.append(d != 0); v = v / d
            elif self.peek() in ("x", "a", "(", "sqrt"): v = v * self.power()
            else: return v
    def power(self):
        v = self.atom()
        if self.peek() == "^":
            self.next(); n = int(self.next()); w = v
            for _ in range(n - 1): w = w * v
            return w
        return v
    def atom(self):
        t = self.next()
        if t == "x": return X
        if t == "a": return A
        if t.isdigit(): return RealVal(t)
        if t == "-": return -self.power()
        if t == "sqrt":
            assert self.next() == "("; u = self.sum(); assert self.next() == ")"
            r = FreshReal("r")                       # the root, or 0 where there is none
            self.owed.append(u >= 0)
            self.roots.append(And(r >= 0, r * r == If(u >= 0, u, 0)))
            return r
        assert t == "(", t
        v = self.sum(); assert self.next() == ")"; return v
    def comparison(self):
        l = self.sum(); o = self.next(); r = self.sum(); assert self.peek() is None
        return {"=": l == r, "!=": l != r, "<": l < r, "<=": l <= r, ">": l > r, ">=": l >= r}[o]

def statement(text):
    """What holds, what each part needs, and what fixes the roots. `and` only."""
    says, owed, roots = [], [], []
    for part in text.split(" and "):
        r = Reader(part); says.append(r.comparison()); owed += r.owed; roots += r.roots
    return And(*says), And(*owed), roots

def answer(text):
    """[(condition, [solutions or `every`])]"""
    cells, case = [], None
    for line in text.strip().splitlines():
        line = line.strip()
        m = re.match(r"when (.*?):(.*)$", line)
        if m: case = [m[1], []]; cells.append(case); line = m[2].strip()
        elif case is None: case = [None, []]; cells.append(case)
        for part in filter(None, (p.strip() for p in line.split(","))):
            if part != "none": case[1].append(part)
    return cells

def mark(n, text):
    q, need, roots = statement(QUESTIONS[n])
    question = And(q, need)
    holds, valueless = [], []
    for case, found in answer(text):
        c = BoolVal(True)
        if case:
            says, owed, r = statement(case); roots += r; c = And(says, owed)
        for f in found:
            m = re.match(r"every real x(?: where (.*))?$", f)
            if m:
                if m[1]: s, o, r = statement(m[1]); roots += r; holds.append(And(c, s, o))
                else: holds.append(c)
            else:
                s, o, r = statement(f); roots += r; holds.append(And(c, s, o)); valueless.append(And(c, Not(o)))
    differs = Or(Xor(question, Or(*holds)), *valueless)
    def ask(extra):
        s = Solver(); s.set("timeout", 8000); s.add(*roots, *extra, differs)
        r = s.check()
        return r, (s.model() if r == sat else None)
    r, m = ask([])
    if r == unsat: return "right", "for every a"
    if r == sat: return "WRONG", f"a = {m[A]}, x = {m[X]}"
    open_ = 0
    for v in VALUES:
        r, m = ask([A == RealVal(str(v))])
        if r == sat: return "WRONG", f"a = {v}, x = {m[X]}"
        open_ += r == unknown
    return "right" if not open_ else "NOT SETTLED", f"at {len(VALUES) - open_} of {len(VALUES)} values of a"

if __name__ == "__main__":
    right = {
        1: "when a = 0: every real x where x != 0\nwhen a != 0: x = 0",
        2: "when a < -4: none\nwhen a = 0: x = -2\nwhen a >= -4 and a != 0: x = sqrt(a + 4), x = -sqrt(a + 4)",
        3: "when a < -3: none\nwhen a >= -3 and a <= -2: x = 2 + sqrt(a + 3), x = 2 - sqrt(a + 3)\nwhen a > -2: x = 2 + sqrt(a + 3)",
        4: "when a = 1: x = 2\nwhen a != 1: x = (a + 2 + sqrt(a^2 - 2a + 2))/2, x = (a + 2 - sqrt(a^2 - 2a + 2))/2",
        5: "when a < 0: x = 1, x = -1\nwhen a >= 0: x = 1, x = -1, x = sqrt(a), x = -sqrt(a)",
        6: "when a^2 <= 1: x = a, x = 1, x = -1\nwhen a^2 > 1: x = 1, x = -1",
        7: "when a >= 1: x = (a - 1)^2/4\nwhen a < 1: none",
        8: "every real x where x <= a/2",
    }
    wrong = {
        1: "x = 0", 2: "when a < -4: none\nwhen a >= -4: x = sqrt(a + 4), x = -sqrt(a + 4)",
        3: "when a >= -3: x = 2 + sqrt(a + 3)", 4: "x = (a + 2 + sqrt(a^2 - 2a + 2))/2, x = (a + 2 - sqrt(a^2 - 2a + 2))/2",
        5: "when a >= 0: x = 1, x = -1, x = sqrt(a), x = -sqrt(a)", 6: "x = a, x = 1, x = -1",
        7: "x = (a - 1)^2/4", 8: "every real x",
    }
    for n in QUESTIONS:
        r, w = mark(n, right[n]), mark(n, wrong[n])
        print(n, "ok" if r[0] == "right" and w[0] == "WRONG" else "THE MARKER FAILS", "|", *r, "|", *w)
