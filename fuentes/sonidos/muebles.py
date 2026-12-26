# Genera lo que suena al patear los muebles de la casa: python3 fuentes/sonidos/muebles.py carpeta_de_salida
# La cocina es de hierro hueco: cacerola.wav, floja, y pong.wav, fuerte y con mucha cola. La despensa, una caja de madera: despensa.wav y despensa_fuerte.wav, con las puertas que traquetean. La mesa, una tabla con cuatro patas que dan contra el suelo: mesa.wav y mesa_fuerte.wav. Sin loza, que tintineaba como estrellitas
# Aparte, puertas.wav y patas.wav, lo que se oye en la despensa y en la mesa cuando tiembla la casa
import sys; sys.dont_write_bytecode=True
from pasos import *
un=lambda x: x/np.sqrt((x**2).mean())
azar=np.random.default_rng(23)
def nada(dur): return np.zeros(int(dur*FS))
def modos(dur,lista,baja=0.,cae=.02): # suma de tonos que se apagan: (frecuencia, peso, cola). Al golpear fuerte empiezan un poco mas agudos
    t=np.arange(int(dur*FS))/FS; g=t+baja*cae*(1-np.exp(-t/cae)); return sum(p*np.sin(2*np.pi*f*g+azar.uniform(0,.6))*np.exp(-t/d) for f,p,d in lista)*np.minimum(t/.0012,1)
def roce(dur,a,b,cola): t=np.arange(int(dur*FS))/FS; return un(filtra(azar.standard_normal(len(t)),'band',[a,b]))*np.exp(-t/cola)*np.minimum(t/.0008,1)
def pon(x,y,cuando,v=1.): i=int(cuando*FS); k=min(len(y),len(x)-i); x[i:i+k]+=y[:k]*v
def cuarto(x,eco): # una habitacion pequena con las paredes de ladrillo
    n=int(.32*FS); t=np.arange(n)/FS; h=filtra(azar.standard_normal(n)*np.exp(-t/.055)*(t>.006),'band',[200,3800]); h/=np.sqrt((h**2).sum()); y=fftconvolve(x,h); y*=np.sqrt((x**2).sum()/(y**2).sum())*10**(eco/20); y[:len(x)]+=x; return y
def acaba(nombre,x,nivel,eco=-13): x=x*np.clip((len(x)-np.arange(len(x)))/(.25*FS),0,1); x=cuarto(x,eco); x*=np.clip((len(x)-np.arange(len(x)))/(.06*FS),0,1); x*=nivel/np.abs(x).max(); guarda(f'{sys.argv[1]}/{nombre}.wav',x); print(f'{nombre}.wav {len(x)/FS:.2f} s, rms {np.sqrt((x**2).mean()):.3f}')
def tablazo(f,cola): return modos(.4,((f,1.,cola),(f*1.62,.8,cola*.7),(f*2.7,.45,cola*.45),(f*4.3,.22,.012)),.10)+.16*roce(.4,500,2600,.008)
def traqueteo(x,desde,veces,v,cada): # dos hojas de madera que baten contra el marco
    q=desde
    for k in range(veces): pon(x,modos(.2,((310*azar.uniform(.93,1.07),1.,.018),(560,.6,.012),(930,.35,.008)))+.20*roce(.2,900,4200,.006),q,v*(.84**k)*azar.uniform(.65,1.1)); q+=cada*azar.uniform(.7,1.35)

# el cazo y la tetera que hay encima suenan a cacerola
x=nada(.9); pon(x,modos(.9,((392,1.,.13),(655,.75,.16),(1043,.6,.11),(1587,.35,.07),(2290,.2,.04),(397,.6,.12)),.03)+.14*roce(.9,900,5000,.006),0)
pon(x,modos(.5,((820,1.,.06),(1420,.6,.05),(2350,.3,.03))),.075,.20); pon(x,modos(.5,((835,1.,.05),(1450,.6,.04))),.150,.10); acaba('cacerola',x,.70)
# la chapa entera: grave, con dos tonos casi iguales que se baten y hacen la ooo
x=nada(2.4); pon(x,modos(2.4,((118,1.,.62),(119.7,.8,.70),(187,.85,.50),(284,.62,.40),(286.4,.45,.42),(417,.42,.26),(603,.28,.17),(905,.18,.10),(1390,.10,.06)),.10,.03)+.22*roce(2.4,250,2400,.014),0)
for q,v in ((.09,.16),(.17,.11),(.24,.07),(.33,.05)): pon(x,modos(.5,((610*azar.uniform(.97,1.03),1.,.035),(1040,.5,.020))),q,v) # el cazo salta encima
acaba('pong',np.tanh(1.3*x/np.abs(x).max()),.95,-15)
x=nada(.5); pon(x,tablazo(148,.055),0); traqueteo(x,.05,2,.16,.05); acaba('despensa',x,.62)
x=nada(1.1); pon(x,tablazo(96,.095),0); pon(x,modos(.5,((58,1.,.08),)),0,.7); traqueteo(x,.06,9,.50,.062); acaba('despensa_fuerte',x,.92)
def patas(x,desde,veces,v,cada): # la mesa cojea: cada pata da en el suelo a su aire
    q=desde
    for k in range(veces): pon(x,modos(.25,((168*azar.uniform(.9,1.1),1.,.022),(297*azar.uniform(.95,1.05),.6,.014),(520,.25,.008)))+.14*roce(.25,300,1700,.007),q,v*(.80**k)*azar.uniform(.7,1.1)); q+=cada*azar.uniform(.7,1.4)
x=nada(.5); pon(x,tablazo(205,.034),0); patas(x,.06,2,.22,.06); acaba('mesa',x,.58)
x=nada(.9); pon(x,tablazo(152,.05),0); pon(x,tablazo(178,.04),.21,.60); patas(x,.225,6,.50,.055); acaba('mesa_fuerte',x,.88) # salta, y al caer suena otra vez
x=nada(.9); traqueteo(x,.04,8,.8,.068); acaba('puertas',x,.50)
x=nada(.8); patas(x,.04,7,.8,.07); acaba('patas',x,.50)
