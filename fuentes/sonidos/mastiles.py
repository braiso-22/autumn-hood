# Genera lo que suena al patear lo que va en un palo: python3 fuentes/sonidos/mastiles.py carpeta_de_salida
# El buzon, una caja de chapa hueca: buzon.wav y buzon_fuerte.wav, con la puertecilla que traquetea. El farolillo, un golpe en el palo y el farol que baila en su gancho: farolillo.wav y farolillo_fuerte.wav
# Fuertes, ademas, cruje el palo al doblarse. Nada agudo que resuene, que sonaba a estrellitas
import sys; sys.dont_write_bytecode=True
from pasos import *
un=lambda x: x/np.sqrt((x**2).mean())
azar=np.random.default_rng(48)
def nada(dur): return np.zeros(int(dur*FS))
def modos(dur,lista,baja=0.,cae=.02): t=np.arange(int(dur*FS))/FS; g=t+baja*cae*(1-np.exp(-t/cae)); return sum(p*np.sin(2*np.pi*f*g+azar.uniform(0,.6))*np.exp(-t/d) for f,p,d in lista)*np.minimum(t/.0012,1)
def roce(dur,a,b,cola): t=np.arange(int(dur*FS))/FS; return un(filtra(azar.standard_normal(len(t)),'band',[a,b]))*np.exp(-t/cola)*np.minimum(t/.0008,1)
def pon(x,y,cuando,v=1.): i=int(cuando*FS); k=min(len(y),len(x)-i); x[i:i+k]+=y[:k]*v
def acaba(nombre,x,nivel): x=x*np.clip((len(x)-np.arange(len(x)))/(.12*FS),0,1); x*=nivel/np.abs(x).max(); guarda(f'{sys.argv[1]}/{nombre}.wav',x); print(f'{nombre}.wav {len(x)/FS:.2f} s, rms {np.sqrt((x**2).mean()):.3f}')
def palo(f,cola): return modos(.4,((f,1.,cola),(f*1.71,.7,cola*.6),(f*2.9,.4,cola*.35)),.12)+.18*roce(.4,400,2300,.007)
def chapa(f,cola): # muchos tonos desafinados y juntos, que se apagan pronto: una lata, no una campana
    s=[(f*k*azar.uniform(.96,1.04),1/(1+k*.55),cola/(1+k*.35)) for k in (1,1.07,1.63,2.1,2.24,2.9,3.4,4.1,4.9,5.7)]; return modos(.8,s,.06)+.20*roce(.8,500,2600,.012)
def traqueteo(x,desde,veces,v,cada,f): # hierro contra hierro, sordo y cada vez menos
    q=desde
    for k in range(veces): pon(x,modos(.2,((f*azar.uniform(.93,1.07),1.,.016),(f*1.57,.6,.011),(f*2.3,.3,.007)))+.16*roce(.2,700,2600,.005),q,v*(.80**k)*azar.uniform(.65,1.1)); q+=cada*azar.uniform(.75,1.3)
def crujido(dur,a,b): # la madera cede a tirones, cada vez mas despacio, y cada tiron hace sonar la veta
    x=nada(dur+.1); q=0
    while q<dur: f=q/dur; pon(x,modos(.06,((520*azar.uniform(.9,1.1),1.,.008),(870*azar.uniform(.9,1.1),.7,.006),(1420,.3,.004)))+.25*roce(.06,500,2400,.004),q,math.sin(math.pi*min(f*1.15+.08,1))*azar.uniform(.5,1.)); q+=1/(a+(b-a)*f)*azar.uniform(.8,1.2)
    return x
import math
x=nada(.6); pon(x,chapa(205,.075),0); pon(x,palo(150,.03),0,.5); traqueteo(x,.07,2,.14,.07,430); acaba('buzon',x,.60)
x=nada(1.3); pon(x,chapa(152,.15),0); pon(x,palo(105,.06),0,.8); traqueteo(x,.08,8,.42,.075,400); pon(x,crujido(.34,95,38),.05,.50); acaba('buzon_fuerte',x,.90)
x=nada(.6); pon(x,palo(172,.045),0); traqueteo(x,.07,3,.20,.085,540); acaba('farolillo',x,.58)
x=nada(1.4); pon(x,palo(118,.08),0); pon(x,modos(.4,((62,1.,.07),)),0,.6); traqueteo(x,.09,9,.42,.095,500); pon(x,crujido(.42,90,32),.05,.60); acaba('farolillo_fuerte',x,.88)
