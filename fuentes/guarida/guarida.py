# Genera la guarida de los bichos: blender -b --python fuentes/guarida/guarida.py -- carpeta_de_salida
# Un monticulo de tierra entre raices, con un agujero por el que cabe un escarabajo de 0,5 m. La boca mira hacia -Y
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','encapuchado'))
from nucleo import *
V=Vector; rnd=random.Random(8); TIERRA,MUSGO,HOYO,RAIZ,PIEDRA=lin('6E4E3C'),lin('5F7A45'),lin('0B0809'),lin('8E6243'),lin('9A93A0')
def nz(p,e): return noise.noise(V(p)*e)
BX,BZ=.36,.50 # medio ancho y alto de la boca
def boca(p): return 1-math.hypot(p.x/BX,max(p.z,0)/BZ) # mayor que cero, dentro de la boca
def monte(q,d): # se aplasta por delante, donde esta la boca, y se hunde hacia dentro en ella
    p=q*(1+.10*nz(d*1.7+V((3,0,0)),1)+.04*nz(d*5,1)); p.y=max(p.y,-.40+.10*(p.z/.6)**2)
    if d.y<0: p.y+=.42*ss(0,.22,boca(p))
    return p
v,f,uv=esfera((0,.12,0),(.92,.80,.74),nu=88,nv=56,shape=monte); v=[V((p.x,p.y,max(p.z,-.05))) for p in v]
def tono(p):
    if p.y<.1:
        b=boca(p)
        if b>0: return TIERRA*.55*(1-ss(0,.16,b))+HOYO*ss(0,.16,b)
    k=ss(.30,.62,p.z+.16*nz(p,4)); return (TIERRA*(1-k)+MUSGO*k)*(.72+.4*ss(0,.7,p.z))*(1+.3*nz(p,9))
add('tierra',v,f,[tono(p) for p in v],[(p.x+p.y,p.z) for p in v])
def raiz(P,R,seg=9): # curva suave y nudosa por los puntos
    P=[V(p) for p in P]; q,r=[],[]
    for i in range(len(P)-1):
        a,b,c,d=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,len(P)-1)]
        for k in range(6+(i==len(P)-2)): t=k/6; e=.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3); q.append(e); r.append((R[i]+(R[i+1]-R[i])*t)*(1+.16*nz(e,9)))
    v,f,uv=loft(q,r,r,ref=(.3,.9,.2),seg=seg,radio=lambda i,t: 1+.13*math.sin(3*t+i*.35)); add('madera',v,f,[RAIZ*(.55+.55*ss(-.05,.75,p.z))*(1+.25*nz(p,11)) for p in v],uv)
raiz([(-.66,-.52,-.06),(-.50,-.44,.16),(-.41,-.40,.40),(-.22,-.37,.60),(.05,-.36,.655),(.30,-.38,.56),(.44,-.42,.34),(.52,-.46,.12),(.74,-.60,-.06)],[.05,.075,.085,.09,.092,.085,.08,.07,.045]) # el arco de la boca
raiz([(.10,-.36,.66),(.02,-.20,.74),(-.10,.10,.80),(-.32,.42,.62),(-.60,.72,.20),(-.74,.86,-.06)],[.06,.075,.08,.075,.06,.04])
raiz([(-.18,-.36,.62),(-.42,-.18,.62),(-.72,.06,.40),(-.94,.20,.10),(-1.12,.22,-.06)],[.05,.065,.065,.055,.035])
raiz([(.24,-.37,.60),(.48,-.12,.60),(.74,.16,.40),(.92,.40,.12),(1.04,.56,-.06)],[.05,.065,.062,.05,.035])
raiz([(-.02,-.38,.66),(-.06,-.41,.56),(-.03,-.42,.47),(-.07,-.42,.40)],[.030,.026,.018,.008],7); raiz([(.17,-.39,.62),(.19,-.43,.53),(.16,-.43,.46)],[.024,.020,.007],7) # raicillas que cuelgan
for x,y,t in ((-.72,-.62,.12),(.66,-.70,.10),(-.52,-.74,.07),(.86,-.38,.14),(.50,-.80,.06),(-.95,-.20,.13)): q=V((rnd.random()*9,x,0)); v,f,uv=esfera((x,y,t*.35),(t,t*rnd.uniform(.8,1.1),t*.75),nu=14,nv=9,shape=lambda p,d: p*(1+.28*noise.noise(d*1.4+q))); add('piedra',v,f,PIEDRA*rnd.uniform(.75,1.05),uv,grad=.2)
exporta('guarida')
