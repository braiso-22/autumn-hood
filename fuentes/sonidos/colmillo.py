# El colmillo al caer al suelo: un golpe hueco de hueso y dos botes. python3 fuentes/sonidos/colmillo.py carpeta_de_salida
# Entre los dos primeros golpes pasa lo que dura el bote (rebote_duracion, en scripts/escondido.gd)
import sys, wave
import numpy as np
FS=44100; az=np.random.default_rng(12); x=np.zeros(int(.75*FS)); t=np.arange(int(.22*FS))/FS
for cuando,fuerza,tono in ((0,1,1),(.17,.45,1.07),(.27,.2,1.12)):
    g=sum(a*np.sin(2*np.pi*f*tono*t+az.uniform(0,6))*np.exp(-t/d) for f,a,d in ((210,.9,.030),(540,1,.036),(1130,.55,.020),(2050,.28,.011),(3300,.12,.006)))
    r=az.standard_normal(len(t)); r=np.convolve(r,np.ones(9)/9,'same')*np.exp(-t/.007)*.9; g=(g+r)*np.minimum(t/.0012,1); i=int(cuando*FS); x[i:i+len(g)]+=g*fuerza
x*=.6/np.abs(x).max()
with wave.open(f'{sys.argv[1]}/colmillo.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
