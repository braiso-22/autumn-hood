# Genera la melodia de caja de musica que suena al encontrar algo: python3 fuentes/sonidos/hallazgo.py carpeta_de_salida
import sys, wave
import numpy as np
FS=44100; NIVEL=.55 # pico
RAPIDEZ=3 # acorta tiempos y colas sin cambiar el tono; a 1 dura 3,4 s
def lamina(tono,dur): # una pua de la caja: golpe seco, armonicos de barra metalica que se apagan antes cuanto mas agudos
    t=np.arange(int(dur*FS))/FS; x=np.zeros(len(t))
    for k,fuerza,cola in [(1,1,.95),(2.0,.30,.55),(3.01,.16,.30),(5.42,.13,.13),(8.9,.05,.05)]:
        if tono*k<FS/2: x+=fuerza*np.exp(-t*RAPIDEZ/cola)*np.sin(2*np.pi*tono*k*t*(1+.0004*np.sin(2*np.pi*5*t)))
    return x*np.minimum(t/.0015,1)
def melodia(notas,dur):
    x=np.zeros((int(dur*FS),2))
    for ini,midi,fuerza,lado in notas:
        y=fuerza*lamina(440*2**((midi-69)/12),dur-ini); g=(lado+1)*np.pi/4; i=int(ini*FS); y=y[:len(x)-i]; x[i:i+len(y)]+=y[:,None]*np.array([np.cos(g),np.sin(g)])
    return x
def sala(azar,x,cola=.9,mezcla=.24):
    m=int(cola*1.6*FS); s=x.copy()
    for c in (0,1):
        r=azar.standard_normal(m)*np.exp(-np.arange(m)/FS/cola*5); r/=np.sqrt((r**2).sum()); n=len(x)+m; f=np.fft.rfftfreq(n,1/FS)
        s[:,c]+=mezcla*np.fft.irfft(np.fft.rfft(x[:,c],n)*np.fft.rfft(r,n)/(1+(f/5200)**2),n)[:len(x)]
    return s
if __name__=='__main__':
    p=.125/RAPIDEZ # sube curiosa y se resuelve en un acorde abierto: re mayor con novena
    notas=[(0,74,.55,-.3),(p,78,.6,-.1),(2*p,81,.65,.1),(3*p,85,.7,.3),(4.6*p,83,.55,.15),(5.6*p,86,.95,0)]
    notas+=[(5.6*p+.028/RAPIDEZ*i,m,.42,l) for i,(m,l) in enumerate([(62,-.5),(69,-.2),(74,.2),(78,.4),(88,.1)])]+[(9*p,93,.22,.5),(10.2*p,98,.15,-.5)]
    x=sala(np.random.default_rng(3),melodia(notas,3.4/RAPIDEZ),.9/RAPIDEZ); x*=np.clip((len(x)-np.arange(len(x)))/(.7/RAPIDEZ*FS),0,1)[:,None]**1.5; x*=NIVEL/abs(x).max()
    with wave.open(f'{sys.argv[1]}/hallazgo.wav','wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
    print('hallazgo.wav','%.1f s'%(len(x)/FS),'rms %.3f'%np.sqrt((x**2).mean()))
