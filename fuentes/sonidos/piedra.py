# Genera los sonidos de patear una piedra: una piedrita que salta (piedrita.wav) y el golpe seco contra la roca (piedra.wav): python3 fuentes/sonidos/piedra.py carpeta_de_salida
# La piedra no tiene nota: con unos pocos tonos claros suena a bambu. Cada choque es un chasquido de ruido con decenas de resonancias desordenadas que se apagan en milesimas, y arrastra gravilla. Los dos con el eco del bosque, muy flojo
import sys; sys.dont_write_bytecode=True
from pasos import *
un=lambda x: x/np.sqrt((x**2).mean())
def bosque(x,eco): return en_el_claro(np.random.default_rng(4),x,eco,tarda=.040,dura=.45,agudo=3000)
def pon(x,y,cuando,v=1.): i=int(cuando*FS); k=min(len(y),len(x)-i); x[i:i+k]+=y[:k]*v
def choque(azar,grave,agudo,cola): # dos piedras que se dan: cuanto mas pequenas, mas agudo y mas corto
    n=int(.09*FS); t=np.arange(n)/FS; y=np.zeros(n)
    for f in np.exp(azar.uniform(np.log(grave),np.log(agudo),70)): y+=azar.normal()*np.sin(2*np.pi*f*t+azar.uniform(0,6))*np.exp(-t/(cola*azar.uniform(.4,1.3)*(grave/f)**.35))
    y=un(y[:int(.012*FS)]).std()*y/np.abs(y).max()+.8*filtra(azar.standard_normal(n),'band',[grave,agudo])*np.exp(-t/(cola*.6)); return y/np.abs(y).max()*np.minimum(t/.0002,1)
def gravilla(azar,x,desde,dura,cuantos,v,grave=1800,agudo=9000): # granitos que ruedan y se van parando
    for q in desde+dura*azar.beta(.9,2.4,cuantos): pon(x,choque(azar,grave*azar.uniform(.8,1.5),agudo,.0022),q,v*azar.uniform(.15,1.)*(1-.75*(q-desde)/dura))
def roce(azar,n,desde,entra,sale,a,b): t=np.arange(n)/FS; return un(filtra(rosa(azar,n),'band',[a,b]))*soplo(t,desde,entra,sale)
def acaba(nombre,x,nivel,eco): n=len(x); x=x*np.clip((n-np.arange(n))/(.08*FS),0,1); x=bosque(x,eco); x*=nivel/np.abs(x).max(); guarda(f'{sys.argv[1]}/{nombre}.wav',x); print(f'{nombre}.wav {len(x)/FS:.2f} s, rms {np.sqrt((x**2).mean()):.3f}')

azar=np.random.default_rng(8); n=int(.6*FS); x=np.zeros(n) # la suela la empuja, bota y rueda un poco
x+=.05*roce(azar,n,0,.006,.030,700,5000)
for q,v in ((.004,1.),(.115,.40),(.190,.26),(.235,.15)): pon(x,choque(azar,1300,8500,.0045),q,v)
gravilla(azar,x,.02,.42,26,.16); acaba('piedrita',x,.80,-20)

azar=np.random.default_rng(5); n=int(.85*FS); t=np.arange(n)/FS; x=np.zeros(n) # un golpe macizo, y saltan esquirlas
x+=.30*un(filtra(filtra(azar.standard_normal(n),'low',150),'high',45))*np.minimum(t/.002,1)*np.exp(-t/.030)
pon(x,choque(azar,380,5200,.010),0,1.); pon(x,choque(azar,900,8000,.005),.009,.55); x+=.07*roce(azar,n,.004,.010,.055,400,4200)
gravilla(azar,x,.03,.62,60,.24,1300,8500); acaba('piedra',np.tanh(1.5*x),.92,-19)
