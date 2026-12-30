import sympy as sp, z3, itertools, math
from sympy import Rational as Q, sqrt
bad=0
def chk(l,c):
    global bad; print("ok   " if c else "WRONG",l); bad+=not c
def prove(l,c,t=60000):
    s=z3.Solver(); s.set("timeout",t); s.add(z3.Not(c)); r=s.check(); chk("z3 "+l+("" if r==z3.unsat else f" [{r}]"), r==z3.unsat)
R=z3.Reals; a,x,y,s,t,d=R('a x y s t d'); I=z3.Implies; And=z3.And; Or=z3.Or
# A1 (a^2-1)x^2+2(a+1)x+1=0
eq=(a*a-1)*x*x+2*(a+1)*x+1==0
prove("A1 a=1: -1/4", I(a==1, eq==(4*x==-1))); prove("A1 a<=-1 none", I(a<=-1, z3.Not(eq)))
prove("A1 a>-1,a!=1", I(And(a>-1,a!=1,s>=0,s*s==2*(a+1)), eq==Or((a*a-1)*x==-(a+1)+s,(a*a-1)*x==-(a+1)-s)))
# A4 sqrt(x+a)=x
eq=And(x>=0,x*x==x+a)
prove("A4 a<-1/4 none", I(4*a<-1,z3.Not(eq)))
prove("A4 -1/4<=a<=0 both", I(And(4*a>=-1,a<=0,s>=0,s*s==1+4*a), eq==Or(2*x==1+s,2*x==1-s)))
prove("A4 a>0 plus only", I(And(a>0,s>=0,s*s==1+4*a), eq==(2*x==1+s)))
# A7 largest of x^2-2ax on [0,1]
f=lambda x:x*x-2*a*x; best=lambda X:z3.ForAll([y],I(And(0<=y,y<=1),f(y)<=f(X)))
for l,c,w in(("a<1/2: x=1",2*a<1,x==1),("a=1/2: 0 and 1",2*a==1,Or(x==0,x==1)),("a>1/2: x=0",2*a>1,x==0)):
    prove("A7 "+l, I(And(c,0<=x,x<=1), best(x)==w))
# A3 radius 5, chords 6 and 8
vals=set()
for u in(1,-1):
    for v in(1,-1):
        # A=(5,0); B at angle beta with 2*5*sin(beta/2)=6
        P=lambda sn,cs,sg:(5*(1-2*sn**2),sg*5*2*sn*cs)
        B=P(Q(3,5),Q(4,5),u); C=P(Q(4,5),Q(3,5),v)
        chk("A3 on circle & lengths", B[0]**2+B[1]**2==25 and (B[0]-5)**2+B[1]**2==36 and (C[0]-5)**2+C[1]**2==64)
        vals.add(sqrt((B[0]-C[0])**2+(B[1]-C[1])**2))
chk(f"A3 BC {vals}", vals=={10,Q(14,5)})
# A8 CA=d, CB=2d, AB=10
on=lambda X,Y:And(X*X+Y*Y==d*d,(X-10)*(X-10)+Y*Y==4*d*d)
u,v=R('u v')
prove("A8 none below", I(And(d>0,3*d<10),z3.Not(on(x,y)))); prove("A8 none above", I(d>10,z3.Not(on(x,y))))
for val in(Q(10,3),10):
    D=z3.Q(val.p,val.q) if hasattr(val,'p') else z3.RealVal(val)
    prove(f"A8 one at {val}", I(And(d==D,on(x,y),on(u,v)),And(x==u,y==v)))
prove("A8 y!=0 between, X fixed", I(And(3*d>10,d<10,on(x,y)),And(y!=0,on(x,-y),20*x==100-3*d*d)))
prove("A8 exists between", I(And(3*d>10,d<10,20*x==100-3*d*d), d*d-x*x>0))
# A5 313 n^2+1
def pell(D):
    m,dd,a0=0,1,math.isqrt(D); aa=a0; h1,h=1,a0; k1,k=0,1
    while h*h-D*k*k!=1:
        m=dd*aa-m; dd=(D-m*m)//dd; aa=(a0+m)//dd; h1,h=h,aa*h+h1; k1,k=k,aa*k+k1
    return h,k
h,k=pell(313); print("     A5 n =",k,"m =",h); chk("A5", 313*k*k+1==h*h and k>0)
# A2 product
U=[set(c) for n in range(3) for c in itertools.combinations((0,1),n)]
pr=lambda A,B:{(i,j) for i in A for j in B}
brk=[(A,B,C) for A in U for B in U for C in U if pr(A,B)==pr(A,C) and B!=C]; chk("A2 breaks only for A empty", brk and all(not A for A,_,_ in brk))
# A6
prove("A6 0 and 1", And(x+1>=0,3*x+1==(x+1)*(x+1))==Or(x==0,x==1))
# B1 system
eq=And(x+a*y==1,a*x+y==a*a)
prove("B1 general", I(And(a!=1,a!=-1), eq==And(x*(1+a)==1+a+a*a,y*(1+a)==-a)))
prove("B1 a=1", I(a==1, eq==(x==1-y))); prove("B1 a=-1", I(a==-1,z3.Not(eq)))
# B3
eq=And(x!=a,x!=-a,2*x==(x-a)*(x+a))
prove("B3 a=0: 2", I(a==0,eq==(x==2))); prove("B3 a!=0", I(And(a!=0,s>=0,s*s==1+a*a), eq==Or(x==1+s,x==1-s)))
# B4 wire: circle c, square 100-c
c=sp.symbols('c'); A=c**2/(4*sp.pi)+((100-c)/4)**2
chk("B4 convex", sp.simplify(sp.diff(A,c,2))>0); print("     B4 least at circle piece", float(sp.solve(sp.diff(A,c),c)[0]), "ends:", float(A.subs(c,0)), float(A.subs(c,100)))
# B5
r1,r2=R('r1 r2')
prove("B5", I(And(r1<r2,r1+r2==2*a,r1*r2==a+2), And(r1>1,r2>1)==And(2<a,a<3))); prove("B5 real", I(And(2<a,a<3), a*a-a-2>0))
# B6
chk("B6", all(A==B for A in U for B in U for C in U if A|C==B|C and A&C==B&C))
# B7
T=sp.symbols('T'); chk("B7", sorted(sp.solve(3*T**2*2-2*T**3-8,T))==[-1,2]); chk("B7 lines", (3*2-0+2,12*2-16)==(8,8))
# B8 x|x-2|=a
eq=x*z3.If(x>=2,x-2,2-x)==a; p,m=R('p m'); rp=And(p>=0,p*p==1+a); rm=And(m>=0,m*m==1-a)
prove("B8 a<0", I(And(a<0,rm), eq==(x==1-m))); prove("B8 a=0", I(a==0, eq==Or(x==0,x==2)))
prove("B8 0<a<1", I(And(a>0,a<1,rm,rp), eq==Or(x==1-m,x==1+m,x==1+p)))
prove("B8 a=1", I(And(a==1,rp), eq==Or(x==1,x==1+p))); prove("B8 a>1", I(And(a>1,rp), eq==(x==1+p)))
# B2: B=(-1,0),C=(1,0),A=(h,k)
import random
def circ(A,B,C,P):
    M=sp.Matrix([[X**2+Y**2,X,Y,1] for X,Y in(A,B,C,P)]); return sp.simplify(M.det())
for A in((Q(1,2),3),(Q(-2,3),1),(3,2)):
    B=(-1,0);C=(1,0); un=lambda P:(sqrt((P[0]-A[0])**2+(P[1]-A[1])**2)); b=un(B);c_=un(C)
    dx=(B[0]-A[0])/b+(C[0]-A[0])/c_; dy=(B[1]-A[1])/b+(C[1]-A[1])/c_
    P=(0, A[1]+dy*(-A[0]/dx)); chk(f"B2 on circle for A={A}", abs(sp.N(circ(A,B,C,P),40))<1e-30)
chk("B2 breaks when AB=AC: P=(0,0), A=(0,3)", circ((0,3),(-1,0),(1,0),(0,0))!=0)
print("BAD" if bad else "ALL OK")
