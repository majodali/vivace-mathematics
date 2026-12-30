# Working 1
**Problem.** Find every pair of real numbers x, y with x^3 - 3x = y and y^3 - 3y = x.

1. Adding the two equations: x^3 + y^3 - 3(x + y) = x + y, so x^3 + y^3 = 4(x + y).
2. Taking the second from the first: x^3 - y^3 - 3(x - y) = y - x, so x^3 - y^3 = 2(x - y).
3. The two equations of steps 1 and 2 together are equivalent to the two given ones.
4. Step 1 factors as (x + y)(x^2 - xy + y^2 - 4) = 0, and step 2 as (x - y)(x^2 + xy + y^2 - 2) = 0.
5. Case x = y. Step 2 holds. The first given equation becomes x^3 = 4x, so x = 0, 2 or -2. This gives (0, 0), (2, 2), (-2, -2).
6. Case x = -y with x not 0. Step 1 holds. The first given equation becomes x^3 = 2x, so x^2 = 2. This gives (sqrt 2, -sqrt 2) and (-sqrt 2, sqrt 2).
7. Case x is neither y nor -y. Then x^2 - xy + y^2 = 4 and x^2 + xy + y^2 = 2.
8. Adding the two equations of step 7: x^2 + y^2 = 3. Taking the first from the second: xy = -1.
9. So (x + y)^2 = 3 - 2 = 1 and (x - y)^2 = 3 + 2 = 5.
10. So either x + y = 1 and x - y = sqrt 5, or x + y = -1 and x - y = -sqrt 5.
11. The first gives x = (1 + sqrt 5)/2, y = (1 - sqrt 5)/2. The second gives x = -(1 + sqrt 5)/2, y = (sqrt 5 - 1)/2.
12. In both, x + y and x - y are not 0, so they belong to the case of step 7, and they satisfy its two equations.
13. The three cases cover every pair, and no pair is in two of them.
14. So there are exactly 3 + 2 + 2 = 7 pairs.

# Working 2
**Problem.** Find every real x with sqrt(x + 3 - 4 sqrt(x - 1)) + sqrt(x + 8 - 6 sqrt(x - 1)) = 1.

1. sqrt(x - 1) has a real value only when x >= 1, so x >= 1 from here on.
2. Let t = sqrt(x - 1). Then t >= 0 and x = t^2 + 1. Each x >= 1 belongs to exactly one t >= 0.
3. x + 3 - 4 sqrt(x - 1) = t^2 + 4 - 4t = (t - 2)^2.
4. x + 8 - 6 sqrt(x - 1) = t^2 + 9 - 6t = (t - 3)^2.
5. Both are at least 0, so the two outer square roots have real values for every x >= 1.
6. The equation is therefore the same as |t - 2| + |t - 3| = 1, with t >= 0.
7. For every real t, |t - 2| + |t - 3| >= |(t - 2) - (t - 3)| = 1.
8. If 2 <= t <= 3, then |t - 2| + |t - 3| = (t - 2) + (3 - t) = 1, so the equation holds.
9. If t < 2, then |t - 2| + |t - 3| = 5 - 2t > 1, so it does not hold.
10. If t > 3, then |t - 2| + |t - 3| = 2t - 5 > 1, so it does not hold.
11. So the equation holds exactly when 2 <= t <= 3.
12. As t >= 0, this is the same as 4 <= t^2 <= 9.
13. That is 4 <= x - 1 <= 9.
14. So the solutions are all real x with 5 <= x <= 10, and no others.

# Working 3
**Problem.** Work out I, the integral of (2 + cos^2 x)/(1 + cos^2 x) for x from 0 to pi.

1. 1 + cos^2 x is at least 1, so the function is continuous for every real x, and I exists.
2. (2 + cos^2 x)/(1 + cos^2 x) = 1 + 1/(1 + cos^2 x).
3. So I = pi + J, where J is the integral of 1/(1 + cos^2 x) for x from 0 to pi.
4. When cos x is not 0, dividing above and below by cos^2 x gives 1/(1 + cos^2 x) = sec^2 x/(sec^2 x + 1).
5. sec^2 x = 1 + tan^2 x, so this is sec^2 x/(2 + tan^2 x).
6. Let F(x) = (1/sqrt 2) arctan(tan x/sqrt 2), for every x from 0 to pi other than pi/2. The derivative of tan x/sqrt 2 is sec^2 x/sqrt 2, and that of arctan u is 1/(1 + u^2).
7. So F'(x) = (1/sqrt 2) (sec^2 x/sqrt 2)/(1 + tan^2 x/2) = sec^2 x/(2 + tan^2 x), for every x from 0 to pi other than pi/2.
8. By steps 4, 5 and 7, F'(x) = 1/(1 + cos^2 x) for every x from 0 to pi other than pi/2.
9. One point makes no difference to an integral, so J = F(pi) - F(0).
10. tan pi = tan 0 = 0, so F(pi) = F(0) = 0.
11. So J = 0.
12. So I = pi + J = pi.

# Working 4
**Problem.** Show that a^2/b + b^2/c + c^2/a >= a + b + c for all real a, b, c > 0, and say when the two sides are equal.

1. Every denominator is more than 0, so the left side has a value.
2. The left side is unchanged when any two of the letters are swapped, and so is the right. So it is enough to take a >= b >= c.
3. As a, b, c are more than 0, it follows that a^2 >= b^2 >= c^2.
4. It also follows that 1/a <= 1/b <= 1/c.
5. The rearrangement inequality: for p1 >= p2 >= p3 and q1 <= q2 <= q3, and any order r1, r2, r3 of q1, q2, q3, p1 q1 + p2 q2 + p3 q3 <= p1 r1 + p2 r2 + p3 r3.
6. Take p = (a^2, b^2, c^2), q = (1/a, 1/b, 1/c) and r = (1/b, 1/c, 1/a). By steps 3 and 4 the conditions of step 5 hold.
7. So a^2/a + b^2/b + c^2/c <= a^2/b + b^2/c + c^2/a.
8. The left side of step 7 is a + b + c, so the inequality holds.
9. For equality: a^2/b - 2a + b = (a - b)^2/b, and in the same way for b^2/c - 2b + c and c^2/a - 2c + a.
10. Adding these three: (a^2/b + b^2/c + c^2/a) - (a + b + c) = (a - b)^2/b + (b - c)^2/c + (c - a)^2/a.
11. Each term on the right is at least 0, and their sum is 0 only when each is 0.
12. So the two sides are equal exactly when a = b = c.

# Working 5
**Problem.** For n = 1, 2, 3, ... let f_n(x) = x/(1 + n x^2) for every real x. Show that f_n goes to 0 uniformly: for every e > 0 there is an N such that |f_n(x)| < e for every n >= N and every real x.

1. 1 + n x^2 >= 1, so f_n(x) has a value for every real x. f_n(-x) = -f_n(x), so |f_n(x)| = |f_n(-x)|, and it is enough to look at x >= 0.
2. f_n(0) = 0 for every n, so for x = 0 any N will do.
3. For x > 0, 1 + n x^2 > n x^2 > 0.
4. So for x > 0, 0 < f_n(x) < x/(n x^2) = 1/(n x).
5. Let e > 0. For x > 0, take an N with N > 1/(e x).
6. For n >= N, 1/(n x) <= 1/(N x) < e. So by step 4, |f_n(x)| < e for every n >= N.
7. So for every x >= 0 there is an N such that |f_n(x)| < e for every n >= N.
8. By step 7, there is an N such that, for every x >= 0 and every n >= N, |f_n(x)| < e.
9. By step 1, the same N does for every x < 0.
10. So f_n goes to 0 uniformly on the real numbers.

# Working 6
**Problem.** For which real k does |x^2 - 4x + 3| = k x have exactly three different real solutions?

1. x^2 - 4x + 3 = (x - 1)(x - 3). It is below 0 exactly when 1 < x < 3.
2. x = 0 is never a solution, since 3 is not 0. The left side is never below 0, so every solution has k x >= 0.
3. If k = 0, the solutions are 1 and 3: two of them.
4. If k < 0, every solution has x < 0. There the equation is x^2 - (4 + k)x + 3 = 0, which has at most two solutions.
5. So from here on k > 0, and every solution has x > 0.
6. Outside 1 < x < 3 the equation is p(x) = 0, where p(x) = x^2 - (4 + k)x + 3.
7. p(1) = -k < 0 and p(3) = -3k < 0, and p(0) = 3 > 0.
8. So p has one root between 0 and 1 and one above 3. Both are solutions, and there are no others outside 1 < x < 3.
9. For 1 < x < 3 the equation is q(x) = 0, where q(x) = x^2 - (4 - k)x + 3.
10. So there are exactly three solutions when q has exactly one root with 1 < x < 3.
11. q(1) = k > 0 and q(3) = 3k > 0. So q has an even number of roots between 1 and 3, a double root counted twice.
12. So exactly one root there means a double root: (4 - k)^2 = 12, so k = 4 - 2 sqrt 3 or k = 4 + 2 sqrt 3.
13. The double root is (4 - k)/2. For k = 4 - 2 sqrt 3 it is sqrt 3, which is between 1 and 3.
14. For k = 4 + 2 sqrt 3 it is -sqrt 3, which is not.
15. 4 - 2 sqrt 3 > 0, so the condition k > 0 of step 5 is met.
16. So there are exactly three solutions for k = 4 - 2 sqrt 3, and for no other k.
