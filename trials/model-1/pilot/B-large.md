# Answers

## 1. x + a y = 1, a x + y = a^2

**Answer:**
- If a ≠ 1 and a ≠ −1: exactly one solution, x = (a² + a + 1)/(a + 1), y = −a/(a + 1).
- If a = 1: infinitely many solutions, all pairs (x, y) = (t, 1 − t) with t any real number.
- If a = −1: no solution.

**Working:**
Subtract a times the second equation from the first: (1 − a²) x = 1 − a³.
Subtract a times the first from the second: (1 − a²) y = a² − a.

If a² ≠ 1, divide by 1 − a² = (1 − a)(1 + a):
- x = (1 − a)(1 + a + a²) / ((1 − a)(1 + a)) = (a² + a + 1)/(a + 1)
- y = −a(1 − a) / ((1 − a)(1 + a)) = −a/(a + 1)

Check: x + a y = (a² + a + 1 − a²)/(a + 1) = 1, and
a x + y = (a³ + a² + a − a)/(a + 1) = a²(a + 1)/(a + 1) = a².

If a = 1, both equations are x + y = 1, so the solutions are the whole line x + y = 1.
If a = −1, the equations are x − y = 1 and −x + y = 1. Adding them gives 0 = 2, so there is no solution.

**Sure:** 99%

## 2. Is P always on the circle through A, B and C?

**Answer:** No, not always. It is true whenever AB ≠ AC, but it fails when AB = AC: then the
two lines are the same line, P can be any point of it, and only two points of that line are on the circle.

**Working:**
*Counterexample.* A = (0, 1), B = (−1, 0), C = (1, 0). The circle through them is x² + y² = 1.
Here AB = AC, and the bisector of the angle at A and the perpendicular bisector of BC are both the line x = 0.
P = (0, 0) is on both, but it is the centre of the circle, not a point on it.

*When AB ≠ AC it is true.* Let M be the midpoint of the arc BC that does not contain A. Then MB = MC, so
M is on the perpendicular bisector of BC. Equal arcs BM and MC give equal angles BAM and MAC, so M is also on
the bisector of the angle at A. Since AB ≠ AC, A is on the angle bisector but not on the perpendicular
bisector, so the two lines are different and meet in at most one point. That point is M, so P = M, which is on the circle.

*When AB = AC* the common line passes through the centre of the circle and meets the circle only at A and at the
point opposite A. Every other point of the line is a P that is not on the circle.

(The bisector is taken as the usual, internal one.)

**Sure:** 97%

## 3. 1/(x − a) + 1/(x + a) = 1

**Answer:**
- If a ≠ 0: two solutions, x = 1 + √(1 + a²) and x = 1 − √(1 + a²).
- If a = 0: one solution, x = 2.

**Working:**
The equation needs x ≠ a and x ≠ −a. For such x, multiply by (x − a)(x + a), which is not zero:

2x = x² − a², that is x² − 2x − a² = 0, so x = 1 ± √(1 + a²).

The number under the root is at least 1, so these are always two different real numbers.

Check the excluded values. Putting x = a in x² − 2x − a² gives −2a, and x = −a gives 2a. Either is zero only
when a = 0. So for a ≠ 0 both roots are allowed. For a = 0 the roots are 2 and 0, and 0 is excluded.
The equation is then 2/x = 1, whose only solution is x = 2.

**Sure:** 99%

## 4. Wire of 100 cm, circle and square, largest total area

**Answer:** Do not really cut it: use the whole 100 cm for the circle and nothing for the square. The area is then
2500/π ≈ 795.8 cm², which is the largest possible.
If both pieces must have a length greater than 0, there is no best cut: the total gets as close to 2500/π cm² as
we like as the circle's piece approaches 100 cm, but never reaches it.

**Working:**
Let the circle's piece be L cm, 0 ≤ L ≤ 100. The radius is L/(2π) and the side of the square is (100 − L)/4, so

S(L) = L²/(4π) + (100 − L)²/16.

This is a quadratic in L whose L² coefficient, 1/(4π) + 1/16, is positive. Its graph opens upwards, so on
the interval from 0 to 100 the largest value is at an end:
- S(0) = 10000/16 = 625 (all square)
- S(100) = 10000/(4π) = 2500/π ≈ 795.8 (all circle)

So the maximum is at L = 100, and S(L) < 2500/π for every L with 0 ≤ L < 100.

The point where S′(L) = 0, L = 100π/(π + 4) ≈ 44.0 cm, gives the smallest total area
(2500/(π + 4) ≈ 350 cm²), not the largest.

**Sure:** 95%

## 5. x² − 2 a x + a + 2 = 0 with two different real solutions, both greater than 1

**Answer:** Exactly for 2 < a < 3.

**Working:**
Let f(x) = x² − 2ax + a + 2, an upward parabola with axis x = a. It has two different real roots, both
greater than 1, exactly when all three of these hold:
- Discriminant positive: a² − a − 2 = (a − 2)(a + 1) > 0, so a < −1 or a > 2.
- Axis to the right of 1: a > 1.
- f(1) > 0: 1 − 2a + a + 2 = 3 − a > 0, so a < 3.

These are needed: the average of the roots is a, and f(1) = (1 − r)(1 − s) for roots r, s. They are enough:
f(1) > 0 puts both roots on the same side of 1, and since their average is greater than 1 that side is the right.

Together: 2 < a < 3.

At the ends: a = 2 gives the double root 2, and a = 3 gives the roots 1 and 5, so neither end is included.

**Sure:** 99%

## 6. A ∪ C = B ∪ C and A ∩ C = B ∩ C. Is A = B always?

**Answer:** Yes, A = B always.

**Working:**
Let x be in A. There are two cases.
- x is in C. Then x is in A ∩ C = B ∩ C, so x is in B.
- x is not in C. Then x is in A ∪ C = B ∪ C, and as x is not in C, x is in B.

So every element of A is in B. The conditions are unchanged when A and B are swapped, so the same argument
shows that every element of B is in A. Hence A = B.

**Sure:** 99%

## 7. Lines through (2, 8) tangent to y = x³

**Answer:** There are two:
- y = 12x − 16, which touches the curve at (2, 8) itself.
- y = 3x + 2, which touches the curve at (−1, −1).

**Working:**
The tangent at (t, t³) has slope 3t², so it is y = 3t²x − 2t³. (No tangent to this curve is vertical, so
every tangent line has this form.) It passes through (2, 8) when

8 = 6t² − 2t³, that is t³ − 3t² + 4 = 0, that is (t − 2)²(t + 1) = 0.

So t = 2 or t = −1.
- t = 2: y = 12x − 16. Check: 12·2 − 16 = 8, and x³ − 12x + 16 = (x − 2)²(x + 4), a double root at 2.
- t = −1: y = 3x + 2. Check: 3·2 + 2 = 8, and x³ − 3x − 2 = (x + 1)²(x − 2), a double root at −1.

The second line touches the curve at (−1, −1) and crosses it at (2, 8).

**Sure:** 98%

## 8. x |x − 2| = a

**Answer:**
- a < 0: one solution, x = 1 − √(1 − a).
- a = 0: two solutions, x = 0 and x = 2.
- 0 < a < 1: three solutions, x = 1 − √(1 − a), x = 1 + √(1 − a) and x = 1 + √(1 + a).
- a = 1: two solutions, x = 1 and x = 1 + √2.
- a > 1: one solution, x = 1 + √(1 + a).

**Working:**
*Case x ≥ 2.* The equation is x² − 2x − a = 0, that is (x − 1)² = 1 + a. As x − 1 ≥ 1, the only possible root is
x = 1 + √(1 + a), and it is at least 2 exactly when 1 + a ≥ 1, that is a ≥ 0.

*Case x < 2.* The equation is x(2 − x) = a, that is (x − 1)² = 1 − a. This needs a ≤ 1.
- x = 1 − √(1 − a) is at most 1, so it is always allowed when a ≤ 1.
- x = 1 + √(1 − a) is less than 2 exactly when 1 − a < 1, that is a > 0. So it is allowed when 0 < a ≤ 1.
- The two are the same number (x = 1) when a = 1.

Collecting these:

| a | 1 − √(1 − a) | 1 + √(1 − a) | 1 + √(1 + a) |
|---|---|---|---|
| a < 0 | yes | no | no |
| a = 0 | 0 | no | 2 |
| 0 < a < 1 | yes | yes | yes |
| a = 1 | 1 | 1 (same) | 1 + √2 |
| a > 1 | no | no | yes |

This agrees with the graph of x|x − 2|: it rises to 1 at x = 1, falls to 0 at x = 2, then rises without limit.

**Sure:** 99%
