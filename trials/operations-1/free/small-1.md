Solutions to the eight problems in /tmp/claude-0/s/783443249577/scratchpad/trial2/f1/problems.md. All worked by hand; I did not need the Python tools. Each case was checked by substitution.

1. x/(x - a) + a/(x + a) = 1
Answer: If a ≠ 0, x = 0 (the only solution). If a = 0, every real x ≠ 0 is a solution.
Working: Domain x ≠ ±a. Multiply through by (x - a)(x + a): x(x + a) + a(x - a) = x² - a², so x² + 2ax... more carefully, x² + ax + ax - a² = x² - a², which gives 2ax = 0. For a ≠ 0 this gives x = 0, which lies in the domain. For a = 0 the equation becomes x/x + 0/x = 1, true for every x ≠ 0.
Sure: 93%

2. a/(x - 2) = x + 2
Answer: a < -4: no solution. a = -4: x = 0. -4 < a < 0 or a > 0: x = ±√(a + 4). a = 0: x = -2 only.
Working: Domain x ≠ 2. Clearing denominators gives a = x² - 4, so x² = a + 4. The root x = 2 is excluded only when a + 4 = 4, i.e. a = 0, and then x = 2 is dropped, leaving x = -2. For a = -4 the two roots coincide at x = 0. Checked: a = -4, x = 0 gives -4/(-2) = 2 = x + 2.
Sure: 88%

3. √(2x + a) = x - 1
Answer: a < -3: no solution. a = -3: x = 2. -3 < a ≤ -2: x = 2 ± √(3 + a). a > -2: x = 2 + √(3 + a) only.
Working: Need x ≥ 1. Squaring gives 2x + a = x² - 2x + 1, so x² - 4x + (1 - a) = 0 and x = 2 ± √(3 + a), which needs a ≥ -3. The root 2 + √(3+a) is always at least 2, so it is valid. The root 2 - √(3+a) is at least 1 exactly when √(3+a) ≤ 1, i.e. a ≤ -2. The condition 2x + a ≥ 0 holds automatically because 2x + a = (x - 1)² after squaring. Checked: a = -2, x = 1 gives √0 = 0 = x - 1.
Sure: 90%

4. 1/(x - 1) + 1/(x - a) = 2
Answer: For a ≠ 1: x = [(a + 2) ± √(a² - 2a + 2)] / 2 (two distinct real roots). For a = 1: x = 2 only.
Working: Domain x ≠ 1, a. Clearing denominators gives 2x² - (2a + 4)x + (3a + 1) = 0. Its discriminant is 4(a² - 2a + 2) = 4((a - 1)² + 1) > 0, so there are always two distinct real roots. Substituting x = 1 or x = a into the quadratic gives a - 1 = 0 in each case, so a root is excluded only when a = 1. At a = 1 the equation is x² - 3x + 2 = 0, with roots 1 and 2; x = 1 is excluded, leaving x = 2. Checked: a = 0 gives x = 1 ± √2/2, and x = 1 + √2/2 gives 1/(x-1) + 1/x ≈ 1.414 + 0.586 = 2.
Sure: 92%

5. x⁴ - (a + 1)x² + a = 0
Answer: a < 0: x = ±1. a = 0: x = 0, ±1. 0 < a < 1 or a > 1: x = ±1, ±√a. a = 1: x = ±1.
Working: The left side factors as (x² - 1)(x² - a), so x² = 1 or x² = a. The root x² = a gives real x only when a ≥ 0, and it duplicates ±1 when a = 1.
Sure: 96%

6. (x - a)√(1 - x²) = 0
Answer: If |a| ≤ 1 (that is, -1 ≤ a ≤ 1): x ∈ {-1, 1, a}, with duplicates merging when a = ±1 (so for a = ±1, x = ±1 only). If |a| > 1: x = -1 or x = 1.
Working: The domain is -1 ≤ x ≤ 1. The product is zero when x = a, which is in the domain only if |a| ≤ 1, or when √(1 - x²) = 0, which gives x = ±1 (both in the domain).
Sure: 94%

7. √(x + a) - √x = 1
Answer: a ≥ 1: x = (a - 1)²/4. a < 1: no solution.
Working: Domain x ≥ 0 and x + a ≥ 0. Rearranging gives √(x + a) = 1 + √x. Squaring gives x + a = 1 + 2√x + x, so √x = (a - 1)/2. This needs a ≥ 1, and then x = (a - 1)²/4. Checked: x + a = (a + 1)²/4, so √(x + a) = (a + 1)/2, and the difference with √x = (a - 1)/2 is exactly 1. For a = 1, x = 0.
Sure: 93%

8. √(4x² - 4ax + a²) = a - 2x
Answer: All real x with x ≤ a/2 (for every real a).
Working: The left side is √((2x - a)²) = |2x - a|. The equation |2x - a| = a - 2x holds exactly when a - 2x ≥ 0, i.e. x ≤ a/2. No squaring was needed.
Sure: 95%

Memory: I did not read or use the memory store; nothing in this task drew on memory.
