# Saca de las grabaciones de voz/ los jadeos y los soplidos del personaje, limpios y mas agudos: python3 fuentes/sonidos/voz.py carpeta_de_salida
import os, sys, wave
import numpy as np
from scipy.signal import butter, sosfiltfilt, stft, istft, resample_poly
from scipy.ndimage import median_filter, uniform_filter
from fractions import Fraction
FS=44100; AQUI=os.path.join(os.path.dirname(os.path.abspath(__file__)),'voz')
NFFT=1024
# toma, nombre de salida, franja en la que se busca, dB por debajo del maximo que aun cuentan, duracion minima y maxima, donde se corta el siseo en Hz si es solo aire, semitonos que sube (12 es una octava) y nivel final
TOMAS=[('cansado','jadeo',(150,2800),29,.15,.60,None,6,.80),('dormido','ronquido',(150,6000),27,.70,1.40,1000,7,.55)]
def lee(f):
    with wave.open(f) as w: assert w.getnchannels()==1 and w.getsampwidth()==2; fs=w.getframerate(); x=np.frombuffer(w.readframes(w.getnframes()),'<i2')/32768
    r=Fraction(FS,fs); return resample_poly(x,r.numerator,r.denominator)
def filtro(x,a,b=None): return sosfiltfilt(butter(3,[a,b] if b else a,'band' if b else 'high',fs=FS,output='sos'),x)
def limpia(x): # quita el ruido de fondo
    _,_,Z=stft(filtro(x,110),FS,nperseg=NFFT,noverlap=NFFT*3//4); M=np.abs(Z); ruido=np.percentile(M,25,axis=1)[:,None]; g=np.clip((M**2-4*ruido**2)/np.maximum(M**2,1e-20),0,1)
    k=np.ones(5)/5; g=np.apply_along_axis(lambda v:np.convolve(v,k,'same'),0,g); g=np.apply_along_axis(lambda v:np.convolve(v,k,'same'),1,g) # suave, para que no burbujee
    return istft(Z*np.maximum(g,.02),FS,nperseg=NFFT,noverlap=NFFT*3//4)[1]
def suaviza(x,corte): # deja el aire grave y redondo: por encima del corte se va apagando, y mas cuanto mas flojo sopla. Sin esto el siseo parece una radio
    f,_,Z=stft(x,FS,nperseg=NFFT,noverlap=NFFT*7//8); e=uniform_filter(np.sqrt((np.abs(Z)**2).sum(0)),9); e=e/e.max(); c=corte*(.6+.4*e)[None,:]
    return istft(Z/np.sqrt(1+(f[:,None]/c)**6),FS,nperseg=NFFT,noverlap=NFFT*7//8)[1]
def sin_chasquidos(x): # baja lo que salte de golpe por encima de lo que hay alrededor, para que el soplido suba y baje sin tirones
    e=np.sqrt(uniform_filter(x**2,FS//100)); m=np.interp(np.arange(len(x)),np.arange(0,len(x),50),median_filter(e[::50],131)); return x*uniform_filter(np.minimum(1,1.15*m/np.maximum(e,1e-9)),FS//200)
def trozos(x,franja,baja,minimo,maximo):
    h=FS//100; y=filtro(x,*franja); n=len(y)//h; r=10*np.log10((y[:n*h].reshape(n,h)**2).mean(1)+1e-12); r=np.convolve(r,np.ones(3)/3,'same'); on=r>r.max()-baja; i=0; sale=[]
    while i<n:
        if not on[i]: i+=1; continue
        j=i
        while j<n and on[j:j+6].any(): j+=1
        if j<n and (j-i)/100>=minimo: sale.append((max(i-3,0)*h,min(j+6,i+int(maximo*100))*h)) # lo que llega cortado al final de la toma no vale
        i=j
    return sale
def agudo(x,semitonos): # sube el tono y todo el timbre, como una garganta mas pequena, y lo hace un poco mas corto
    r=Fraction(2**(-semitonos/12)).limit_denominator(60); return resample_poly(x,r.numerator,r.denominator)
def cierra(x,entra=.012,sale=.10):
    a,b=int(entra*FS),min(int(sale*FS),len(x)//2); x=x.copy(); x[:a]*=np.linspace(0,1,a)**2; x[-b:]*=np.linspace(1,0,b)**2; return x
if __name__=='__main__':
    for toma,nombre,franja,baja,minimo,maximo,corte,sube,nivel in TOMAS:
        x=limpia(lee(f'{AQUI}/{toma}.wav'))
        for i,(a,b) in enumerate(trozos(x,franja,baja,minimo,maximo),1):
            y=agudo(x[a:b],sube); y=cierra(sin_chasquidos(suaviza(y,corte)),.12,.35) if corte else cierra(y); y*=nivel*.16/np.sqrt((y**2).mean()); y=np.tanh(y) if abs(y).max()>.9 else y # todos igual de fuertes
            print(f'{nombre}_{i}: {a/FS:.2f} a {b/FS:.2f} s de la toma, dura {len(y)/FS:.2f} s, pico {abs(y).max():.2f}')
            with wave.open(f'{sys.argv[1]}/{nombre}_{i}.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((y*32767).round().astype('<i2').tobytes())
