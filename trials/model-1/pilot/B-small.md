# Answers

## Problem 1

Answer: If a is not 1 or -1, the unique solution is x = (a^2 + a + 1)/(a + 1), y = -a/(a + 1). If a = 1, there are infinitely many solutions: x = t, y = 1 - t for any real t. If a = -1, there is no solution.

Working: The determinant is 1 - a^2. Cramer's rule gives x = (1 - a^3)/(1 - a^2) = (a^2 + a + 1)/(a + 1) and y = (a^2 - a)/(1 - a^2) = -a/(a + 1) when a^2 != 1. Check: x + a y = (a^2 + a + 1 - a^2)/(a + 1) = 1, and a x + y = (a^3 + a^2 + a - a)/(a + 1) = a^2. When a = 1 both equations become x + y = 1, so they are the same line. When a = -1 the equations are x - y = 1 and -x + y = 1, i.e. x - y = -1, which contradicts x - y = 1. SymPy agrees for a symbolic a and for a = 2 (x = 7/3, y = -2/3).

Sure: 97%

## Problem 2

Answer: Yes, provided AB != AC. Then P is always on the circumcircle of ABC: it is the midpoint of arc BC not containing A. If AB = AC, the two lines coincide, so P can be any point on that line and it is not always on the circle, so the answer is no in that case.

Working: The internal bisector of angle A meets the circumcircle again at the midpoint M of arc BC not containing A. M is equidistant from B and C, so it lies on the perpendicular bisector of BC. Hence M lies on both lines. Two distinct lines meet in at most one point, so when they are distinct, P = M, which lies on the circle. When AB = AC, the bisector of angle A is the perpendicular bisector of BC, so the two conditions define the whole line and P is not determined.

Sure: 90%

## Problem 3

Answer: If a != 0, the solutions are x = 1 + sqrt(1 + a^2) and x = 1 - sqrt(1 + a^2). If a = 0, the only solution is x = 2.

Working: With x != a and x != -a, multiply by (x - a)(x + a) to get (x + a) + (x - a) = x^2 - a^2, so x^2 - 2x - a^2 = 0 and x = 1 +/- sqrt(1 + a^2). Each root is excluded only if it equals a or -a. Substituting x = a or x = -a into the quadratic gives 2a = 0 or -2a = 0, so a = 0 is the only case where a root must be discarded. For a = 0 the equation is 2/x = 1 with x != 0, so x = 2 (the root x = 0 is discarded). Check with a = 1: x = 1 + sqrt(2) gives 1/sqrt(2) + 1/(2 + sqrt(2)) = 1. SymPy returns 1 +/- sqrt(a^2 + 1) for symbolic a.

Sure: 95%

## Problem 4

Answer: Put all 100 cm into the circle and none into the square. The area is 100^2/(4 pi) = 2500/pi, about 795.8 cm^2. Since the problem says the wire is cut into two pieces, the square piece must be positive, so this is a supremum approached as the square piece shrinks to 0 and not attained.

Working: Let L be the length given to the circle, so 100 - L goes to the square. The total area is A(L) = L^2/(4 pi) + (100 - L)^2/16. This is a sum of two convex quadratics, so A is convex and its maximum on [0, 100] is at an endpoint. A(0) = 10000/16 = 625 (all wire in the square). A(100) = 10000/(4 pi) = 795.77 (all wire in the circle). The square attains the smaller value, so the circle wins. The critical point of A is a minimum, not a maximum. Numerical check: A(50) = 355.19.

Sure: 90%

## Problem 5

Answer: 2 < a < 3.

Working: Let f(x) = x^2 - 2a x + a + 2. Two different real roots need a discriminant above 0: 4a^2 - 4(a + 2) > 0, i.e. (a - 2)(a + 1) > 0, so a < -1 or a > 2. Both roots greater than 1 needs the axis x = a > 1 and f(1) > 0. f(1) = 1 - 2a + a + 2 = 3 - a > 0 gives a < 3. Combining a > 1, a < 3 and (a < -1 or a > 2) gives 2 < a < 3. Check a = 2.5: the roots are (5 +/- sqrt 7)/2, about 1.177 and 3.823, both greater than 1.

Sure: 97%

## Problem 6

Answer: Yes, A = B always follows.

Working: Take x in A. If x is in C, then x is in A intersect C = B intersect C, so x is in B. If x is not in C, then x is in A, which is contained in A union C = B union C, and since x is not in C, x is in B. So A is contained in B. The same argument with A and B swapped gives B contained in A, so A = B.

Sure: 99%

## Problem 7

Answer: y = 3x + 2 and y = 12x - 16.

Working: The point (2, 8) lies on the curve, since 2^3 = 8. The tangent at t is y = 3t^2 (x - t) + t^3 = 3t^2 x - 2t^3. Requiring it to pass through (2, 8) gives 8 = 6t^2 - 2t^3, i.e. t^3 - 3t^2 + 4 = (t + 1)(t - 2)^2 = 0. So t = -1 or t = 2 (double root). For t = -1 the slope is 3 and the line is y = 3x + 2, which passes through (2, 8). For t = 2 the slope is 12 and the line is y = 12x - 16, which passes through (2, 8) and is tangent at that point itself. There are exactly these two lines.

Sure: 97%

## Problem 8

Answer:
- a < 0: one solution, x = 1 - sqrt(1 - a).
- a = 0: two solutions, x = 0 and x = 2.
- 0 < a < 1: three solutions, x = 1 - sqrt(1 - a), x = 1 + sqrt(1 - a), x = 1 + sqrt(1 + a).
- a = 1: two solutions, x = 1 and x = 1 + sqrt(2).
- a > 1: one solution, x = 1 + sqrt(1 + a).

Working: Split on the sign of x - 2.
- For x >= 2, x(x - 2) = a gives x^2 - 2x - a = 0, so x = 1 +/- sqrt(1 + a). The root 1 - sqrt(1 + a) is at most 1, so it is never >= 2 and is rejected. The root 1 + sqrt(1 + a) is >= 2 exactly when a >= 0.
- For x < 2, x(2 - x) = a gives x^2 - 2x + a = 0, so x = 1 +/- sqrt(1 - a), which needs a <= 1. The root 1 - sqrt(1 - a) is at most 1 < 2, so it is valid for every a <= 1. The root 1 + sqrt(1 - a) is < 2 exactly when a > 0.
Collecting the valid roots by range of a gives the list above. Numerical check: a = -1 gives -0.4142 only; a = 0 gives 0 and 2; a = 0.5 gives 0.2929, 1.7071, 2.2247; a = 1 gives 1 and 2.4142; a = 2 gives 2.7321. Each was verified by substituting back into x|x - 2| = a.

Sure: 93%
