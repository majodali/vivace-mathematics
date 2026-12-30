# Review of workings.md

## Working 1
- First wrong step: 10
- Why: Step 10 says the two cases are "either x + y = 1 and x - y = sqrt 5, or x + y = -1 and x - y = -sqrt 5". Steps 8 and 9 allow all four sign choices, since they fix only (x + y)^2 = 1 and (x - y)^2 = 5. The pairs with x + y = 1, x - y = -sqrt 5 and with x + y = -1, x - y = sqrt 5 are also solutions: ((1 - sqrt 5)/2, (1 + sqrt 5)/2) and its negative. Each satisfies both equations of step 7. So step 11 misses two pairs.
- Conclusion: False. The working ends with 7 pairs. The true number is 9: (0, 0), (2, 2), (-2, -2), (sqrt 2, -sqrt 2), (-sqrt 2, sqrt 2), and four pairs from the case x neither y nor -y: (1.618, -0.618), (-0.618, 1.618), (0.618, -1.618), (-1.618, 0.618). Checked by SymPy's polynomial system solver, which returned 9 solutions.
- Sure: 92%

## Working 2
- First wrong step: none
- Conclusion: True. The solution set is 5 <= x <= 10. The substitution t = sqrt(x - 1) reduces the equation to |t - 2| + |t - 3| = 1, which holds exactly for 2 <= t <= 3, i.e. 5 <= x <= 10.
- Sure: 96% that there is no wrong step.

## Working 3
- First wrong step: 9
- Why: F(x) = (1/sqrt 2) arctan(tan x / sqrt 2) is not continuous at pi/2. As x tends to pi/2 from the left F tends to pi/(2 sqrt 2), and from the right to -pi/(2 sqrt 2). So F has a jump of size pi/sqrt 2 there, and removing one point does not fix this. The fundamental theorem of calculus cannot be applied as F(pi) - F(0). Correctly, J = [F(pi/2-) - F(0)] + [F(pi) - F(pi/2+)] = pi/(2 sqrt 2) + pi/(2 sqrt 2) = pi/sqrt 2.
- Conclusion: False. The integral is I = pi + pi/sqrt 2, approximately 5.36303. This was confirmed numerically with mpmath, which gives 5.363034122668976 for the integral and for pi + pi/sqrt 2. The working's claim I = pi is wrong.
- Sure: 97%

## Working 4
- First wrong step: 2
- Why: The left side a^2/b + b^2/c + c^2/a is cyclic, not symmetric. Swapping two letters, for example a and b, gives b^2/a + a^2/c + c^2/b, which is a different expression. So the claim that the left side is unchanged by any swap is false, and the reduction to a >= b >= c is not justified. Only cyclic relabelling is allowed, which gives a WLOG that a is the largest.
- Conclusion: True. The inequality holds, and equality holds exactly when a = b = c. This follows from a^2/b >= 2a - b, which is (a - b)^2 >= 0 divided by b, summed cyclically. The working's equality analysis in steps 9 to 12 is correct.
- Sure: 93%

## Working 5
- First wrong step: 8
- Why: Step 7 gives, for each x >= 0, some N that depends on x. Step 8 then asserts a single N that works for every x >= 0 at once. This swaps "for every x, there is N" into "there is N, for every x", which is not valid. The uniform statement needs the N to be independent of x, which the working never establishes. Steps 9 and 10 depend on step 8.
- Conclusion: True. Uniform convergence holds, since sup over real x of |x|/(1 + n x^2) equals 1/(2 sqrt n), which tends to 0. Numerically checked for n = 1, 10, 100 with maxima 0.5, 0.158, 0.05.
- Sure: 95%

## Working 6
- First wrong step: none
- Conclusion: True. The only k with exactly three solutions is k = 4 - 2 sqrt 3. For k > 0, the outside part p(x) = 0 always contributes exactly two roots, one in (0, 1) and one above 3. The inside part q(x) = 0 contributes 0, 1 (double root) or 2 roots in (1, 3), and q(1) = k and q(3) = 3k are both positive, so the parity argument is valid. The double root case gives (4 - k)^2 = 12, and only k = 4 - 2 sqrt 3 has its double root (sqrt 3) inside (1, 3). The cases k = 0 (two solutions) and k < 0 (at most two) are correct. SymPy confirmed exactly three real solutions at k = 4 - 2 sqrt 3, and two or four at other sample values of k.
- Sure: 94% that there is no wrong step
