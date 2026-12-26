# Genera el farolillo de los caminos: blender -b --python fuentes/farolillo/farolillo.py -- carpeta_de_salida
# Un palo clavado entre piedras, con el mismo farol que cuelga junto a la puerta de la casita
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','encapuchado')); sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
from nucleo import *
import mastil
V=Vector; rnd=random.Random(4); MADERA,METAL,LUZ,PIEDRA=lin('7A5438'),lin('55504E'),lin('FFD27A'),lin('9A93A0')
def palo(P,R,c,m=1): # m: en cuantos trozos se parte cada tramo, para que se doble en curva
    e=lambda L: [L[i]+(L[i+1]-L[i])*(j/m) for i in range(len(L)-1) for j in range(m)]+[L[-1]]; P,R=e([V(p) for p in P]),e(R); v,f,uv=loft(P,R,R,ref=(0,1,0),seg=10,radio=lambda i,t: 1+.10*math.sin(3*t+i/m*.8)); add('madera',v,f,c,uv,grad=.25)
grupo('palo'); palo([(0,0,-.15),(.012,0,.25),(-.015,.01,.60),(.012,0,.95),(0,0,1.28),(.01,0,1.50)],[.058,.054,.048,.045,.042,.030],MADERA,4)
grupo('farol') # todo esto va con la punta
palo([(-.10,0,1.33),(.08,0,1.37),(.26,0,1.38),(.40,0,1.35)],[.020,.028,.026,.018],MADERA*.95) # el brazo
palo([(0,0,1.08),(.10,0,1.22),(.20,0,1.36)],[.016,.018,.015],MADERA*.85) # la riostra
X,Z=.36,1.02 # de donde cuelga el farol y su centro
def aro(c,r,g): v,f,uv=loft([V((c[0]+r*math.cos(a),c[1],c[2]+r*math.sin(a))) for a in [2*math.pi*k/14 for k in range(14)]],[g]*14,[g]*14,ref=(0,1,0),seg=7,cerrado=True); add('metal',v,f,METAL,uv)
def torno(perfil,c,seg=14): v,f,uv=loft([V((X,0,z)) for z,_ in perfil],[r for _,r in perfil],[r for _,r in perfil],ref=(1,0,0),seg=seg); add(c[0],v,f,c[1],uv)
aro((X,0,1.325),.045,.007); aro((X,0,1.245),.040,.007)
torno([(Z+.105,.160),(Z+.125,.155),(Z+.185,.075),(Z+.200,.034),(Z+.212,.030)],('metal',METAL))
torno([(Z-.135,.060),(Z-.130,.098),(Z-.095,.100),(Z-.088,.085)],('metal',METAL))
v,f,uv=esfera((X,0,Z+.01),(.092,.092,.112),nu=20,nv=12); add('luz',v,f,LUZ,uv)
for k in range(4): a=math.pi/4+k*math.pi/2; c,s=math.cos(a),math.sin(a); v,f,uv=loft([V((X+.094*c,.094*s,Z-.10)),V((X+.112*c,.112*s,Z)),V((X+.120*c,.120*s,Z+.11))],[.0065]*3,[.0065]*3,ref=(0,0,1) if abs(c)<.01 else (-s,c,0),seg=6); add('metal',v,f,METAL,uv)
grupo('piedras')
for k in range(7): # piedras que lo sujetan
    a=2*math.pi*k/7+rnd.uniform(-.2,.2); r=rnd.uniform(.12,.17); t=rnd.uniform(.065,.105); q=V((rnd.random()*9,k,0)); v,f,uv=esfera((r*math.cos(a),r*math.sin(a),t*.35),(t,t*rnd.uniform(.8,1.1),t*.8),nu=14,nv=9,shape=lambda p,d: p*(1+.28*noise.noise(d*1.4+q))); add('piedra',v,f,PIEDRA*rnd.uniform(.8,1.1),uv,grad=.2)
TRAMOS=(.15,.38,.61,.84) # donde se dobla: por encima de las piedras y por debajo del farol
def peso(name,g,p): return mastil.peso(TRAMOS,{'palo':p[2],'farol':9,'piedras':-9}[g])
exporta('farolillo',rig=mastil.huesos(TRAMOS),peso=peso)
