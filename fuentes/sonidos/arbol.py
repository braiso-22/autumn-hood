# Genera los sonidos de patear un arbol: el golpe en el tronco (madera.wav) y las hojas que se agitan y caen (hojas_de_arbol.wav): python3 fuentes/sonidos/arbol.py carpeta_de_salida
# El tronco es macizo: un toc corto y redondo, sin el hueco de la puerta. Las hojas, un par de sacudidas y luego unas pocas sueltas. Los dos con el eco del bosque de los pasos
import sys; sys.dont_write_bytecode=True
from pasos import *
un=lambda x: x/np.sqrt((x**2).mean())
def bosque(x,eco): return en_el_claro(np.random.default_rng(4),x,eco,tarda=.040,dura=.60,agudo=3200)

azar=np.random.default_rng(31); n=int(.35*FS); t=np.arange(n)/FS; x=np.zeros(n)
for f,peso,cola in ((104,1.,.050),(171,.9,.038),(283,.55,.026),(437,.30,.017),(690,.14,.010)): x+=peso*np.exp(-t/cola)*np.sin(2*np.pi*f*t*(1+.06*np.exp(-t/.010)))
x+=.10*un(filtra(azar.standard_normal(n),'band',[500,2600]))*np.exp(-t/.007) # la suela contra la corteza
x*=np.minimum(t/.0015,1)*np.clip((t[-1]-t)/.05,0,1); x*=.9/np.abs(x).max()
guarda(sys.argv[1]+'/madera.wav',bosque(x,-12))

azar=np.random.default_rng(17); n=int(1.3*FS); t=np.arange(n)/FS; x=np.zeros(n)
for q,v in ((.02,1.),(.26,.6),(.50,.32)): # la copa va y viene
    x+=v*un(filtra(rosa(azar,n),'band',[800,7000]))*soplo(t,q,.035,.085)*np.clip(1+.45*un(filtra(azar.standard_normal(n),'low',34)),.15,2.2)
for i in range(20): # hojas sueltas, cada vez menos
    q=.15+azar.beta(1.1,1.9)*.95; k=azar.uniform(.7,1.4); x+=azar.uniform(.06,.22)*un(filtra(azar.standard_normal(n),'band',[1500*k,5200*k]))*soplo(t,q,.004,azar.uniform(.010,.026))
x*=np.clip((t[-1]-t)/.2,0,1); x*=.65/np.abs(x).max()
guarda(sys.argv[1]+'/hojas_de_arbol.wav',bosque(x,-10))
