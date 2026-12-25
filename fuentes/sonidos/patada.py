# Genera el castanazo de la patada fuerte (un punetazo), el silbido de la patada al aire, el viento rasposo de la fuerte y el bote de la pelota: python3 fuentes/sonidos/patada.py carpeta_de_salida
import sys, wave
import numpy as np
from scipy.signal import butter, sosfilt, sosfiltfilt
FS=44100
def banda(x,a,b,orden=2): return sosfiltfilt(butter(orden,[a,b],'band',fs=FS,output='sos'),x)
def grave(x,f): return sosfiltfilt(butter(2,f,'low',fs=FS,output='sos'),x)
def un(x): return x/abs(x).max()
def tono(t,ini,fin,baja): return np.sin(2*np.pi*(fin*t+(ini-fin)*baja*(1-np.exp(-t/baja)))) # empieza agudo y cae enseguida
def forma(t,sube,aguanta,cae,fin): # entra, se mantiene, cae en linea recta (en dB por segundo) y se cierra
    return np.minimum(t/sube,1)**2*10**(-np.maximum(t-aguanta,0)*cae/20)*np.clip((fin-t)/.03,0,1)
def punetazo(semilla,grave,brillo,corto,dur=.27): # de pelicula: una bofetada densa entre 1 y 5 kHz con un puno grave debajo, y se corta en seco
    az=np.random.default_rng(semilla); n=int(dur*FS); t=np.arange(n)/FS; x=np.zeros(n); k=corto
    for a,b,nivel,sube,ag,cae in [(300,650,-3,.010,.022,170),(600,1200,-6,.006,.018,110),(1200,2500,0,.016,.100*k,170),(2500,5000,-1.5,.012,.078*k,190),(5000,9000,-8.5,.010,.050*k,260)]:
        r=banda(az.standard_normal(n+2000),a,b)[1000:1000+n]; r/=np.sqrt((r**2).mean()); r=r/(1+.35*abs(r)) # densa, sin picos sueltos: es una bofetada, no arena
        x+=10**((nivel+(brillo if a>=2500 else 0))/20)*r*forma(t,sube,ag,cae,dur)
    f=100+190*np.exp(-t/.020); puno=np.sin(2*np.pi*np.cumsum(f)/FS)*forma(t,.007,.026,230,dur)+.16*np.sin(2*np.pi*np.cumsum(38+20*np.exp(-t/.05))/FS)*forma(t,.02,.06,110,dur)
    x=x+grave*2.1*puno+grave*1.2*un(banda(az.standard_normal(n),140,330))*forma(t,.008,.016,120,dur); return un(np.tanh(.42*x))
def silbido(azar): # aire que pasa: ruido estrecho que sube y baja, sin golpe
    n=int(.26*FS); t=np.arange(n)/FS; u=t/t[-1]; r=azar.standard_normal(n); x=np.zeros(n); f=420+900*np.sin(np.pi*u)**1.5; tramo=256
    for i in range(0,n,tramo//2): # la banda se mueve con el pie
        c=f[min(i,n-1)]; a=max(i-tramo//2,0); b=min(i+tramo//2,n); v=np.hanning(tramo)[:b-a]; m=slice(max(a-2048,0),b); y=sosfilt(butter(2,[c*.72,c*1.4],'band',fs=FS,output='sos'),r[m])[-(b-a):]; x[a:b]+=y*v
    return grave(x,2600)*np.sin(np.pi*u)**2,.30
def ventolera(azar): # la patada fuerte al aire: mas larga, mas grave y rasposa, como si el aire se rasgara
    n=int(.42*FS); t=np.arange(n)/FS; u=t/t[-1]; r=azar.standard_normal(n); x=np.zeros(n); f=300+1250*np.sin(np.pi*u**.7)**1.6; tramo=256
    for i in range(0,n,tramo//2):
        c=f[min(i,n-1)]; a=max(i-tramo//2,0); b=min(i+tramo//2,n); v=np.hanning(tramo)[:b-a]; m=slice(max(a-2048,0),b); y=sosfilt(butter(2,[c*.55,c*1.7],'band',fs=FS,output='sos'),r[m])[-(b-a):]; x[a:b]+=y*v
    fase=2*np.pi*np.cumsum(62+34*np.sin(np.pi*u**.7)+9*un(grave(azar.standard_normal(n),30)))/FS; raspa=.38+.62*np.clip(.5+.5*np.sin(fase)+.5*un(grave(azar.standard_normal(n),160)),0,1)**1.6 # aletea a trompicones, no como un motor
    x=un(x)*raspa; arena=un(banda(azar.standard_normal(n),1800,5200))*raspa**2*np.sin(np.pi*u**.7)**4 # el grano de encima
    x=np.tanh(2.6*un(x)+.55*arena)+.35*un(banda(azar.standard_normal(n),90,260)); return grave(x,5200)*np.sin(np.pi*u**.62)**1.7,.85
def bote(azar): # tela rellena contra la hierba: blando y sin brillo
    n=int(.24*FS); t=np.arange(n)/FS
    x=tono(t,210,112,.020)*np.exp(-t/.040)*np.minimum(t/.003,1)+.55*un(banda(azar.standard_normal(n),220,1100))*np.exp(-t/.028)*np.minimum(t/.002,1); return x*np.clip((n-np.arange(n))/(.05*FS),0,1),.60
if __name__=='__main__':
    for nombre,(x,nivel) in [('punetazo',(punetazo(7,1.7,-1.5,1.1),.95)),('silbido',silbido(np.random.default_rng(8))),('ventolera',ventolera(np.random.default_rng(5))),('bote',bote(np.random.default_rng(4)))]:
        x=un(x)*nivel
        with wave.open(f'{sys.argv[1]}/{nombre}.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
        F=abs(np.fft.rfft(x))**2; q=np.fft.rfftfreq(len(x),1/FS); m=int(.05*FS); print(f'{nombre}.wav {len(x)/FS:.2f} s, pico {abs(x).max():.2f} a {abs(x).argmax()/FS*1000:.0f} ms, rms primeros 50 ms {np.sqrt((x[:m]**2).mean()):.3f}, energia <200 Hz {F[q<200].sum()/F.sum():.0%}, >1 kHz {F[q>1000].sum()/F.sum():.0%}')
