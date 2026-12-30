# Notes on the eight problems in the plain form

Answers were checked with SymPy for problems 1, 3, 7 and 8. Only bracket balance was checked for the files (no program checks the form).

1. Hard: the owed reasons. The roots need a^2 - 1 not 0, and sqrt needs 2(a + 1) at least 0. Both are written as conjuncts of the case statement, since the form takes a reason only from `and`, `suppose` or the case. The a = 1 value -1/4 needs 4 not 0, which no listed route gives, so I added `(not (equal (real 4) (real 0)))` as a conjunct. Unclear: whether a numeral's non-zeroness needs a reason at all. The form has no written "false", so the working uses `(not true)` for it, which is unclear in the reference.

2. Hard: the problem gives no type for the elements of the sets. I took Integer, so the statement says "for all sets of Integers". "Always" over all types cannot be written; the counterexample at Integer does refute the general claim. The `try ... fails` line puts the values into the whole statement, not only its body. Unclear: whether `true` is a bare word or `(true)`; I used bare.

3. Two answers, 14/5 and 10. The split is on whether O is the midpoint of BC, which the problem does not state; it follows from the data. The case with O not the midpoint needs 5 not 0 for the divide (conjunct added). The vector argument (A.B = 7, A.C = -7, then B.C) needs 2D vectors, which the form has no words for, so it sits in by-text lines and the claim "complete" rests on that. Unclear: whether `(so ...)` may carry a statement with `or` over squares; I used it.

4. Clean except for the answer: the form takes several solutions in one `answer`, and I used a list of `when` cases. Unclear: whether `answer` may hold several solutions directly. The identity x^2 - 2ax = x(1 - 2a) - x(1 - x) is the working's key step; the cases of 2a against 1 cover all a.

5. Hard: "say how to construct" is not expressible. `pick` gives existence only, and the existence of an intersection point (the owed reason for `pick`) is not something the case or a suppose gives, so it is only in a `may-add` line written in words. The answer is the intersection of two circles, written as sets. Also `none` for the case with no point.

6. Hard: the form has no way to name a particular point, so the counterexample (isosceles triangle, P the midpoint of BC) cannot be written as a for-instance. The answer "no" is therefore `proposed`, and the working is in words. Also: the bisector condition includes P = A, which is on the circle, so the disjunct does not change the answer. The reading "always" is over all triangles, so the decide quantifies over A, B, C, P.

7. Reading choice: "cut into two pieces" taken as both pieces of positive length. Then no largest value exists, and the answer is `none`; the supremum 2500/pi is not attained. If a zero-length piece is allowed, the answer would be x = 100. The owed 4 pi and 16 are non-zero numerals (no route in the table); they are inside a `let` map and I have no conjunct for them. Unclear: how a `none` answer states "the supremum is not attained".

8. Hard: the curve y = x^3 needs coordinates, and a Point has none. I used Real functions f and g and the explicit equations for touching (equal values and equal slopes), not `touches`, since the reference does not say what `touches` means. Vertical lines are excluded: they are not tangent to a graph. The point (2, 8) is written as the value of the line at x = 2. The answer lists two solutions.

General points for the reference:
- `start` and `same` take a statement in most lines; `equals` takes an expression.
- A nonzero numeral (2, 4, 5, 16) and pi owe a reason no table row covers. I added it as an `and` conjunct wherever it was divided by.
- `add` was written with two arguments throughout, to be safe; `multiply` with three where needed.
- The claims: I used `proved` only where the working is checkable by hand; p6 is `proposed` (no witness); p3, p4 and p5 rely on by-text geometry and are marked `complete` or `covering` as proved on that basis.
