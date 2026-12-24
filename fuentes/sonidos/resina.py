# Genera los sonidos de la resina: python3 fuentes/sonidos/resina.py carpeta_de_salida
# resina.wav es el «plop» pegajoso de la gota al caer, y recoger.wav, dos notas de la caja de musica de hallazgo.py para lo que ya se conoce.
import sys, os, wave
import numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from hallazgo import FS, melodia, sala
def guarda(nombre,x,nivel):
    x=x*nivel/abs(x).max(); x=x[:,None] if x.ndim==1 else x
    with wave.open(f'{sys.argv[1]}/{nombre}.wav','wb') as w: w.setnchannels(x.shape[1]); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
    print(nombre,'%.2f s rms %.3f'%(len(x)/FS,np.sqrt((x**2).mean())))
azar=np.random.default_rng(6); n=int(.32*FS); t=np.arange(n)/FS; x=np.zeros(n)
for ini,f0,f1,fuerza,cola in [(0,210,520,1,.045),(.17,330,700,.32,.028)]: # una burbuja: el tono sube deprisa mientras se apaga; la segunda, con el bote del destello
    i=int(ini*FS); s=t[:n-i]; f=f0+(f1-f0)*(1-np.exp(-s/.03)); x[i:]+=fuerza*np.exp(-s/cola)*np.minimum(s/.002,1)*np.sin(2*np.pi*np.cumsum(f)/FS)
r=azar.standard_normal(n); r=np.convolve(r,np.ones(24)/24,'same'); x+=.5*r/abs(r).max()*np.exp(-t/.012); x*=np.clip((n-np.arange(n))/(.04*FS),0,1); guarda('resina',x,.6)
x=sala(azar,melodia([(0,86,.7,-.15),(.07,93,.9,.15)],.75),.25,.20); x*=np.clip((len(x)-np.arange(len(x)))/(.35*FS),0,1)[:,None]**1.5; guarda('recoger',x,.5)
