# El colmillo prende la resina: dos chasquidos secos con chispas y la llama que coge aire. python3 fuentes/sonidos/chasquido.py carpeta_de_salida
# La llama empieza a los 0,42 s: es al_prender, en scripts/farolillo.gd
import sys, wave
import numpy as np
FS=44100; az=np.random.default_rng(21); x=np.zeros(int(1.6*FS)); PRENDE=.42
def pasa(r,a,b): # filtro de banda en frecuencia
    f=np.fft.rfft(r); h=np.fft.rfftfreq(len(r),1/FS); return np.fft.irfft(f*np.exp(-(a/np.maximum(h,1))**4)*np.exp(-(h/b)**4),len(r))
def pon(cuando,s): i=int(cuando*FS); s=s[:len(x)-i]; x[i:i+len(s)]+=s
t=np.arange(int(.25*FS))/FS
for cuando,fuerza in ((.02,.7),(.27,1)): # hueso contra hueso, y un rastro de chispas
    g=sum(a*np.sin(2*np.pi*f*t+az.uniform(0,6))*np.exp(-t/d) for f,a,d in ((780,.6,.010),(1900,.8,.007),(3700,.5,.004))); r=pasa(az.standard_normal(len(t)),1800,9000)
    pon(cuando,fuerza*(g+r*np.exp(-t/.006)*1.5+r*np.exp(-t/.06)*.16)*np.minimum(t/.0006,1))
t=np.arange(int(1.15*FS))/FS; r=az.standard_normal(len(t)); pon(PRENDE-.03,(pasa(r,90,700)*1.5*np.minimum(t/.09,1)*np.exp(-t/.26)+pasa(r,500,2600)*.35*np.minimum(t/.05,1)*np.exp(-t/.13)+pasa(r,200,1500)*.07*np.minimum(t/.2,1))*np.minimum((t[-1]-t)/.35,1))
for q in np.sort(az.uniform(.75,1.45,7)): n=np.arange(300)/FS; pon(q,az.uniform(.05,.14)*az.standard_normal(300)*np.exp(-n/.0012)) # la resina crepita
x*=.6/np.abs(x).max()
with wave.open(f'{sys.argv[1]}/chasquido.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
