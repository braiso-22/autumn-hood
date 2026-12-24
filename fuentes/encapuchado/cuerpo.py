# Cuerpo base. Unidad: 1 cabeza = .40 m. Piernas .5 cabezas, torso 1, cuello pequeno, cabeza 1
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from nucleo import *
K=.40; Z_CADERA,Z_HOMBRO,Z_MENTON=.5*K,1.5*K,1.5*K+.020
PIEL='E4AE8A'; BASE='9A917F'
ALTO=.355 # cabeza achatada: baja la coronilla, la barbilla no se mueve
HC=Vector((0,0,Z_MENTON+ALTO/2)); CORTE=.172
# media anchura, media profundidad, cilindro (2 = esfera; mas alto = paredes mas rectas)
ANCHO,FONDO,CIL=.160,.174,2.35
def sup(d): # perfil entre esfera y cilindro, con los laterales algo recortados
    c=math.hypot(d.x,d.y); k=(c**CIL+abs(d.z)**CIL)**(-1/CIL); x=d.x*k*ANCHO*1.05; x=x/(1+(abs(x)/ANCHO)**9)**(1/9)
    return Vector((x,d.y*k*FONDO,d.z*k*ALTO/2))
def cara(W=2048,H=1024):
    u=(np.arange(W)+.5)/W; vv=(np.arange(H)+.5)/H; A,E=np.meshgrid((u-.5)*2*np.pi,(vv-.5)*np.pi); A=A*np.cos(E*.85); rng=np.random.default_rng(3)
    img=np.broadcast_to(srgb(PIEL),(H,W,3)).copy()
    def mancha(ax,ey,rx,ry,col,f): nonlocal img; b=(f*np.exp(-(((A-ax)/rx)**2+((E-ey)/ry)**2)))[...,None]; img=img*(1-b)+srgb(col)*b
    for s in (-1,1): mancha(s*.52,-.56,.20,.13,'C9785E',.38)                       # mejillas algo rojas
    mancha(0,-.63,.10,.05,'B87558',.30)                                            # sombra bajo la nariz
    for s in (-1,1):                                                                # tizne: manchas y motas
        for _ in range(26): mancha(s*(.56+rng.normal(0,.095)),-.56+rng.normal(0,.055),rng.uniform(.008,.032),rng.uniform(.006,.022),'70452F',rng.uniform(.2,.55))
    x=A/.105; y=-.775-.030*x*x; g=.0125*np.sqrt(np.clip(1-np.abs(x)**3,0,1)); m=(np.clip(.5-(np.abs(E-y)-g)/.006,0,1)*(np.abs(x)<1))[...,None]
    return np.clip(img*(1-m)+srgb('5C2E22')*m,0,1)
grupo('cabeza')
v,f,uv=esfera(HC,(1,1,1),nu=72,nv=44,shape=lambda q,d: sup(d)); add('cabeza',v,f,np.ones(3),uv)
SK=lin(PIEL); d=dirh(0,-.52); v,f,uv=esfera(HC+sup(d)*1.0+Vector((0,-.004,0)),(.0200,.0178,.0136),None,28,18); add('piel',v,f,lin('CF8566'),grad=.12) # nariz achatada por arriba y por abajo
# cuello, torso y piernas
grupo('cuello')
v,f,uv=loft([(0,.006,z) for z in np.linspace(Z_HOMBRO-.05,Z_MENTON+.04,6)],[.0372,.0312,.0288,.0282,.0294,.0336],[.0336,.0288,.0270,.0264,.0276,.0312],seg=26); add('piel',v,f,SK*.93,uv)
PT=[(.175,.004),(.182,.060),(.20,.096),(.24,.113),(.30,.117),(.38,.111),(.46,.101),(.53,.091),(.565,.078),(.588,.058),(.602,.034),(.606,.002)]
def rt(z): return float(np.interp(z,[p[0] for p in PT],[p[1] for p in PT]))
v,f,uv=loft([(0,0,z) for z,_ in PT],[r for _,r in PT],[r*.84 for _,r in PT],seg=36); add('base',v,f,lin(BASE),uv,grad=.08)
PX=.070
def pie(s,infla=0.,col=SK,mat='piel',seg=26,radio=None):
    pts=[(0,.004,.215),(0,.004,.17),(0,.004,.125),(0,.004,.085),(0,.001,.060),(0,-.010,.042),(0,-.030,.035),(0,-.050,.030),(0,-.070,.027),(0,-.084,.025),(0,-.092,.023)]
    a=[.020,.040,.035,.032,.032,.034,.036,.037,.035,.027,.009]; b=[.024,.042,.036,.033,.032,.031,.029,.027,.024,.018,.006]; return pts,a,b
for s in (-1,1):
    grupo('pierna'+'DI'[s>0]); pts,a,b=pie(s); M=Matrix.Rotation(s*.22,3,'Z'); P=[Vector((s*PX,0,0))+M@Vector(p) for p in pts]
    v,f,uv=loft(P,a,b,seg=26); v=[Vector((p.x,p.y,max(p.z,.0))) for p in v]; add('piel',v,f,SK,uv,grad=.05)
    v,f,uv=esfera((s*(PX-.002),.014,.032),(.030,.030,.028),None,20,14); add('piel',v,f,SK,uv)
# brazos y manos sencillas
def brazo_pt(s,t): A,B=Vector((.070,.004,.562)),Vector((.166,-.030,.290)); p=A.lerp(B,t)+Vector((.012*math.sin(math.pi*t),0,0)); return Vector((s*p.x,p.y,p.z))
for s in (-1,1):
    grupo('brazo'+'DI'[s>0]); tt=[-.02,.02,.10,.3,.5,.7,.80,.86,.91,.955,.985,1.0]; a=[.006,.027,.035,.034,.031,.028,.027,.032,.034,.029,.018,.003]
    v,f,uv=loft([brazo_pt(s,t) for t in tt],a,[q*.82 for q in a],ref=(0,1,0),seg=20); add('piel',v,f,SK,uv,grad=.05)
    v,f,uv=esfera(brazo_pt(s,.86)+Vector((-s*.006,-.028,-.004)),(.012,.014,.019),Matrix.Rotation(.5,3,'X'),14,10); add('piel',v,f,SK,uv)
