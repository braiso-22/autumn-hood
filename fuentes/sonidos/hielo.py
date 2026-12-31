# Genera los sonidos de la batalla en el hielo: python3 fuentes/sonidos/hielo.py carpeta_de_salida
# hielo_cruje.wav (una placa se agrieta), congelar.wav, hielo_forcejeo.wav (aporrear desde dentro), hielo_roto.wav, bola_de_nieve.wav (se deshace contra alguien), nieve_cae.wav y chapuzon.wav
import sys, wave
import numpy as np
from scipy.signal import butter, sosfiltfilt
FS=44100; azar=np.random.default_rng(31)
def nada(s): return np.zeros(int(s*FS))
def ts(s): return np.arange(int(s*FS))/FS
def filtra(x,tipo,f): return sosfiltfilt(butter(2,f,tipo,fs=FS,output='sos'),x)
def ruido(s,a,b): y=filtra(azar.standard_normal(int(s*FS)),'band',[a,b]); return y/np.sqrt((y**2).mean())
def pon(x,y,cuando,v=1.): i=int(cuando*FS); k=min(len(y),len(x)-i); x[i:i+k]+=y[:k]*v
def lasca(f,cola): q=ts(cola*6); return sum(p*np.sin(2*np.pi*f*k*q+azar.uniform(0,6))*np.exp(-q/(cola/k**.5)) for k,p in ((1,1),(1.47,.6),(2.13,.45),(2.9,.25)))*np.minimum(q/.0004,1)
def chasquido(f): q=ts(.09); y=ruido(.09,f*.5,f*2)*np.exp(-q/.006); pon(y,lasca(f,.012),0,.8); return y
def cruje(): # un latigazo que corre por el hielo: el agudo llega antes que el grave, y luego se abre a tirones
    x=nada(1.5); q=ts(.5); f=180+1500*np.exp(-q/.035); pon(x,np.sin(2*np.pi*np.cumsum(f)/FS)*np.exp(-q/.10)*np.minimum(q/.0006,1),0,1.); pon(x,ruido(.2,900,6000)*np.exp(-ts(.2)/.012),0,.35)
    c=.10
    while c<1.25: pon(x,chasquido(azar.uniform(700,2600)),c,azar.uniform(.15,.5)*(1-c/1.6)); c+=azar.exponential(.075)+.015
    return x
def congela(): # se cierra de golpe, con un brillo que sube
    x=nada(1.0)
    for k in range(34): u=k/34; pon(x,lasca(1500+3600*u+azar.uniform(-250,250),.035+.05*u),u**1.3*.26,.25+.35*u)
    q=ts(.3); pon(x,ruido(.3,2500,9000)*np.exp(-((q-.13)/.07)**2),0,.35); q=ts(.25); pon(x,np.sin(2*np.pi*(150-70*q/.25)*q)*np.exp(-q/.06),.25,1.); pon(x,ruido(.1,500,3500)*np.exp(-ts(.1)/.012),.25,.4); return x
def forcejeo(): # un golpe desde dentro: sordo, y salta una raja
    x=nada(.28); q=ts(.12); pon(x,np.sin(2*np.pi*210*q)*np.exp(-q/.022),0,.8); pon(x,chasquido(1700),.004,.6)
    for k in range(4): pon(x,lasca(azar.uniform(2300,4800),.012),.01+azar.uniform(0,.07),.25)
    return x
def rompe():
    x=nada(1.1); pon(x,ruido(.35,1200,9000)*np.exp(-ts(.35)/.045),0,.7); q=ts(.2); pon(x,np.sin(2*np.pi*190*q)*np.exp(-q/.03),0,.9)
    for _ in range(46): c=min(azar.exponential(.13),.8); pon(x,lasca(azar.uniform(1900,6200),azar.uniform(.012,.04)),c,azar.uniform(.12,.5)*np.exp(-c*2))
    return x
def bola(): q=ts(.45); x=ruido(.45,350,3800)*(np.exp(-q/.045)+.25*np.exp(-q/.14))*np.minimum(q/.002,1)*.5; g=np.sin(2*np.pi*(135*q-90*q**2))*np.exp(-q/.045); return x+g
def cae(): q=ts(.3); return ruido(.3,250,2200)*np.exp(-q/.04)*np.minimum(q/.004,1)*.4+.8*np.sin(2*np.pi*105*q)*np.exp(-q/.035)
def chapuzon(): # el golpe, el agua que se abre y las burbujas que suben
    x=nada(1.7); q=ts(1.3); pon(x,ruido(1.3,350,5500)*(np.exp(-q/.09)+.55*np.exp(-((q-.26)/.16)**2)+.25*np.exp(-q/.4))*np.minimum(q/.004,1),0,.45); q=ts(.35); pon(x,np.sin(2*np.pi*(95-60*q)*q)*np.exp(-q/.08),0,1.2)
    for _ in range(26): c=.18+azar.exponential(.28); s=ts(.09); f=azar.uniform(320,1100); c<1.5 and pon(x,np.sin(2*np.pi*(f*s+f*4*s**2))*np.exp(-s/.022)*np.minimum(s/.002,1),c,azar.uniform(.12,.42)*np.exp(-c*.9))
    return x
for nombre,x,v in (('hielo_cruje',cruje(),.75),('congelar',congela(),.7),('hielo_roto',rompe(),.7),('bola_de_nieve',bola(),.8),('nieve_cae',cae(),.6),('chapuzon',chapuzon(),.85),('hielo_forcejeo',forcejeo(),.65)):
    x=x*v/abs(x).max()*np.clip((len(x)-np.arange(len(x)))/(.05*FS),0,1)
    with wave.open(f'{sys.argv[1]}/{nombre}.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((np.clip(x,-1,1)*32767).astype('<i2').tobytes())
