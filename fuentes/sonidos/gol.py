# Genera lo que suena al meter un gol entre las piedras: el grito del bicho (siu.wav) y la musica electronica que baila (marcha.wav): python3 fuentes/sonidos/gol.py carpeta_de_salida
# La voz es sintetica: una fuente con las cuerdas vocales de mentira y tres formantes que van de la i a la u. No sale de ninguna grabacion
import sys, wave
import numpy as np
from scipy.signal import butter, sosfilt, sosfiltfilt, fftconvolve
FS=44100; azar=np.random.default_rng(7)
def banda(x,a,b,orden=2): return sosfiltfilt(butter(orden,[a,b],'band',fs=FS,output='sos'),x)
def un(x): return x/abs(x).max()
def rampa(t,puntos): return np.interp(t,*zip(*puntos))
def resuena(x,f,ancho): # un formante que se mueve: filtro de dos polos con la frecuencia de cada momento
    r=np.exp(-np.pi*ancho/FS); c=2*r*np.cos(2*np.pi*f/FS); g=(1-r)*np.sqrt(1-2*r*np.cos(4*np.pi*f/FS)+r*r); y=np.zeros(len(x)); a=b=0.
    for i in range(len(x)): y[i]=v=g[i]*x[i]+c[i]*a-r*r*b; b,a=a,v
    return y
def grito(tono=1.,tarda=0.,garganta=1.,dur=1.35): # s-i-uuu: el tono sube de golpe, se queda arriba y cae al final
    n=int(dur*FS); t=np.arange(n)/FS-tarda
    f0=tono*rampa(t,[(.10,250),(.20,345),(.34,392),(.70,372),(1.0,318),(1.22,235)])*(1+.012*np.sin(2*np.pi*6.1*t+azar.uniform(0,6))*np.clip((t-.45)/.2,0,1))*(1+.010*np.interp(t,np.linspace(-1,2,90),azar.standard_normal(90)))
    fase=np.cumsum(f0)/FS; u=fase%1; fuente=np.where(u<.62,np.sin(np.pi*u/.62)**2,0); fuente=np.diff(fuente,prepend=0)*FS/f0; fuente=un(fuente)*(1+.22*(np.floor(fase)%2-.5)) # raspa un poco: grita
    fuente+=.05*azar.standard_normal(n)*np.sin(np.pi*u)
    F1=rampa(t,[(.12,330),(.30,350),(.42,400),(1.2,350)])*garganta; F2=rampa(t,[(.12,2450),(.27,2350),(.42,1000),(.60,820),(1.2,760)])*garganta; F3=rampa(t,[(.12,3150),(.30,3000),(.45,2450),(1.2,2350)])*garganta
    voz=resuena(fuente,F1,95)+rampa(t,[(.12,1.9),(.30,1.7),(.44,.6)])*resuena(fuente,F2,130)+.30*resuena(fuente,F3,190); voz=un(voz)*rampa(t,[(.09,0),(.15,.75),(.32,1),(.85,.92),(1.08,.5),(1.24,0)])
    ese=un(banda(azar.standard_normal(n),4800,10500))*rampa(t,[(0,0),(.035,1),(.095,.9),(.15,0)])*.42
    return np.tanh(1.7*voz)/np.tanh(1.7)+ese
def sala(x,dur,cuanto): # eco corto, como de campo de futbol pequeno
    n=int(dur*FS); q=np.arange(n)/FS; r=azar.standard_normal(n)*np.exp(-q/(dur*.20)); r=banda(r,250,4200); r[:int(.018*FS)]=0; y=fftconvolve(x,r/np.sqrt((r**2).sum()))[:len(x)+n]; return np.r_[x,np.zeros(len(y)-len(x))]+cuanto*y
def siu():
    x=grito(1.12,0,1.22); coro=sum(grito(k,d,gg)*v for k,d,gg,v in ((.84,.030,1.08,.30),(1.41,.018,1.32,.26),(.98,.048,1.15,.24))); x=un(sala(un(x+coro),.8,.42)); return x*np.clip((len(x)-np.arange(len(x)))/(.1*FS),0,1),.80

# ---------- marcha: house a unos 128 golpes por minuto, cuatro compases. Bombo en cada golpe, palmas en el 2 y el 4, y un bajo machacon en 3-3-2, casi siempre en la misma nota. Sin melodia
GOLPE=14/30; COMPASES=4; FIN=COMPASES*4*GOLPE; N=int((FIN+.7)*FS) # un golpe son 14 fotogramas del baile
def pon(x,y,cuando,v=1.): i=int(cuando*FS); k=min(len(y),len(x)-i); x[i:i+k]+=y[:k]*v
def nota(m): return 440*2**((m-69)/12)
GUARDADAS={}
def sierra(m,dur,abre,cierra,cola,voces=5,abierta=.12): # diente de sierra con varias voces desafinadas y un filtro que se va cerrando
    k=(m,dur,abre,cierra,cola,voces,abierta)
    if k not in GUARDADAS:
        q=np.arange(int((dur+cola)*FS))/FS; corte=cierra+(abre-cierra)*np.exp(-q/abierta); y=np.zeros(len(q))
        for v in range(voces):
            f=nota(m)*2**((v-(voces-1)/2)*(.13/12)); fa=azar.uniform(0,1)
            for h in range(1,int(min(9000/f,48))+1): y+=np.sin(2*np.pi*h*(f*q+fa))/h/np.sqrt(1+(h*f/corte)**6)
        GUARDADAS[k]=y/voces*np.minimum(q/.003,1)*np.where(q<dur,1,np.exp(-(q-dur)/(cola*.25)))
    return GUARDADAS[k]
def bombo(): q=np.arange(int(.32*FS))/FS; return np.tanh(2.2*np.sin(2*np.pi*(47*q+.020*150*(1-np.exp(-q/.020))+.004*900*(1-np.exp(-q/.004))))*np.exp(-q/.15))*np.clip((.32-q)/.05,0,1)
def plato(cola,dur): q=np.arange(int(dur*FS))/FS; return un(sosfilt(butter(4,7000,'high',fs=FS,output='sos'),azar.standard_normal(len(q))))*np.minimum(q/.001,1)*np.exp(-q/cola)
def palmada():
    q=np.arange(int(.26*FS))/FS; y=sum(np.where(q>=d,np.exp(-np.maximum(q-d,0)/c),0) for d,c in ((0,.004),(.010,.004),(.020,.055))); return un(banda(azar.standard_normal(len(q)),900,5200)*y)
def marcha():
    bat,mus,s4=np.zeros(N),np.zeros(N),GOLPE/4; TODO=COMPASES*16
    TRES=[(m+d,largo) for m in range(0,TODO,8) for d,largo in ((0,3),(3,3),(6,2))] # 3-3-2: cada medio compas, tres golpes que duran tres, tres y dos semicorcheas
    for k in range(COMPASES*4):
        pon(bat,bombo(),k*GOLPE,.95) # el bombo, a negras: es lo que sigue el baile
        if k%2: pon(bat,palmada(),k*GOLPE,.50)
        for j in range(4): pon(bat,plato(.018,.06),k*GOLPE+j*s4,.07)
    for k,_ in TRES:
        if k%8: pon(bat,plato(.06,.2),k*s4,.30)
        if k>=TODO-8: pon(bat,palmada(),k*s4,.42) # remate de palmas, tambien en 3-3-2
    pon(bat,plato(.45,1.4),0,.26); pon(bat,bombo(),FIN,.95); pon(bat,plato(.22,.7),FIN,.30)
    LA,baj,sub=33,np.zeros(N),np.zeros(N)
    def grave(m,dur): q=np.arange(int(dur*FS))/FS; return np.sin(2*np.pi*nota(m)*q)*np.clip(q/.004,0,1)*np.clip((dur-q)/.02,0,1)
    for k,largo in TRES: # el bajo, siempre en la misma nota. Lo que cambia es el filtro, que se va abriendo
        m=LA+{TODO-5:3,TODO-2:5}.get(k,0); dur=s4*(largo-1.1) # solo se mueve al final, para rematar. El hueco entre golpes es lo que marca el ritmo
        pon(baj,sierra(m,dur,900+520*(k//8),190+45*(k//8),.03,voces=2,abierta=.08),k*s4); pon(sub,grave(m,dur+.02),k*s4)
    pon(baj,sierra(LA,.16,3600,300,.3,voces=2),FIN); pon(sub,grave(LA,.3),FIN)
    mus+=.7*un(sosfilt(butter(2,90,'high',fs=FS,output='sos'),np.tanh(3.2*un(baj))))+.6*sub # el diente de sierra, sucio, para que se note en altavoces pequenos; el grave, limpio y aparte
    for c in (1,3): # un golpe seco de acorde cada dos compases
        for k in (11,14):
            for m in (57,60,64): pon(mus,sierra(m,s4*.6,3200,700,.12),(c*16+k)*s4,.10)
    t=np.arange(N)/FS; agacha=1-.5*np.exp(-(t%GOLPE)/.05) # la musica se aparta un poco con cada bombo
    x=un(bat)+.80*un(sala(mus*agacha,.3,.07)[:N]); return np.tanh(1.15*x)*np.clip((N-np.arange(N))/(.3*FS),0,1),.72
if __name__=='__main__':
    for nombre,(x,nivel) in (('siu',siu()),('marcha',marcha())):
        x=un(x)*nivel
        with wave.open(f'{sys.argv[1]}/{nombre}.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
        print(f'{nombre}.wav {len(x)/FS:.2f} s, rms {np.sqrt((x**2).mean()):.3f}, nan {np.isnan(x).any()}')
