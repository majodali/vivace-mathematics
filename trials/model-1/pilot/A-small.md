# Answers

## 1. (a^2 - 1) x^2 + 2 (a + 1) x + 1 = 0

Answer: Depends on a.
- a < -1: no real solution.
- a = -1: the equation reads 1 = 0, so no solution.
- a = 1: the equation is 4x + 1 = 0, so x = -1/4.
- a > -1 and a != 1: two distinct real solutions,
  x = (-(a+1) +/- sqrt(2(a+1))) / (a^2 - 1).

Working: For a^2 != 1 the quadratic formula applies with reduced discriminant
(a+1)^2 - (a^2 - 1) = (a+1)(a+1 - (a-1)) = 2(a+1). This is positive when a > -1, zero when a = -1,
negative when a < -1. So the roots are x = (-(a+1) +/- sqrt(2(a+1))) / (a^2 - 1) for a > -1, a != +/-1.
Checked: a = 0 gives x = 1 +/- sqrt 2 (roots of -x^2 + 2x + 1 = 0); a = 2 and a = 3 agree with SymPy.
The two roots are distinct whenever a > -1 (since a + 1 > 0). SymPy's general solution matches.

Sure: 92%

## 2. A x B = A x C implies B = C?

Answer: No. It holds only when A is nonempty. If A is empty, A x B = A x C = the empty set for all B, C.
Counterexample: A = empty set, B = {1}, C = {2}.

Working: If A is nonempty, pick p in A. For any q in B, (p, q) is in A x C, so q is in C; hence B is a subset of C.
Symmetrically C is a subset of B, so B = C. The only failing case is A empty.

Sure: 95%

## 3. Circle of radius 5, AB = 6, AC = 8, find BC

Answer: BC = 14/5 or BC = 10. Both occur, depending on the position of B and C on the circle relative to A.
(BC = 10 exactly when BC is a diameter, i.e. B and C are on opposite sides of the centre; BC = 14/5 otherwise.)

Working: Chord length = 2R sin(central angle / 2), and cos(central angle) = 1 - chord^2/(2R^2).
For AB = 6: cos(theta) = 1 - 36/50 = 7/25, where theta is the central angle AOB.
For AC = 8: cos(phi) = 1 - 64/50 = -7/25, so phi = pi - theta.
Place A at angle 0. B is at +theta or -theta; C is at pi - theta or theta - pi.
The four cases give the angle between B and C as pi - 2theta (or |2theta - pi|), or pi.
- Angle pi - 2theta: BC = 10 sin(pi/2 - theta) = 10 cos(theta) = 10 * 7/25 = 14/5.
- Angle pi: BC = 10 (diameter).
Coordinate check: with theta = arccos(7/25), numerically AB = 6, AC = 8, BC in {2.8, 10}, as in the four cases.

Sure: 93%

## 4. sqrt(x + a) = x

Answer: Depends on a.
- a < -1/4: no real solution.
- a = -1/4: x = 1/2.
- -1/4 < a <= 0: two solutions x = (1 +/- sqrt(1 + 4a)) / 2.
- a > 0: one solution x = (1 + sqrt(1 + 4a)) / 2.

Working: A solution needs x >= 0 (square root is nonnegative) and x + a = x^2, i.e. x^2 - x - a = 0,
with roots (1 +/- sqrt(1+4a))/2, real iff a >= -1/4. The root with + is always >= 1/2, so it is valid.
The root with - is >= 0 iff sqrt(1+4a) <= 1, iff a <= 0; it is then valid since sqrt(x^2) = x for x >= 0.
Checks: a = 0 gives x = 0 and x = 1; a = -1/8 gives x = 1/2 +/- sqrt(2)/4; a = -1/4 gives x = 1/2 (double root).
SymPy agrees on these values.

Sure: 92%

## 5. Is 313 n^2 + 1 never a perfect square for positive integer n?

Answer: No. The statement is false. For n = 1819380158564160 (about 1.8 * 10^15), 313 n^2 + 1 is a perfect square:
313 n^2 + 1 = 32188120829134849^2.

Working: 313 n^2 + 1 = m^2 is the Pell equation m^2 - 313 n^2 = 1. The continued fraction of sqrt(313) has period 33,
and its first convergent with value +1 is p/q = 32188120829134849 / 1819380158564160, which is the fundamental solution.
Its norm-1 check: p^2 - 313 q^2 = 1 exactly (integer arithmetic). Since the fundamental solution is the smallest positive one,
no smaller positive n gives a square; a brute-force search over n < 10^6 finds none, consistent with this.
(The continued fraction also gives a convergent with p^2 - 313 q^2 = -1 at q = 7170685; that is irrelevant here, since the question is about +1.)

Sure: 95%

## 6. sqrt(3x + 1) = x + 1

Answer: x = 0 or x = 1.

Working: Need x + 1 >= 0. Squaring: 3x + 1 = x^2 + 2x + 1, so x^2 - x = 0, so x = 0 or x = 1.
Both satisfy x + 1 >= 0: x = 0 gives sqrt(1) = 1 = 0 + 1; x = 1 gives sqrt(4) = 2 = 1 + 1. SymPy agrees.

Sure: 97%

## 7. Largest value of x^2 - 2 a x on [0, 1]

Answer:
- a < 1/2: the maximum is at x = 1 (value 1 - 2a).
- a > 1/2: the maximum is at x = 0 (value 0).
- a = 1/2: the maximum value is 0, attained at both x = 0 and x = 1.

Working: f(x) = x^2 - 2ax is a convex parabola (leading coefficient 1 > 0), so on a closed interval its maximum is at an endpoint.
f(0) = 0 and f(1) = 1 - 2a. f(1) > f(0) iff 1 - 2a > 0 iff a < 1/2. Grid checks at a = -2, 0, 0.3, 0.5, 0.7, 3 agree.

Sure: 93%

## 8. Construct C with AC = d and BC = 2d, given AB = 10

Answer: Such a point C exists iff 10/3 <= d <= 10. Construction (for d in that range):
1. Draw the line AB. Copy the given segment of length d onto the compass, and draw the circle centred at A with radius d.
2. Build a segment of length 2d: from B, on any ray, mark P1 with BP1 = d and then P2 with P1P2 = d, so BP2 = 2d.
   (Copy d with the compass each time.) Draw the circle centred at B with radius BP2 = 2d.
3. The intersection points of these two circles are the points C. There are two, symmetric about line AB, unless
   the circles are tangent (d = 10/3 or d = 10), in which case there is one.

Working: Such C would form a triangle with sides d, 2d, 10, so the triangle inequalities must hold:
d + 2d >= 10 (d >= 10/3), d + 10 >= 2d (d <= 10), and 2d + 10 >= d (always). The circles meet exactly when
|2d - d| <= AB <= 3d, which is the same condition. Tangency: external at d + 2d = 10 (d = 10/3), internal at 2d - d = 10 (d = 10).

Sure: 88%
