# Genera los pasos de un suelo: python3 fuentes/sonidos/pasos.py carpeta_de_salida hierba|arena|nieve|madera
# Solo soplos de ruido que entran y salen despacio. Sin chasquidos (suenan a madera) ni golpes con tono (suenan a plastico), salvo en la madera, que retumba
import sys, wave
import numpy as np
from scipy.signal import butter, sosfiltfilt, fftconvolve
FS=44100; VARIANTES=6
# grave y agudo: limites del roce en Hz; entra y sale: segundos; mullido: peso del apoyo blando; vuelta: roce al levantar el pie; hasta: segundo en el que ya no se oye; claro: lo que devuelven los arboles de alrededor, con eco en dB por debajo del paso
SUELOS={'hierba':dict(grave=750,agudo=7500,entra=.052,sale=.085,mullido=.10,vuelta=.45,nivel=.035,hasta=.25,claro=dict(tarda=.040,dura=.60,agudo=3200,eco=-8)),  # hierba alta y suave, casi solo aire, en un claro
        'arena':dict(grave=500,agudo=3200,entra=.028,sale=.060,mullido=.55,vuelta=.35,nivel=.035,hasta=.25,claro=dict(tarda=.040,dura=.60,agudo=3200,eco=-8)),  # roce mas seco, con algo de apoyo
        'nieve':dict(grave=900,agudo=6200,entra=.016,sale=.046,mullido=.40,vuelta=.62,nivel=.035,hasta=.25,claro=dict(tarda=.040,dura=.60,agudo=3200,eco=-10)),  # nieve fina sobre el hielo: cruje al apretarla y otra vez al soltarla
        'madera':dict(grave=300,agudo=1900,entra=.012,sale=.040,mullido=.9,vuelta=.22,nivel=.035,hasta=.30,claro=None,tabla=1.5)}  # suela blanda en tablas huecas, bajo techo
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
    if 'tabla' in e: x+=e['tabla']*un(sum(p*np.sin(2*np.pi*f*k*t+azar.uniform(0,6))*np.exp(-t/d) for f,p,d in ((96,1,.050),(172,.7,.036),(265,.35,.022))))*(1-np.exp(-t/.004))*.5 # la tabla
    x=filtra(x,'low',e['agudo']*1.6); x*=.5-.5*np.cos(np.pi*np.clip((dur-t)/.12,0,1)); m=int(.15*FS); x=x/np.sqrt((x[:m]**2).mean())*e['nivel']
    if e['hasta']<dur: x=(x*(.5-.5*np.cos(np.pi*np.clip((e['hasta']-t)/.11,0,1))))[:int(FS*e['hasta'])] # la cola se apaga antes; la entrada queda igual
    return x
def arboles(azar,tarda,dura,agudo): # al aire libre no hay paredes: solo arboles lejanos que devuelven el sonido tarde, disperso y sin agudos
    n=int((tarda+dura)*FS); t=np.arange(n)/FS; h=np.zeros(n)
    for i in range(40):
        q=tarda+azar.beta(1.1,2.6)*dura*.85; m=int(azar.uniform(.006,.016)*FS); a=int(q*FS); b=azar.standard_normal(m)*np.hanning(m); f=min(m,n-a); h[a:a+f]+=b[:f]*np.exp(-3.2*(q-tarda)/dura)*azar.uniform(.4,1)
    d=np.maximum(t-tarda,0); h+=.10*azar.standard_normal(n)*(1-np.exp(-d/.03))*np.exp(-5*d/dura)*(t>tarda)
    h=filtra(h,'band',[350,agudo])*np.clip((n-np.arange(n))/(.12*FS),0,1); return h/np.sqrt((h**2).sum())
def en_el_claro(azar,x,eco,**bosque):
    y=fftconvolve(x,arboles(azar,**bosque)); y*=np.sqrt((x**2).sum()/(y**2).sum())*10**(eco/20); y[:len(x)]+=x; return y
def guarda(ruta,x):
    with wave.open(ruta,'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((np.clip(x,-.98,.98)*32767).astype('<i2').tobytes())
if __name__=='__main__':
    carpeta,suelo=sys.argv[1:3]; azar=np.random.default_rng(12); bosque=np.random.default_rng(4); e=SUELOS[suelo]
    for i in range(VARIANTES): x=paso(azar,e); guarda(f'{carpeta}/paso_{suelo}_{i+1}.wav',en_el_claro(bosque,x,**e['claro']) if e['claro'] else x)
