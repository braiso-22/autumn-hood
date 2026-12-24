# Piezas de carpinteria para el interior de la casita: tablas, patas y tornos con el canto matado. Lo usan los demas guiones de esta carpeta
# Los colores son los de una casa vieja: madera agrisada, hierro, barro y lienzo crudo. Nada pintado
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','encapuchado'))
from nucleo import *
V=Vector; MADERA,OSCURA,CLARA,HIERRO,LATON,YESO,BARRO,CREMA=(lin(h) for h in ('6F6459','4B433C','867A6C','35343A','8A7A58','5F5850','7A6A60','A9A092'))
def tono(c,rnd,k=.12): return c*rnd.uniform(1-k,1+k)
def caja(m,c,s,col,r=.012,M=None,grad=.12): # c: centro; s: lados; r: canto matado; M: giro alrededor del centro
    if m=='madera': # la veta va a lo largo: cada direccion es una pieza, con su material
        q=[abs((M@V([x if k==i else 0 for k in range(3)]) if M else V([x if k==i else 0 for k in range(3)]))[e]) for i,x in enumerate(s) if x==max(s) for e in range(3)][:3]; m={0:'madera_x',1:'madera_z',2:'madera'}[q.index(max(q))]
    h=[x/2 for x in s]; r=min(r,min(h)*.6); v=[]; idx={}; f=[]
    for sx in (-1,1):
        for sy in (-1,1):
            for sz in (-1,1):
                for e in range(3): p=[(h[k]-(0 if k==e else r))*q for k,q in enumerate((sx,sy,sz))]; idx[sx,sy,sz,e]=len(v); v.append(V(p))
    S=(-1,1)
    for e in range(3): # caras
        a,b=[k for k in range(3) if k!=e]
        for s0 in S:
            q=[]
            for sa,sb in ((-1,-1),(1,-1),(1,1),(-1,1)): t=[0,0,0]; t[e]=s0; t[a]=sa; t[b]=sb; q.append(idx[(*t,e)])
            f.append(q)
        for sa in S: # aristas paralelas a e
            for sb in S:
                q=[]
                for se,k in ((-1,a),(1,a),(1,b),(-1,b)): t=[0,0,0]; t[e]=se; t[a]=sa; t[b]=sb; q.append(idx[(*t,k)])
                f.append(q)
    f+=[[idx[x,y,z,e] for e in range(3)] for x in S for y in S for z in S]
    for q in f: # todas hacia fuera
        p=[v[i] for i in q]; n=(p[1]-p[0]).cross(p[2]-p[0])
        if n.dot(sum(p,V((0,0,0))))<0: q.reverse()
    v=[V(c)+(M@p if M else p) for p in v]; add(m,v,f,col,grad=grad)
def torno(m,x,y,perfil,col,seg=18,grad=.1): v,f,uv=loft([V((x,y,z)) for z,_ in perfil],[r for _,r in perfil],[r for _,r in perfil],seg=seg); add(m,v,f,col,uv,grad=grad)
def tubo(m,P,R,col,seg=10,ref=(.3,.9,.2)): v,f,uv=loft([V(p) for p in P],R if isinstance(R,list) else [R]*len(P),R if isinstance(R,list) else [R]*len(P),ref=ref,seg=seg); add(m,v,f,col,uv)
def aro(m,c,r,g,col,eje='Z',seg=20):
    q=lambda a: V(c)+(V((r*math.cos(a),r*math.sin(a),0)) if eje=='Z' else V((r*math.cos(a),0,r*math.sin(a)))); v,f,uv=loft([q(2*math.pi*k/seg) for k in range(seg)],[g]*seg,[g]*seg,ref=(0,0,1) if eje=='Z' else (0,1,0),seg=7,cerrado=True); add(m,v,f,col,uv)
def giro(a,e='Z'): return Matrix.Rotation(math.radians(a),3,e)
