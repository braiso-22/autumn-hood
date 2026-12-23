# Genera los tres golpes de nudillos en la puerta: python3 fuentes/sonidos/golpes.py carpeta_de_salida
import sys, wave
import numpy as np
FS=44100; NIVEL=.8 # pico
def golpe(azar,fuerza): # nudillo contra tabla: un chasquido seco y la madera, que resuena grave y se apaga enseguida
    n=int(.45*FS); t=np.arange(n)/FS; x=np.zeros(n); vara=azar.uniform(.985,1.015)
    for tono,peso,cola in [(118,.95,.085),(187,1.0,.060),(296,.55,.042),(455,.34,.028),(742,.20,.017),(1180,.11,.010)]:
        f=tono*vara*azar.uniform(.99,1.01); x+=peso*np.exp(-t/cola)*np.sin(2*np.pi*f*t*(1+.05*np.exp(-t/.012))+azar.uniform(0,.5))
    r=azar.standard_normal(n); F=np.fft.rfft(r); q=np.fft.rfftfreq(n,1/FS); r=np.fft.irfft(F*np.exp(-(np.log2(np.maximum(q,1)/1500)/1.1)**2),n); r/=abs(r).max(); x+=.55*r*np.exp(-t/.0045)
    return fuerza*x*np.minimum(t/.0008,1)
def casa(azar,x): # detras de la puerta hay una habitacion vacia: un eco corto y apagado
    m=int(.38*FS); r=azar.standard_normal(m)*np.exp(-np.arange(m)/FS/.075)*np.minimum(np.arange(m)/(.012*FS),1); r/=np.sqrt((r**2).sum()); n=len(x)+m; f=np.fft.rfftfreq(n,1/FS)
    return x+.30*np.fft.irfft(np.fft.rfft(x,n)*np.fft.rfft(r,n)/(1+(f/700)**2),n)[:len(x)]
if __name__=='__main__':
    azar=np.random.default_rng(5); x=np.zeros(int(.42*FS)) # acaba con el ultimo golpe, sin cola: el personaje espera quieto hasta el final del sonido
    for ini,fuerza in [(0,.86),(.15,.92),(.30,1)]: g=golpe(azar,fuerza); i=int(ini*FS); x[i:i+len(g)]+=g[:len(x)-i]
    x=casa(azar,x); x*=np.clip((len(x)-np.arange(len(x)))/(.05*FS),0,1); x*=NIVEL/abs(x).max()
    with wave.open(f'{sys.argv[1]}/golpes_puerta.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
    e=np.sqrt(np.convolve(x**2,np.ones(441)/441,'same')); print('golpes_puerta.wav %.2f s, rms %.3f, picos en'%(len(x)/FS,np.sqrt((x**2).mean())),[round(float(i+e[int(i*FS):int((i+.1)*FS)].argmax()/FS),2) for i in (0,.14,.29)])
