# Genera los avisos de los minijuegos: la cuenta atras (tic.wav), el silbato que empieza y acaba (silbato.wav) y un punto (tanto.wav): python3 fuentes/sonidos/minijuegos.py carpeta_de_salida
import sys, wave
import numpy as np
from scipy.signal import butter, sosfiltfilt
FS=44100; azar=np.random.default_rng(11)
def un(x): return x/abs(x).max()
def banda(x,a,b): return sosfiltfilt(butter(2,[a,b],'band',fs=FS,output='sos'),x)
def tic(): # dos maderas que se golpean
    q=np.arange(int(.22*FS))/FS; y=sum(v*np.sin(2*np.pi*f*q)*np.exp(-q/c) for f,v,c in ((820,1,.030),(1310,.55,.018),(2240,.25,.009)))
    return un(y+.5*azar.standard_normal(len(q))*np.exp(-q/.002)),.7
def silbato(): # de arbitro, con su bolita dando vueltas
    d=.62; q=np.arange(int(d*FS))/FS; bola=.5+.5*np.sin(2*np.pi*27*q); f=2380+150*bola; fase=2*np.pi*np.cumsum(f)/FS
    y=(np.sin(fase)+.22*np.sin(2*fase)+.07*np.sin(3*fase))*(.45+.55*bola)+.10*banda(azar.standard_normal(len(q)),1800,5200)
    return un(y*np.clip(q/.012,0,1)*np.clip((d-q)/.09,0,1)),.42
def tanto(): # dos notas de lamina de madera, la segunda mas alta
    y=np.zeros(int(.8*FS))
    for cuando,f in ((0,523.25),(.085,783.99)):
        q=np.arange(len(y)-int(cuando*FS))/FS; y[int(cuando*FS):]+=(np.sin(2*np.pi*f*q)+.35*np.sin(2*np.pi*3.9*f*q)*np.exp(-q/.03))*np.exp(-q/.16)*np.clip(q/.002,0,1)
    return un(y),.6
for nombre,(x,v) in (('tic',tic()),('silbato',silbato()),('tanto',tanto())):
    with wave.open(f'{sys.argv[1]}/{nombre}.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((np.clip(un(x)*v,-1,1)*32767).astype('<i2').tobytes())
