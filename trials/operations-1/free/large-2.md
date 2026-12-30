All eight are solved by hand; I did not run SymPy or Z3.

**1. x/(x - a) + a/(x + a) = 1**
- Answer: If a ≠ 0, the only solution is x = 0. If a = 0, every real x ≠ 0 is a solution.
- Working: We need x ≠ a and x ≠ -a. Multiplying by (x - a)(x + a), which is nonzero there, gives the equivalent equation x(x + a) + a(x - a) = x² - a². This simplifies to x² + 2ax - a² = x² - a², so 2ax = 0.
  - a ≠ 0: x = 0, which is allowed since 0 ≠ ±a. Check: 0 + a/a = 1.
  - a = 0: 2ax = 0 always holds, and the only restriction is x ≠ 0. Check: x/x + 0/x = 1.
- Sure: 99%

**2. a/(x - 2) = x + 2**
- Answer:
  - a < -4: no real solution.
  - a = -4: x = 0.
  - a > -4 and a ≠ 0: x = √(a + 4) or x = -√(a + 4).
  - a = 0: x = -2 only.
- Working: For x ≠ 2 the equation is equivalent to a = (x + 2)(x - 2), i.e. x² = a + 4. This has real roots only when a ≥ -4. A root equals the forbidden value 2 only when a + 4 = 4, i.e. a = 0. Then the roots are ±2, 2 is rejected, and -2 works (0/(-4) = 0 = -2 + 2).
- Sure: 99%

**3. √(2x + a) = x - 1**
- Answer:
  - a < -3: no real solution.
  - a = -3: x = 2.
  - -3 < a ≤ -2: two solutions, x = 2 + √(a + 3) and x = 2 - √(a + 3).
  - a > -2: one solution, x = 2 + √(a + 3).
- Working: The equation is equivalent to x ≥ 1 together with 2x + a = (x - 1)². The second condition makes 2x + a ≥ 0 automatically. It gives x² - 4x + 1 - a = 0, so x = 2 ± √(a + 3), which needs a ≥ -3.
  - The root with + is at least 2, so it is always valid.
  - The root with - satisfies x ≥ 1 exactly when √(a + 3) ≤ 1, i.e. a ≤ -2.
  - At a = -3 the two roots coincide.
  - Check at a = -2: x = 3 gives √4 = 2, and x = 1 gives √0 = 0. Both work.
- Sure: 99%

**4. 1/(x - 1) + 1/(x - a) = 2**
- Answer: If a ≠ 1, there are two solutions, x = [a + 2 + √(a² - 2a + 2)]/2 and x = [a + 2 - √(a² - 2a + 2)]/2. If a = 1, the only solution is x = 2.
- Working: We need x ≠ 1 and x ≠ a. Clearing denominators gives (x - a) + (x - 1) = 2(x - 1)(x - a), i.e. 2x² - (2a + 4)x + 3a + 1 = 0.
  - The discriminant is (2a + 4)² - 8(3a + 1) = 4a² - 8a + 8 = 4[(a - 1)² + 1] > 0. So there are always two distinct real roots, [a + 2 ± √((a - 1)² + 1)]/2.
  - Forbidden values: putting x = 1 in the quadratic gives a - 1, and putting x = a gives 1 - a. So a root is forbidden only when a = 1.
  - a = 1: the roots are 2 and 1, and 1 is rejected. Directly, 2/(x - 1) = 2 gives x = 2.
  - Check at a = 0: x = 1 + √2/2 gives √2 + (2 - √2) = 2.
- Sure: 99%

**5. x⁴ - (a + 1)x² + a = 0**
- Answer:
  - a < 0: x = 1 or x = -1.
  - a = 0: x = 0, 1 or -1.
  - a > 0 and a ≠ 1: four solutions, x = 1, -1, √a, -√a.
  - a = 1: x = 1 or x = -1 (each a double root).
- Working: The left side factors as (x² - 1)(x² - a). So x² = 1, or x² = a. The second has real solutions only for a ≥ 0. They reduce to the single value 0 when a = 0, and coincide with ±1 when a = 1.
- Sure: 99%

**6. (x - a)√(1 - x²) = 0**
- Answer: If -1 < a < 1, x = -1, a or 1. If a ≤ -1 or a ≥ 1, x = -1 or 1 only.
- Working: The root requires -1 ≤ x ≤ 1. Within that range the product is zero when √(1 - x²) = 0, i.e. x = ±1, or when x = a. The value x = a counts only if it lies in the domain, i.e. |a| ≤ 1. For a = ±1 it coincides with one of the endpoints. For |a| > 1 the left side is undefined at x = a, so a is not a solution.
- Sure: 99%

**7. √(x + a) - √x = 1**
- Answer: If a ≥ 1, x = (a - 1)²/4 is the only solution. If a < 1, there is no real solution.
- Working: With x ≥ 0, write √(x + a) = 1 + √x. The right side is positive, so squaring is an equivalence: x + a = 1 + 2√x + x, i.e. √x = (a - 1)/2. This is solvable exactly when a ≥ 1, and then x = (a - 1)²/4. Check: x + a = (a + 1)²/4, so √(x + a) - √x = (a + 1)/2 - (a - 1)/2 = 1.
- Sure: 99%

**8. √(4x² - 4ax + a²) = a - 2x**
- Answer: For every real a, the solutions are all x ≤ a/2, i.e. the interval (-∞, a/2].
- Working: 4x² - 4ax + a² = (2x - a)², so the left side is |2x - a| = |a - 2x|, defined for all x. The equation |a - 2x| = a - 2x holds exactly when a - 2x ≥ 0, i.e. x ≤ a/2.
- Sure: 99%
