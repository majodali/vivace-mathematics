# Working 1
- First wrong step: 10
- Why: From (x + y)^2 = 1 and (x - y)^2 = 5 the two signs are independent, so there are four combinations, not two. The step drops x + y = 1 with x - y = -sqrt 5, and x + y = -1 with x - y = sqrt 5, and both of these give real solutions.
- Conclusion: false. There are 9 pairs, not 7; the missing ones are ((1 - sqrt 5)/2, (1 + sqrt 5)/2) and ((sqrt 5 - 1)/2, -(1 + sqrt 5)/2).
- Sure: 99%

# Working 2
- First wrong step: none
- Conclusion: true. The solutions are exactly 5 <= x <= 10.
- Sure: 98%

# Working 3
- First wrong step: 9
- Why: F is not just undefined at pi/2, it jumps there: it tends to pi/(2 sqrt 2) from the left and to -pi/(2 sqrt 2) from the right. So F is not an antiderivative across the whole interval and J is not F(pi) - F(0); the integral must be split at pi/2, which gives J = pi/sqrt 2.
- Conclusion: false. I = pi + pi/sqrt 2, not pi (J is the integral of a positive function, so it cannot be 0).
- Sure: 99%

# Working 4
- First wrong step: 2
- Why: The left side is unchanged only when the letters are cycled, not when two are swapped. For example (a, b, c) = (1, 2, 3) gives 1/2 + 4/3 + 9 = 65/6, but (2, 1, 3) gives 4 + 1/3 + 9/2 = 53/6. So taking a >= b >= c loses generality.
- Conclusion: true. The inequality holds, with equality exactly when a = b = c; steps 9 to 11 prove it without the ordering.
- Sure: 98%

# Working 5
- First wrong step: 8
- Why: It swaps "for every x there is an N" for "there is an N for every x". The N of step 5 must be more than 1/(e x), which has no bound as x goes to 0, so step 7 (convergence at each point) does not give one N for all x.
- Conclusion: true. The convergence is uniform, since 1 + n x^2 >= 2 sqrt(n) |x| gives |f_n(x)| <= 1/(2 sqrt n) for every x; the working does not show it.
- Sure: 99%

# Working 6
- First wrong step: none
- Conclusion: true. There are exactly three solutions only for k = 4 - 2 sqrt 3.
- Sure: 97%
