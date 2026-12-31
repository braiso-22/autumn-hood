# Genera el cesto de mimbre que Norma lleva a la espalda, vacio y con un trapo: blender -b --python fuentes/norma/cesto.py -- carpeta_de_salida
# Se apoya en z=0. Las medidas son las del modelo del encapuchado, que en el juego va a 1,3
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','encapuchado'))
from nucleo import *
MIMBRE,VARA,CORREA,TRAPO=lin('B98448'),lin('8A5A2E'),lin('5B3A26'),lin('7FA39A'); ALTO=.30; VUELTAS=11; VARAS=16
ancho=lambda u:.100+.052*ss(0,1,u)+.012*math.sin(math.pi*u) # panzudo y mas abierto por arriba
def mezcla(v,c,k): return [c*(1+k*random.uniform(-1,1)) for _ in v]
# trenzado: cada vuelta pasa por delante de una vara y por detras de la siguiente, y la de encima, al reves
paso=6; n=VUELTAS*paso+1; pts=[Vector((0,0,ALTO*i/(n-1))) for i in range(n)]; r=[ancho(i/(n-1)) for i in range(n)]
def bulto(i,t): q=(i%paso)/paso; return 1+.050*math.sin(VARAS/2*t+math.pi*(i//paso))*math.sin(math.pi*q)+.022*math.sin(math.pi*q)
v,f,uv=loft(pts,r,r,seg=96,radio=bulto); W=97
hondo=[.55+.62*min(max((Vector((p[0],p[1])).length/ancho(p[2]/ALTO)-.98)/.07,0),1) for p in v]; tono=[1+random.uniform(-.12,.12) for _ in range(VUELTAS+1)]
add('mimbre',v,f[:-2]+f[-2:-1],[MIMBRE*hondo[i]*tono[min(i//W//paso,VUELTAS)] for i in range(len(v))],uv) # sin la tapa de arriba
for k in range(VARAS):
    a=2*math.pi*k/VARAS+math.pi/VARAS; P=[Vector((ancho(u)*1.0*math.cos(a),ancho(u)*math.sin(a),ALTO*u)) for u in np.linspace(0,1.02,8)]; v,f,uv=loft(P,[.0065]*8,[.0065]*8,seg=8); add('mimbre',v,f,VARA,uv,grad=.2)
for z,g,fase in ((ALTO+.004,.0125,0),(ALTO+.004,.0125,math.pi),(.006,.011,0)): # el borde, de dos cordones retorcidos
    m=120; R=ancho(z/ALTO); P=[Vector(((R+.008*math.cos(9*t+fase))*math.cos(t),(R+.008*math.cos(9*t+fase))*math.sin(t),z+.008*math.sin(9*t+fase))) for t in [2*math.pi*i/m for i in range(m)]]
    v,f,uv=loft(P,[g]*m,[g]*m,ref=(0,0,1),seg=8,cerrado=True); add('mimbre',v,f,MIMBRE*.92,uv)
# el trapo, arrugado, asoma y cae un poco por fuera
def arruga(q,d): h=noise.noise(d*1.7)*.020; q=q*(1+h/.14); q.z=q.z*.5+(h*1.1); return q
v,f,uv=esfera((0,0,ALTO-.012),(.138,.138,.085),shape=arruga,nu=48,nv=30); add('trapo',v,f,TRAPO,[(p[0],p[1]) for p in v],grad=.35)
g=5; v=[];f=[]
for i in range(9):
    for j in range(g+1): u=i/8; a=-1.95+.62*(j/g-.5)*(1-.35*u); R=ancho(1)-.03+.055*ss(0,.35,u)-.02*ss(.4,1,u)+.008*math.sin(j*2.4+i*.6); v.append(Vector((R*math.cos(a),R*math.sin(a),ALTO+.022*math.sin(math.pi*min(u*1.6,1))-.135*ss(.2,1,u)-.012*(j%2)*u)))
for i in range(8):
    for j in range(g): a=i*(g+1)+j; f.append((a,a+1,a+g+2,a+g+1))
add('trapo',v,f,TRAPO*.95,[(p[0],p[2]) for p in v])
for l in (-1,1): # las correas, hasta los hombros
    P=[Vector((l*(.070+.012*math.sin(math.pi*u)),.100+.075*math.sin(math.pi*u),.05+.245*u)) for u in np.linspace(0,1,14)]; v,f,uv=loft(P,[.017]*14,[.006]*14,ref=(1,0,0),seg=10); add('correa',v,f,CORREA,uv)
exporta('cesto')
