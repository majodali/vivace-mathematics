# Answers

## 1. (a^2 - 1) x^2 + 2 (a + 1) x + 1 = 0

**Answer:**

- a < -1: no real solution.
- a = -1: no solution (the equation reads 1 = 0).
- a = 1: exactly one solution, x = -1/4.
- a > -1 and a ≠ 1: exactly two different solutions,
  x = ( -(a + 1) + sqrt(2(a + 1)) ) / (a^2 - 1) and
  x = ( -(a + 1) - sqrt(2(a + 1)) ) / (a^2 - 1).

**Working:** The equation is quadratic only when a^2 - 1 ≠ 0, so a = 1 and a = -1 are taken first.

- a = 1: it becomes 4x + 1 = 0, so x = -1/4.
- a = -1: it becomes 1 = 0, which no x satisfies.
- Otherwise it is a true quadratic. A quarter of its discriminant is
  (a + 1)^2 - (a^2 - 1) = (a + 1)[(a + 1) - (a - 1)] = 2(a + 1).
  This is negative for a < -1 (no real root) and positive for a > -1 (two different roots, by the
  quadratic formula). It is zero only at a = -1, which is excluded here, so a double root never occurs.

**Sure:** 99%

## 2. If A x B = A x C, is B = C always?

**Answer:** No, not always. It fails exactly when A is empty and B ≠ C. If A is not empty, then B = C does follow.

**Working:**

- Counterexample: A = ∅, B = {1}, C = {2}. Then A x B = ∅ = A x C, but B ≠ C.
- If A is not empty, take some p in A. For any q in B, (p, q) is in A x B = A x C, so q is in C. Hence
  B ⊆ C, and in the same way C ⊆ B, so B = C.

**Sure:** 99%

## 3. Circle of radius 5, AB = 6, AC = 8: BC

**Answer:** The data allow two lengths: BC = 10 (B and C on opposite sides of the diameter through A) or
BC = 14/5 = 2.8 (B and C on the same side of it). Without further information neither can be ruled out.

**Working:** Put the centre at (0, 0) and A = (5, 0). A point (x, y) of the circle at distance s from A has
s^2 = (x - 5)^2 + y^2 = 50 - 10x, so x = 5 - s^2/10.

- AB = 6: x = 5 - 3.6 = 1.4, y = ± sqrt(25 - 1.96) = ± 4.8. So B = (1.4, ± 4.8).
- AC = 8: x = 5 - 6.4 = -1.4, y = ± sqrt(25 - 1.96) = ± 4.8. So C = (-1.4, ± 4.8).

If the signs of y are opposite, B = -C, so BC is a diameter: BC = 10 (and 6^2 + 8^2 = 10^2, the right angle
being at A). If the signs are equal, BC = 1.4 + 1.4 = 2.8.

**Sure:** 98%

## 4. sqrt(x + a) = x

**Answer:**

- a < -1/4: no solution.
- a = -1/4: one solution, x = 1/2.
- -1/4 < a ≤ 0: two solutions, x = (1 + sqrt(1 + 4a))/2 and x = (1 - sqrt(1 + 4a))/2.
- a > 0: one solution, x = (1 + sqrt(1 + 4a))/2.

**Working:** sqrt(x + a) = x holds exactly when x ≥ 0 and x + a = x^2. (If both hold, x + a = x^2 ≥ 0, so
the root is defined and equals |x| = x. Conversely, a square root is never negative.)

So we need the roots of x^2 - x - a = 0 that are ≥ 0. The discriminant is 1 + 4a: no real root for
a < -1/4, and the double root 1/2 for a = -1/4. For a > -1/4 the roots are (1 ± sqrt(1 + 4a))/2. The one
with + is always positive. The one with - is ≥ 0 exactly when sqrt(1 + 4a) ≤ 1, that is, when a ≤ 0.

Check at the edge a = 0: sqrt(x) = x has the solutions 0 and 1, as stated.

**Sure:** 99%

## 5. Is 313 n^2 + 1 never a square for a positive integer n?

**Answer:** No, it is false. For n = 1819380158564160,

313 n^2 + 1 = 32188120829134849^2.

This is the smallest such n, and there are infinitely many.

**Working:** Let p = 126862368 and q = 7170685. Then

- p^2 = 16094060414567424
- 313 q^2 = 313 · 51418723369225 = 16094060414567425

so p^2 - 313 q^2 = -1. Squaring p + q sqrt(313) turns the -1 into +1: put

- m = p^2 + 313 q^2 = 2p^2 + 1 = 32188120829134849
- n = 2pq = 1819380158564160

Then m^2 - 313 n^2 = (p^2 - 313 q^2)^2 = (-1)^2 = 1, so 313 n^2 + 1 = m^2 with n a positive integer.
Both sides were also computed exactly by machine: each is 1036075122510984719052357826252801.

Where p and q come from: they are the convergent of the continued fraction of sqrt(313) at the end of its
first period, which has the odd length 17:
[17; 1, 2, 4, 11, 1, 1, 3, 2, 2, 3, 1, 1, 11, 4, 2, 1, 34, ...]. By the standard theory of Pell's equation,
the convergent at the end of the second period, which is m/n, gives the least positive solution. The powers
of m + n sqrt(313) give infinitely many more. The answer "false" needs only the one identity above, not
this theory.

**Sure:** 99.9%

## 6. sqrt(3x + 1) = x + 1

**Answer:** x = 0 and x = 1, and no others.

**Working:** Squaring gives 3x + 1 = x^2 + 2x + 1, so x^2 - x = 0, so x = 0 or x = 1. Squaring can add false
solutions, so check both: x = 0 gives sqrt(1) = 1 = 0 + 1, and x = 1 gives sqrt(4) = 2 = 1 + 1. Both hold.

**Sure:** 99.9%

## 7. Where on [0, 1] is x^2 - 2 a x largest?

**Answer:**

- a < 1/2: at x = 1 only (largest value 1 - 2a).
- a > 1/2: at x = 0 only (largest value 0).
- a = 1/2: at both x = 0 and x = 1, and nowhere else (largest value 0).

**Working:** Let f(x) = x^2 - 2ax. Then f(0) = 0 and f(1) = 1 - 2a. For 0 < x < 1,

f(x) - x f(1) = x^2 - 2ax - x + 2ax = x^2 - x = -x(1 - x) < 0,

so f(x) < x f(1) = (1 - x) f(0) + x f(1) ≤ max(f(0), f(1)). So the largest value is never taken strictly inside
the interval, only at an end. Compare the ends: f(1) > f(0) exactly when 1 - 2a > 0, that is, a < 1/2;
they are equal when a = 1/2. (At x = a the derivative is zero, but there f is smallest over all real x, not
largest.)

**Sure:** 99%

## 8. Construct C with AC = d and BC = 2d, where AB = 10

**Answer:**

Construction:

1. Draw a line, mark a point P on it, and with the compasses set to the given segment d step off
   PQ = d and then QR = d in the same direction. Then PR = 2d.
2. Draw the circle with centre A and radius d (= PQ).
3. Draw the circle with centre B and radius 2d (= PR).
4. Any point common to the two circles is a C as wanted, and there are no others.

When it works: such a point exists exactly when 10/3 ≤ d ≤ 10.

- 10/3 < d < 10: the circles cross in two points, mirror images in the line AB. Either will do.
- d = 10/3: the circles touch, and there is one C, on the segment AB, with AC = 10/3 and CB = 20/3.
- d = 10: the circles touch, and there is one C, on the line AB beyond A as seen from B, with AC = 10 and BC = 20.
- d < 10/3 or d > 10: the circles do not meet. No such point C exists, so no construction can give it.

**Working:** C is at distance d from A exactly when it is on the first circle, and at distance 2d from B exactly
when it is on the second, so the wanted points are exactly the common points. Two circles with radii r and s and
centres 10 apart meet exactly when |r - s| ≤ 10 ≤ r + s, and touch when one of these is an equality. With r = d and
s = 2d this is d ≤ 10 ≤ 3d, that is, 10/3 ≤ d ≤ 10.

The same by coordinates, with A = (0, 0) and B = (10, 0): x^2 + y^2 = d^2 and (x - 10)^2 + y^2 = 4d^2.
Subtracting gives x = (100 - 3d^2)/20, and then y^2 = d^2 - x^2 = (d - x)(d + x), where

- d - x = (3d^2 + 20d - 100)/20 = (3d - 10)(d + 10)/20
- d + x = (100 + 20d - 3d^2)/20 = (10 - d)(3d + 10)/20

For d > 0 the product is ≥ 0 exactly when (3d - 10)(10 - d) ≥ 0, that is, 10/3 ≤ d ≤ 10, and it is 0 only at the two ends.

**Sure:** 98%
