import sympy as sp, random, math
from sympy import sqrt, Rational as Q
x,y,k,t=sp.symbols('x y k t',real=True); ok=lambda l,c: print("ok   " if c else "WRONG",l)
# 1
ok("1 steps 1,2,4", all(sp.expand(e)==0 for e in [(x**3-3*x-y)+(y**3-3*y-x)-(x+y)*(x**2-x*y+y**2-4),(x**3-3*x-y)-(y**3-3*y-x)-(x-y)*(x**2+x*y+y**2-2)]))
S=[(0,0),(2,2),(-2,-2),(sqrt(2),-sqrt(2)),(-sqrt(2),sqrt(2))]+[((s+d*sqrt(5))/2,(s-d*sqrt(5))/2) for s in(1,-1) for d in(1,-1)]
ok("1 nine pairs hold", all(sp.simplify(a**3-3*a-b)==0==sp.simplify(b**3-3*b-a) for a,b in S) and len(set((round(float(a),9),round(float(b),9)) for a,b in S))==9)
r=sp.Poly(sp.expand((x**3-3*x)**3-3*(x**3-3*x)-x),x); ok("1 no more than nine, all real", r.degree()==9 and r.count_roots()==9)
# 2
f=lambda X:math.sqrt(max(0,X+3-4*math.sqrt(X-1)))+math.sqrt(max(0,X+8-6*math.sqrt(X-1)))
ok("2", all((abs(f(X)-1)<1e-6)==(5-1e-9<=X<=10+1e-9) for X in [1+i/50 for i in range(1000)]))
# 3
import mpmath as mp
J=mp.quad(lambda u:1/(1+mp.cos(u)**2),[0,mp.pi/2,mp.pi]); ok(f"3 J = {J} = pi/sqrt2, not 0", abs(J-mp.pi/mp.sqrt(2))<1e-12)
F=sp.atan(sp.tan(x)/sqrt(2))/sqrt(2); ok("3 step 8", all(abs(sp.N(sp.diff(F,x).subs(x,v)-1/(1+sp.cos(v)**2)))<1e-12 for v in(.3,1,2,3)))
# 4
a,b,c=sp.symbols('a b c',positive=True); L=a**2/b+b**2/c+c**2/a
ok("4 step 2 false: swap a,b at (3,2,1)", L.subs({a:3,b:2,c:1})!=L.subs({a:2,b:3,c:1})); print("     ",L.subs({a:3,b:2,c:1}),L.subs({a:2,b:3,c:1}))
ok("4 step 10", sp.simplify(L-(a+b+c)-((a-b)**2/b+(b-c)**2/c+(c-a)**2/a))==0)
# 5: conclusion true (bound 1/(2 sqrt n)); step 10 does not follow: N > 1/(e x) has no bound as x -> 0
n=sp.symbols('n',positive=True); ok("5 true: largest 1/(2 sqrt n)", sp.simplify((x/(1+n*x**2)).subs(x,1/sqrt(n))-1/(2*sqrt(n)))==0)
# 6
cnt=lambda K:len({round(float(v),7) for e,c in((x**2-(4+K)*x+3,lambda v:v<=1 or v>=3),(x**2-(4-K)*x+3,lambda v:1<v<3)) for v in sp.real_roots(sp.Poly(e,x)) if c(v) and K*v>=0}) if True else 0
ok("6 counts", [cnt(Q(i,10)) for i in(-90,-70,-10,0,1,5,6,20,80)]==[2,0,0,2,4,4,2,2,2]); 
K=4-2*sqrt(3); g=lambda v:sp.simplify(sp.Abs(v**2-4*v+3)-K*v)
rts=[sqrt(3)]+[((4+K)+s*sqrt((4+K)**2-12))/2 for s in(1,-1)]; ok("6 three at K", all(abs(sp.N(g(v)))<1e-12 for v in rts) and len(rts)==3)
