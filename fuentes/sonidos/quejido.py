# Genera el «¡au!» del personaje, tres variantes: python3 fuentes/sonidos/quejido.py carpeta_de_salida
# Es una voz de ordenador, como la del siuu de gol.py, mientras el usuario no grabe la suya. Empieza con un silencio, para que se oiga despues del golpe
import sys; sys.dont_write_bytecode=True
from gol import *
ESPERA=.13
def au(tono,dur,garganta=1.22): # la a sale de golpe y se cierra en una u que cae
    n=int((dur+.06)*FS); t=np.arange(n)/FS; u=t/dur
    f0=tono*rampa(u,[(0,265),(.16,355),(.40,330),(.75,255),(1,205)])*(1+.012*np.interp(t,np.linspace(0,1,40),azar.standard_normal(40)))
    fase=np.cumsum(f0)/FS; q=fase%1; fuente=np.where(q<.62,np.sin(np.pi*q/.62)**2,0); fuente=np.diff(fuente,prepend=0)*FS/f0; fuente=un(fuente)*(1+.10*(np.floor(fase)%2-.5)); fuente+=.05*azar.standard_normal(n)*np.sin(np.pi*q)
    F1=rampa(u,[(0,640),(.15,800),(.42,760),(.72,460),(1,360)])*garganta; F2=rampa(u,[(0,1250),(.15,1330),(.42,1220),(.72,880),(1,760)])*garganta; F3=rampa(u,[(0,2600),(.5,2550),(1,2350)])*garganta
    x=resuena(fuente,F1,90)+.75*resuena(fuente,F2,120)+.28*resuena(fuente,F3,180); x=un(x)*rampa(u,[(0,0),(.06,.9),(.20,1),(.48,.85),(.78,.42),(1,0)]); return np.tanh(1.3*x)
for i,(tono,dur) in enumerate(((1.,.42),(1.09,.36),(.94,.50)),1):
    x=np.r_[np.zeros(int(ESPERA*FS)),un(au(tono,dur))*.75]
    with wave.open(f'{sys.argv[1]}/quejido_{i}.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
    print(f'quejido_{i}.wav {len(x)/FS:.2f} s, rms {np.sqrt((x**2).mean()):.3f}, nan {np.isnan(x).any()}')
