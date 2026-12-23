# Genera los pasos de un suelo: python3 fuentes/sonidos/pasos.py carpeta_de_salida hierba|arena
# Solo soplos de ruido que entran y salen despacio. Sin chasquidos (suenan a madera) ni golpes con tono (suenan a plastico)
import sys, wave
import numpy as np
from scipy.signal import butter, sosfiltfilt
FS=44100; VARIANTES=6
# grave y agudo: limites del roce en Hz; entra y sale: segundos; mullido: peso del apoyo blando; vuelta: roce al levantar el pie
SUELOS={'hierba':dict(grave=750,agudo=4000,entra=.052,sale=.085,mullido=.20,vuelta=.45,nivel=.050),  # hierba alta y suave, casi solo aire
        'arena':dict(grave=500,agudo=3200,entra=.028,sale=.060,mullido=.55,vuelta=.35,nivel=.075)}  # roce mas seco, con algo de apoyo
def rosa(azar,n): # ruido con menos agudos, mas natural que el blanco
    F=np.fft.rfft(azar.standard_normal(n)); f=np.fft.rfftfreq(n,1/FS); return np.fft.irfft(F/np.sqrt(np.maximum(f,40)),n)
def filtra(x,tipo,f): return sosfiltfilt(butter(1 if tipo=='band' else 2,f,tipo,fs=FS,output='sos'),x)
def soplo(t,ini,entra,sale): u=np.maximum(t-ini,0); return (1-np.exp(-(u/entra)**2))*np.exp(-u/sale)
def paso(azar,e):
    dur=.42; n=int(FS*dur); t=np.arange(n)/FS; k=azar.uniform(.9,1.1); un=lambda x: x/np.sqrt((x**2).mean())
    ondas=1+.28*un(filtra(azar.standard_normal(n),'low',24)) # las hojas rozan a oleadas, sin cortes
    roce=un(filtra(rosa(azar,n),'band',[e['grave']*k,e['agudo']*k]))*np.clip(ondas,.35,1.7)
    x=roce*soplo(t,0,e['entra']*azar.uniform(.9,1.15),e['sale']*azar.uniform(.9,1.15))
    x+=e['vuelta']*un(filtra(rosa(azar,n),'band',[e['grave']*1.3*k,e['agudo']*1.15*k]))*soplo(t,azar.uniform(.085,.115),.035,.055)
    x+=e['mullido']*un(filtra(azar.standard_normal(n),'low',170*k))*soplo(t,0,.012,.032)
    x=filtra(x,'low',e['agudo']*1.6); x*=.5-.5*np.cos(np.pi*np.clip((dur-t)/.12,0,1)); m=int(.15*FS); return x/np.sqrt((x[:m]**2).mean())*e['nivel']
def guarda(ruta,x):
    with wave.open(ruta,'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((np.clip(x,-.98,.98)*32767).astype('<i2').tobytes())
if __name__=='__main__':
    carpeta,suelo=sys.argv[1:3]; azar=np.random.default_rng(12)
    for i in range(VARIANTES): guarda(f'{carpeta}/paso_{suelo}_{i+1}.wav',paso(azar,SUELOS[suelo]))
