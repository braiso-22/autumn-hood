# Genera la despensa y su hoja: blender -b --python fuentes/interior/despensa.py -- carpeta_de_salida [hoja]
# Con «hoja» saca una puerta suelta, con la bisagra en el origen y a media altura. Dandole media vuelta sirve para el otro lado
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
HOJA='hoja' in sys.argv; sys.argv=[a for a in sys.argv if a!='hoja']
from carpintero import *
rnd=random.Random(9); W,D,H=.60,.25,1.72; TABLA=lin('6A6055'); Z0,Z1=.20,1.58 # lo que tapan las hojas
if HOJA:
    w,h=W-.024,Z1-Z0-.01
    for k in range(3): caja('madera',(.004+w*(k+.5)/3,0,0),(w/3-.006,.026,h),tono(TABLA,rnd,.08),.008,grad=0)
    for z in (-h/2+.07,0,h/2-.07): caja('madera',(w/2+.004,-.018,z),(w-.01,.022,.095),tono(TABLA*.85,rnd,.05),.007,grad=0)
    for x in (.045,w-.04): caja('madera',(x,-.017,0),(.075,.020,h),tono(TABLA*.85,rnd,.05),.007,grad=0)
    for z in (-h/2+.07,h/2-.07): caja('metal',(.055,-.032,z),(.12,.010,.035),HIERRO,.004)
    v,f,uv=esfera((w-.045,-.052,0),(.026,.024,.026),nu=14,nv=9); add('metal',v,f,LATON,uv); tubo('metal',[(w-.045,-.02,0),(w-.045,-.05,0)],.010,LATON,8)
    exporta('hoja_de_despensa'); sys.exit()
for s in (-1,1): caja('madera',(s*(W-.02),0,H/2+.03),(.045,2*D,H-.08),tono(TABLA*.8,rnd)); caja('madera',(s*(W-.03),-D+.01,.05),(.09,.09,.12),OSCURA); caja('madera',(s*(W-.03),D-.05,.05),(.09,.09,.12),OSCURA)
for k in range(5): caja('madera',(-W+.12+k*.24,D-.015,H/2+.03),(.236,.025,H-.10),tono(OSCURA,rnd,.10),.005)
caja('madera',(0,-D+.02,.15),(2*W,.04,.11),TABLA*.8); caja('madera',(0,-D+.02,1.62),(2*W,.04,.10),TABLA*.8); caja('madera',(0,-.02,H),(2*W+.12,2*D+.10,.055),TABLA*.95,.018); caja('madera',(0,-.01,H-.045),(2*W+.06,2*D+.05,.04),TABLA*.7)
for z in (.20,.66,1.14): caja('madera',(0,.01,z),(2*W-.05,2*D-.06,.035),MADERA) # baldas
def tarro(x,y,z,r,h,c,tapa=True):
    torno('barro',x,y,[(z,r*.8),(z+.01,r),(z+h*.72,r),(z+h*.86,r*.75),(z+h,r*.78),(z+h+.002,r*.55)],tono(c,rnd))
    if tapa: torno('trapo',x,y,[(z+h*.84,r*.98),(z+h*.93,r*.86),(z+h*1.05,r*.76),(z+h*1.07,r*.1)],tono(lin('8F8676'),rnd,.2))
B=.02; z=1.158 # arriba, conservas; abajo, un saco y una cesta; en medio se deja hueco para el farolillo
for x,r,h,c in ((-.45,.065,.17,lin('5E4038')),(-.30,.055,.14,lin('82705A')),(-.16,.06,.19,lin('5D6052')),(.16,.065,.15,lin('82705A')),(.31,.055,.18,lin('5E4038')),(.45,.06,.14,CREMA)): tarro(x,B,z,r,h,c)
z=.678
for x,r,h,c in ((-.46,.065,.20,CREMA),(.43,.075,.16,BARRO)): tarro(x,B+.04,z,r,h,c,False)
v,f,uv=esfera((-.28,B,.36),(.18,.15,.17),nu=22,nv=14,shape=lambda p,d:V((p.x*(1-.25*max(d.z,0)),p.y,max(p.z,-.14)))*(1+.05*noise.noise(d*2.3))); add('trapo',v,f,lin('857A68'),uv,grad=.3); tubo('trapo',[(-.28,B,.49),(-.27,B,.55),(-.25,B-.02,.60)],[.060,.030,.065],lin('857A68')); aro('madera',(-.27,B,.545),.036,.010,OSCURA)
torno('madera',.26,B,[(.218,.12),(.23,.15),(.33,.175),(.345,.18),(.342,.160),(.30,.15)],CLARA) # cesta con castanas
for k in range(14): a=rnd.uniform(0,6.28); q=rnd.uniform(0,.12); v,f,uv=esfera((.26+q*math.cos(a),B+q*math.sin(a),.335+.04*(1-q/.12)),(.036,.034,.030),nu=10,nv=7); add('barro',v,f,tono(lin('4E3529'),rnd,.2),uv)
exporta('despensa')
