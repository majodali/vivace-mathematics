"""Compares answers found by operations with SymPy.

    soak.exe 101 50 problems > answers.txt
    python compare.py answers.txt

At each of 14 values of a, the real solutions are worked out here from a polynomial
(squaring away the root, and trying each in the question) and set against the case
of the answer that holds there. Needs SymPy. Run by hand, not by `dune test`.
"""
import sys, re, random, mpmath as mp
import sympy as sp
x,a,s=sp.symbols('x a s')
mp.mp.dps=30
def conv(t):
    t=t.strip()
    t=re.sub(r'(\d)\s*(?=[a-z(])',r'\1*',t)           # 2x, 2 (x)
    t=re.sub(r'(?<![a-z])([xa])\s*(?=[(])',r'\1*',t)
    t=re.sub(r'(?<![a-z])([xa]) (?=[a-z\d])',r'\1*',t)
    t=re.sub(r'\)\s*(?=[(a-z\d])',')*',t)
    t=re.sub(r'(\d|\*|^)\s*\*',r'\1*',t)
    return t.replace('^','**')
def E(t): return sp.sympify(conv(t),locals=dict(x=x,a=a,sqrt=sp.Function('R')))
def ev(e,env):
    if e.func==sp.Function('R'):
        v=ev(e.args[0],env)
        if v is None: return None
        if abs(v)<mp.mpf(10)**-22: v=mp.mpf(0)
        if v<0: return None
        return mp.sqrt(v)
    if e.is_Symbol: return env[e]
    if e.is_Rational: return mp.mpf(e.p)/e.q
    vs=[ev(z,env) for z in e.args]
    if any(v is None for v in vs): return None
    if e.is_Add: return mp.fsum(vs)
    if e.is_Mul: return mp.fprod(vs)
    if e.is_Pow:
        if abs(vs[0])<mp.mpf(10)**-20 and vs[1]<0: return None
        return vs[0]**vs[1]
    raise Exception(e)
def cond(c,env):
    c=c.strip()
    if c=='true': return True
    r=True
    for part in c.split(' and '):
        m=re.match(r'(.*?)\s(<=|>=|!=|=|<|>)\s(.*)$',part); l,o,q=m.groups()
        p=ev(E(l),env); w=ev(E(q),env)
        if p is None or w is None: return False
        d=p-w; z=abs(d)<mp.mpf(10)**-15
        r=r and {'=':z,'!=':not z,'<':d<0 and not z,'<=':d<0 or z,'>':d>0 and not z,'>=':d>0 or z}[o]
    return r
bad=n=openn=0; checks=0
R=sp.Function('R')
for line in open(sys.argv[1]):
    line=line.rstrip()
    if line.startswith(('OPEN','UNREAD','BROKEN')): openn+=1; print(line[:200]); continue
    q,ans=line.split(' | ',1); n+=1
    l,r=q.split(' = '); f=E(l)-E(r)
    cells=[c.split(' : ',1) if ' : ' in c else [c.replace(' :','').strip(),''] for c in ans.split(' ; ')]
    for av in [sp.Rational(k) for k in ('0','1','-1','2','-2','3','1/2','-1/2','7/3','-9','5','-3/7','10','-25')]:
        g=f.subs(a,av); env={a:mp.mpf(av.p)/av.q}
        roots=[z for z in g.atoms(sp.Function) if z.has(x)]
        h=sp.together(g.subs({z:s for z in roots})); num=sp.numer(h)
        num=num.replace(R,sp.sqrt)
        if roots: num=sp.resultant(sp.expand(num),s**2-roots[0].args[0],s)
        num=sp.expand(num)
        everything=(num==0)
        true=[]
        if not everything and num.has(x):
            for z in sp.Poly(num,x).sqf_part().nroots(n=25,maxsteps=500):
                z=mp.mpmathify(z)
                if abs(mp.im(z))<mp.mpf(10)**-9:
                    zz=mp.re(z)
                    # polish exact small rationals
                    rr=sp.nsimplify(sp.Float(str(zz),20),rational=True,tolerance=1e-10); 
                    if abs(mp.mpf(rr.p)/rr.q-zz)<1e-9 and rr.q<1000: zz=mp.mpf(rr.p)/rr.q
                    v=ev(f,{**env,x:zz})
                    if v is not None and abs(v)<mp.mpf(10)**-6 and not any(abs(zz-t)<1e-7 for t in true): true.append(zz)
        hit=[c for c in cells if cond(c[0],env)]
        checks+=1
        if len(hit)!=1: bad+=1; print('CELLS',q,av,hit); continue
        sol=hit[0][1].strip()
        if 'every' in sol or everything:
            if everything != ('every' in sol) and not (everything and sol==''): bad+=1; print('EVERY',q,av,sol)
            continue
        got=[]
        for t in [t for t in sol.split(' , ') if t.strip()]:
            v=ev(E(t),env)
            if v is None: bad+=1; print('NOVALUE',q,av,t); break
            if not any(abs(v-g)<1e-7 for g in got): got.append(v)
        if len(got)!=len(true) or any(not any(abs(g-t)<1e-6 for t in true) for g in got):
            bad+=1; print('DIFFER',q,'a=',av,'tool',[mp.nstr(g,8) for g in got],'sympy',[mp.nstr(t,8) for t in true])
print(n,'answers,',checks,'checks,',bad,'bad,',openn,'not solved')
