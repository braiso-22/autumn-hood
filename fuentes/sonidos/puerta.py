# Genera la puerta de la casita al abrirse, solo el chirrido de la bisagra: python3 fuentes/sonidos/puerta.py carpeta_de_salida
import sys, wave
import numpy as np
FS=44100; NIVEL=0.29 # pico
def bisagra(azar,dura): # la bisagra se agarra y se suelta: tironcitos cada vez mas seguidos y luego mas lentos, que hacen vibrar la hoja
    n=int(dura*FS); u=np.arange(n)/n; ritmo=62+70*np.sin(np.pi*u**.8)+9*np.sin(2*np.pi*2.3*u*dura+1)
    fase=np.cumsum(ritmo)/FS; golpes=np.flatnonzero(np.diff(np.floor(fase)))+1; e=np.zeros(n); e[golpes]=azar.uniform(.55,1,len(golpes))
    F=np.fft.rfft(e); q=np.fft.rfftfreq(n,1/FS); H=sum(p/(1+1j*Q*(q/f-f/np.maximum(q,1))) for f,p,Q in [(430,1,7),(820,.8,9),(1330,.55,11),(2150,.25,12)])
    y=np.fft.irfft(F*H,n); y/=abs(y).max(); return y*np.minimum(u/.12,1)*np.clip((1-u)/.35,0,1)
if __name__=='__main__':
    x=bisagra(np.random.default_rng(12),.95); x*=NIVEL/abs(x).max()
    with wave.open(f'{sys.argv[1]}/puerta.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
    print('puerta.wav %.2f s, rms %.3f'%(len(x)/FS,np.sqrt((x**2).mean())),'rms cada 0,2 s:',[round(float(np.sqrt((x[i:i+8820]**2).mean())),3) for i in range(0,len(x)-8000,8820)])
