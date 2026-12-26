# Genera la pedorreta que hace el ultimo castañito antes de irse: python3 fuentes/sonidos/pedorreta.py carpeta_de_salida
# Unos labios que se abren de golpe muchas veces por segundo y sueltan aire: empieza tensa y aguda, se va aflojando y acaba a trompicones
import sys; sys.dont_write_bytecode=True
from pasos import *
un=lambda x: x/np.sqrt((x**2).mean())
azar=np.random.default_rng(17); dur=.95; n=int(dur*FS); t=np.arange(n)/FS; x=np.zeros(n); q=.01
while q<dur-.08:
    u=q/dur; f=(118-58*u**.8+13*np.sin(2*np.pi*4.3*q))*azar.uniform(.9,1.1) # aberturas por segundo
    k=int(q*FS); m=int(.022*FS); s=np.arange(m)/FS; v=azar.uniform(.7,1.)*min(q/.03,1)*(1-.45*u)
    x[k:k+m]+=v*(np.exp(-s*330)*np.sin(2*np.pi*(250-60*u)*s)+.55*np.exp(-s*260)*azar.standard_normal(m))[:n-k] # cada una, un plop con su soplido
    q+=1/f*(azar.uniform(1.2,2.1) if u>.72 else 1)
aire=un(filtra(rosa(azar,n),'band',[900,4500]))*soplo(t,0,.02,.6)*.05
x=1.0*un(filtra(x,'band',[130,900]))+.55*un(filtra(x,'band',[900,2600]))+.3*un(filtra(x,'band',[2600,6000]))+aire # la boca
x=np.tanh(.6*x)*np.clip((dur-t)/.06,0,1); x*=.5/np.abs(x).max()
guarda(sys.argv[1]+'/pedorreta.wav',en_el_claro(np.random.default_rng(4),x,-14,tarda=.040,dura=.60,agudo=3200))
