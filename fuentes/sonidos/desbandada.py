# Genera los sonidos de los castañitos que se van volando: el zumbido de sus alas, en bucle (alas.wav), y el matorral del que salen (matorral.wav): python3 fuentes/sonidos/desbandada.py carpeta_de_salida
# El zumbido es de escarabajo gordo: grave, aspero y a trompicones. El matorral, hojas que se agitan a sacudidas, con el eco del bosque de los pasos
import sys; sys.dont_write_bytecode=True
from pasos import *
un=lambda x: x/np.sqrt((x**2).mean())
def redondo(x,a,b): F=np.fft.rfft(x); f=np.fft.rfftfreq(x.size,1/FS); F[(f<a)|(f>b)]=0; return np.fft.irfft(F,x.size) # filtra sin que se note donde se repite

azar=np.random.default_rng(11); dur=2.; n=int(dur*FS); t=np.arange(n)/FS # todo da vueltas enteras en estos dos segundos
fase=2*np.pi*(86*t)+1.1*np.sin(2*np.pi*3*t/dur)+.5*np.sin(2*np.pi*7*t/dur+1)
x=sum(np.sin(k*fase+.7*k*k)/k**.9 for k in range(1,15)) # el aleteo
x*=1+.35*np.sin(2*np.pi*11*t/dur)*np.sin(2*np.pi*3*t/dur) # a trompicones
aire=un(redondo(azar.standard_normal(n),400,4200))*(.5+.5*np.sin(fase))**2 # el aire que mueve en cada batida
x=redondo(.75*un(x)+.55*aire,70,5000); x*=.4/np.abs(x).max(); guarda(sys.argv[1]+'/alas.wav',x)

azar=np.random.default_rng(23); n=int(1.*FS); t=np.arange(n)/FS; x=np.zeros(n)
for q,v in ((.0,.55),(.13,.7),(.27,.6),(.42,1.)): # tres sacudidas y, a la cuarta, sale
    x+=v*un(filtra(rosa(azar,n),'band',[700,7000]))*soplo(t,q,.022,.07 if v<1 else .14)*np.clip(1+.5*un(filtra(azar.standard_normal(n),'low',34)),.15,2.3)
for i in range(22): # hojas sueltas
    q=azar.uniform(0,.75); k=azar.uniform(.7,1.4); x+=azar.uniform(.08,.3)*un(filtra(azar.standard_normal(n),'band',[1500*k,5200*k]))*soplo(t,q,.004,azar.uniform(.010,.028))
x*=np.clip((t[-1]-t)/.2,0,1); x*=.3/np.abs(x).max()
guarda(sys.argv[1]+'/matorral.wav',en_el_claro(np.random.default_rng(4),x,-10,tarda=.040,dura=.60,agudo=3200))
