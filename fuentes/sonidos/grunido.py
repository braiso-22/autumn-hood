# Genera los gruñidos de algo grande que se oye en lo oscuro al matar a un castañito: python3 fuentes/sonidos/grunido.py carpeta_de_salida
# Y la risa del gigante cuando tira al personaje (risa.wav).
# grunido_1.wav es el más lejano y grunido_3.wav el más cercano. Es el mismo bicho: de lejos llega flojo, apagado y con mucho eco; de cerca, seco, ronco y más largo
import sys, wave
import numpy as np
from scipy.signal import butter, sosfilt, iirpeak, lfilter
FS=44100
# duración, tono más alto en Hz, aspereza, corte de agudos por la distancia, cuánto eco, cola del eco y pico final
TOMAS=[(1.7,64,.45,520,1.3,1.5,.30),(2.0,60,.60,1000,.75,1.3,.50),(2.5,55,.80,2600,.35,1.1,.80)]
def filtro(x,f,tipo='low',orden=2): return sosfilt(butter(orden,f,tipo,fs=FS,output='sos'),x)
def lento(azar,n,hz): r=filtro(azar.standard_normal(n+FS),hz)[FS:]; return r/np.abs(r).max() # vaivén al azar, para que no suene a máquina
def garganta(azar,dura,tono,aspero):
    n=int(dura*FS); t=np.arange(n)/FS; u=t/dura
    f=tono*(.82+.30*np.sin(np.pi*np.clip(u*1.15,0,1))**1.2-.18*u)*(1+.05*lento(azar,n,9)) # sube un poco al coger aire y se deja caer
    fase=np.cumsum(f)/FS; pulso=np.exp(-((fase%1)/.16))-.16 # las cuerdas se abren de golpe y se cierran despacio
    temblor=1-aspero*.5*(1+np.sin(2*np.pi*np.cumsum(23*(1+.18*lento(azar,n,5)))/FS)) # el gorgoteo del gruñido
    soplo=filtro(azar.standard_normal(n),[180,1500],'band')*(pulso+.16)
    x=(pulso+aspero*1.1*soplo)*temblor
    y=.35*filtro(x,160)
    for hz,q,a in [(190,3,1),(390,4,.85),(820,5,.42),(1700,5,.16*aspero)]: # las resonancias de una boca enorme; las de 190 y 390 son las que se oyen en un portátil
        b,c=iirpeak(hz*(1-.12*u.mean()),q,fs=FS); y+=a*lfilter(b,c,x)
    forma=np.minimum(t/(.22*dura),1)**1.5*np.clip((dura-t)/(.45*dura),0,1)**1.4*(1+.16*lento(azar,n,4))
    y*=forma; return np.tanh(1.8*y/np.abs(y).max())
def bosque(azar,x,cuanto,cola): # eco de sitio abierto, distinto en cada oído
    m=int(cola*FS); n=len(x)+m; q=np.arange(m)/FS; s=np.zeros((n,2)); s[:len(x)]+=x[:,None]
    for c in (0,1):
        r=filtro(azar.standard_normal(m),900)*np.exp(-q/cola*5)*np.minimum(q/.06,1); r/=np.sqrt((r**2).sum()); s[:,c]+=cuanto*np.fft.irfft(np.fft.rfft(x,2*n)*np.fft.rfft(r,2*n))[:n]
    return s*np.clip((n-np.arange(n))/(.3*FS),0,1)[:,None]
for k,(dura,tono,aspero,corte,eco,cola,pico) in enumerate(TOMAS,1):
    azar=np.random.default_rng(20+k); x=bosque(azar,filtro(garganta(azar,dura,tono,aspero),corte),eco,cola); x*=pico/np.abs(x).max()
    with wave.open(f'{sys.argv[1]}/grunido_{k}.wav','wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
    e=np.abs(np.fft.rfft(x.mean(1)))**2; F=np.fft.rfftfreq(len(x),1/FS); print(f'grunido_{k}.wav %.1f s rms %.3f centro %.0f Hz, por encima de 150 Hz el %.0f %%'%(len(x)/FS,np.sqrt((x**2).mean()),(e*F).sum()/e.sum(),100*e[F>150].sum()/e.sum()))
# la risa: cuatro carcajadas cortas de la misma garganta, más aguda, cada una un poco más grave y floja. Duran lo que los saltitos (risa, en scripts/ajustes_gigante.gd)
CARCAJADAS=4; RISA=1.2; azar=np.random.default_rng(31); cada=int(RISA/CARCAJADAS*FS); r=np.zeros(CARCAJADAS*cada)
for i in range(CARCAJADAS):
    j=garganta(azar,.24,128*.93**i,.35); r[i*cada:i*cada+len(j)]+=j*(1,.95,.85,.7)[i]
x=bosque(azar,filtro(r,2400),.3,.7); x*=.7/np.abs(x).max()
with wave.open(f'{sys.argv[1]}/risa.wav','wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
print('risa.wav %.1f s'%(len(x)/FS))
