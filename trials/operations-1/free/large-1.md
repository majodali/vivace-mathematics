All eight were solved by hand, splitting into cases on a. I did not run a computer check. "None" means no real solution.

**Problem 1.** x/(x - a) + a/(x + a) = 1
- Answer: If a ≠ 0, then x = 0 is the only solution. If a = 0, every real x ≠ 0 is a solution.
- Working:
  - We need x ≠ a and x ≠ -a. Multiply by (x - a)(x + a): x(x + a) + a(x - a) = x² - a².
  - This gives x² + 2ax - a² = x² - a², so 2ax = 0.
  - If a ≠ 0, then x = 0. This is allowed since 0 ≠ ±a. Check: 0/(-a) + a/a = 1.
  - If a = 0, the condition 2ax = 0 always holds, and the only restriction is x ≠ 0. Check: x/x + 0/x = 1.
- Sure: 98%

**Problem 2.** a/(x - 2) = x + 2
- Answer:
  - a < -4: none.
  - a = -4: x = 0.
  - a > -4 and a ≠ 0: x = √(a + 4) or x = -√(a + 4).
  - a = 0: x = -2 only.
- Working:
  - We need x ≠ 2. Multiplying by x - 2 gives a = x² - 4, so x² = a + 4. This is an equivalence as long as x ≠ 2.
  - Real roots need a ≥ -4, and the two roots coincide at 0 when a = -4.
  - The excluded value x = 2 is a root only when a + 4 = 4, that is a = 0. In that case only x = -2 survives. Check: 0/(-4) = 0 = -2 + 2.
- Sure: 98%

**Problem 3.** √(2x + a) = x - 1
- Answer:
  - a < -3: none.
  - a = -3: x = 2.
  - -3 < a ≤ -2: x = 2 + √(a + 3) or x = 2 - √(a + 3).
  - a > -2: x = 2 + √(a + 3) only.
- Working:
  - The equation is equivalent to x ≥ 1 together with 2x + a = (x - 1)². The radicand is then a square, so it is automatically ≥ 0.
  - The quadratic is x² - 4x + 1 - a = 0, so x = 2 ± √(a + 3), which needs a ≥ -3.
  - The root with + is at least 2, so it always satisfies x ≥ 1.
  - The root with - satisfies x ≥ 1 exactly when √(a + 3) ≤ 1, that is a ≤ -2.
  - Endpoint check at a = -2: the roots are x = 3 (√4 = 2) and x = 1 (√0 = 0), and both work.
  - Endpoint check at a = -3: x = 2 gives √1 = 1, which works.
- Sure: 98%

**Problem 4.** 1/(x - 1) + 1/(x - a) = 2
- Answer:
  - a ≠ 1: two solutions, x = [a + 2 + √(a² - 2a + 2)]/2 and x = [a + 2 - √(a² - 2a + 2)]/2.
  - a = 1: x = 2 only.
- Working:
  - We need x ≠ 1 and x ≠ a. Clearing denominators gives (x - a) + (x - 1) = 2(x - 1)(x - a), so 2x² - 2(a + 2)x + 3a + 1 = 0.
  - A quarter of the discriminant is (a + 2)² - 2(3a + 1) = a² - 2a + 2 = (a - 1)² + 1 > 0. So there are always two distinct real roots, as given above.
  - Excluded values: putting x = 1 in the quadratic gives a - 1, and putting x = a gives 1 - a. Each is zero only when a = 1, so for a ≠ 1 both roots are valid.
  - If a = 1, the equation is 2/(x - 1) = 2, so x = 2. The quadratic's other root, x = 1, is excluded.
- Sure: 98%

**Problem 5.** x⁴ - (a + 1)x² + a = 0
- Answer:
  - a < 0: x = 1 or x = -1.
  - a = 0: x = -1, 0 or 1.
  - a > 0 and a ≠ 1: x = 1, -1, √a or -√a (four distinct solutions).
  - a = 1: x = 1 or x = -1 (each a double root).
- Working:
  - The left side factors as (x² - 1)(x² - a), so x² = 1 or x² = a.
  - The second equation has no real root if a < 0, only x = 0 if a = 0, and x = ±√a if a > 0. These coincide with ±1 when a = 1.
- Sure: 98%

**Problem 6.** (x - a)√(1 - x²) = 0
- Answer:
  - -1 < a < 1: x = -1, x = 1 or x = a.
  - a ≤ -1 or a ≥ 1: x = -1 or x = 1 only.
- Working:
  - The root requires -1 ≤ x ≤ 1. Within that range the product is zero when √(1 - x²) = 0, giving x = ±1, or when x = a.
  - The value x = a counts only if it lies in [-1, 1]. If a = ±1 it is already listed, and if |a| > 1 the left side is undefined at x = a, so it is rejected.
- Sure: 98%

**Problem 7.** √(x + a) - √x = 1
- Answer: If a ≥ 1, then x = (a - 1)²/4. If a < 1, none.
- Working:
  - We need x ≥ 0. Rewrite as √(x + a) = 1 + √x. The right side is positive, so squaring is an equivalence: x + a = 1 + 2√x + x, so √x = (a - 1)/2.
  - This is solvable exactly when a ≥ 1, and then x = (a - 1)²/4.
  - Check: x + a = (a + 1)²/4, so √(x + a) - √x = (a + 1)/2 - (a - 1)/2 = 1.
- Sure: 98%

**Problem 8.** √(4x² - 4ax + a²) = a - 2x
- Answer: All real x with x ≤ a/2, for every real a.
- Working:
  - The radicand is (2x - a)², which is ≥ 0 for all x, so the left side is |2x - a| = |a - 2x|.
  - |a - 2x| = a - 2x holds exactly when a - 2x ≥ 0, that is x ≤ a/2.
- Sure: 98%
