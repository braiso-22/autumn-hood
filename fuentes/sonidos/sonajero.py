# Genera la maraca del escarabajo cuando se sacude para avisar (sonajero.wav) y el golpe fuerte de antes de embestir (sonajero_golpe.wav): python3 fuentes/sonidos/sonajero.py carpeta_de_salida
# Semillas que chocan dentro de una calabaza hueca. La primera va en bucle sin costura: todo da la vuelta al llegar al final
import sys, wave
import numpy as np
FS=44100; NIVEL=.5 # pico
CICLO=.4; VAIVENES=6; CICLOS=3 # la animacion de aviso dura CICLO y en ella el cuerpo tiembla 3 veces a cada lado (aviso en fuentes/escarabajo/escarabajo.py)
azar=np.random.default_rng(12); N=int(CICLO*CICLOS*FS); t=np.arange(N)/FS
def sacudida(ini): d=(t-ini)%(N/FS); return np.minimum(d/.007,1)*np.exp(-d/.021) # las semillas dan contra la pared y se van calmando
fuerza=sum((1 if k%2==0 else .62)*azar.uniform(.85,1.12)*sacudida(CICLO/VAIVENES*(k+.5)) for k in range(VAIVENES*CICLOS)) # a un lado suena mas que al otro
def choque(tono): # una semilla: chasquido corto en la cascara, con algo de madera por debajo
    q=np.arange(int(.04*FS))/FS; y=azar.standard_normal(len(q))*np.exp(-q/.0016)*.55
    for f,a,cola in [(1350,.30,.0060),(3100,1,.0034),(4700,.65,.0024),(7200,.28,.0015)]: y+=a*np.exp(-q/cola)*np.sin(2*np.pi*f*tono*q+azar.uniform(0,2*np.pi))
    return y*np.minimum(q/.0003,1)
x=np.zeros(N); caben=fuerza/fuerza.sum()
for _ in range(9): # nueve clases de semilla, cada una con su tono
    golpes=np.zeros(N); i=azar.choice(N,size=46*CICLOS,p=caben); np.add.at(golpes,i,(.35+fuerza[i])*azar.exponential(.5,len(i))*azar.choice([-1,1],len(i)))
    x+=np.fft.irfft(np.fft.rfft(golpes)*np.fft.rfft(choque(azar.uniform(.84,1.2)),N),N)
x=np.tanh(x/(np.abs(x).max()*.55)); x*=NIVEL/np.abs(x).max()
def guarda(nombre,x):
    with wave.open(f'{sys.argv[1]}/{nombre}.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
guarda('sonajero',x)
# el golpe: casi todas las semillas dan a la vez contra la pared, y unas pocas rebotan despues
M=int(.42*FS); q=np.arange(M)/FS; seco=np.minimum(q/.003,1)*np.exp(-q/.016)+.16*np.exp(-q/.075); y=np.zeros(M)
for _ in range(9):
    golpes=np.zeros(M); i=azar.choice(M,size=60,p=seco/seco.sum()); np.add.at(golpes,i,(.25+seco[i])*azar.exponential(.5,len(i))*azar.choice([-1,1],len(i)))
    y+=np.fft.irfft(np.fft.rfft(golpes,2*M)*np.fft.rfft(choque(azar.uniform(.72,1.1)),2*M),2*M)[:M]
y+=np.abs(y).max()*.45*np.exp(-q/.022)*np.sin(2*np.pi*640*q)*np.minimum(q/.002,1) # el cuerpo de la calabaza
y=np.tanh(y/(np.abs(y).max()*.4))*np.clip((q[-1]-q)/.08,0,1); y*=.95/np.abs(y).max(); guarda('sonajero_golpe',y)
if __name__=='__main__':
    e=np.sqrt(np.convolve(np.r_[x[-200:],x,x[:200]]**2,np.ones(401)/401,'valid')); f=np.abs(np.fft.rfft(x))**2; F=np.fft.rfftfreq(N,1/FS); m=e.reshape(-1,N//(VAIVENES*CICLOS))[:,:].max(1)
    pico=lambda v: np.sqrt(np.convolve(v**2,np.ones(1323)/1323,'valid').max()); print('sonajero_golpe.wav %.2f s, %.1f dB mas fuerte'%(M/FS,20*np.log10(pico(y)/pico(x))))
    print('sonajero.wav %.2f s rms %.3f centro %.0f Hz, entre sacudidas baja a %.0f %%, costura %.4f'%(N/FS,np.sqrt((x**2).mean()),(f*F).sum()/f.sum(),100*np.percentile(e,8)/np.percentile(e,97),abs(x[0]-x[-1])))
