# Genera el ambiente de noche: python3 fuentes/sonidos/ambiente.py carpeta_de_salida
# El viento y los grillos son bucles: todo se construye con periodos que caben enteros, asi que no se nota el corte.
# Todos salen con la misma fuerza (NIVEL); lo bajitos que suenan se decide en la escena.
import sys, wave
import numpy as np
FS=22050; NIVEL=.05
def ruido(azar,n,curva): # ruido que se repite sin corte, con el color que diga curva(frecuencia)
    f=np.fft.rfftfreq(n,1/FS); F=curva(f)*np.exp(2j*np.pi*azar.random(len(f))); F[0]=0; x=np.fft.irfft(F,n); return x/np.sqrt((x**2).mean())
def campana(centro,ancho): return lambda f: np.exp(-(np.log2(np.maximum(f,1)/centro)/ancho)**2)
def vaiven(azar,n,lento,rapido): # sube y baja despacio entre 0 y 1, tambien sin corte
    x=ruido(azar,n,lambda f:((f>=lento)&(f<=rapido))*1.0); return 1/(1+np.exp(-1.6*x))
def viento(azar,dur=24):
    n=dur*FS; racha=vaiven(azar,n,1/dur,.22); canales=[]
    bandas=[(130,.75,.9,.1),(260,.6,.8,.5),(470,.45,.42,.9),(820,.4,.16,1.2)] # centro, ancho, peso y cuanto depende de la racha
    comun=[ruido(azar,n,campana(c,a)) for c,a,_,_ in bandas]
    for _ in range(2):
        x=np.zeros(n)
        for (c,a,p,r),q in zip(bandas,comun): x+=p*(.7*q+.7*ruido(azar,n,campana(c,a)))*(1-min(r,1)+r*racha)*(.6+.4*vaiven(azar,n,.05,.5))
        x+=.07*ruido(azar,n,campana(2600,.7))*racha**2*(.5+.5*vaiven(azar,n,.3,3)) # hojas que se mueven con la racha
        canales.append(x)
    return np.stack(canales,1)
def grillos(azar,dur=20):
    n=dur*FS; salida=np.zeros((n,2)); t=np.arange(n)/FS
    # tono, cantos en todo el bucle, pulsos por canto, fuerza y lado (-1 izquierda, 1 derecha)
    for tono,cantos,pulsos,fuerza,lado in [(3950,34,3,1.0,-.55),(4250,27,3,.8,.6),(3700,41,2,.5,.15),(4480,23,4,.45,-.9),(4100,30,3,.35,.95)]:
        x=np.zeros(n); calla=vaiven(azar,n,1/dur,.12)
        for k in range(cantos):
            ini=(k+azar.uniform(-.07,.07))*dur/cantos; fuerte=azar.uniform(.75,1)*np.clip((calla[int(ini*FS)%n]-.22)*4,0,1)
            for p in range(pulsos):
                m=int(.026*FS); u=np.arange(m)/m; i=(int((ini+p*.036)*FS)+np.arange(m))%n
                x[i]+=fuerte*(.7+.3*(p+1)/pulsos)*np.sin(np.pi*u)**2*np.sin(2*np.pi*tono*(1+.012*(.5-u))*u*m/FS)
        g=(lado+1)*np.pi/4; salida+=fuerza*x[:,None]*np.array([np.cos(g),np.sin(g)])
    return np.stack([eco(azar,salida[:,c],.5,3500,.30,True) for c in (0,1)],1)
def en_calma(x): # gira el bucle para que empiece y acabe donde menos suena
    m=int(.03*FS); e=np.cumsum(np.r_[(x**2).sum(1),(x[:m]**2).sum(1)]); return np.roll(x,-int((e[m:]-e[:-m]).argmin()+m//2),0)
def eco(azar,x,cola,agudo,mezcla,vuelta=False): # el bosque devuelve el sonido difuso y sin agudos
    m=int(cola*2*FS); r=azar.standard_normal(m)*np.exp(-np.arange(m)/FS/cola*3)*np.minimum(np.arange(m)/(.02*FS),1); r/=np.sqrt((r**2).sum())
    n=len(x) if vuelta else len(x)+m; f=np.fft.rfftfreq(n,1/FS); y=np.fft.irfft(np.fft.rfft(x,n)*np.fft.rfft(r,n)/(1+(f/agudo)**4),n); z=np.zeros(n); z[:len(x)]=x
    return z*(1-mezcla)+y*mezcla*1.6
def buho(azar,notas):
    n=int((max(i+d for i,d,_,_ in notas)+.1)*FS); x=np.zeros(n); t=np.arange(n)/FS
    for ini,d,tono,fuerza in notas:
        u=np.clip((t-ini)/d,0,1); dentro=(t>=ini)&(t<=ini+d)
        env=np.sin(np.pi*np.minimum(u/.36,1)/2)**2*np.sin(np.pi*np.minimum((1-u)/.5,1)/2)**1.5*dentro
        f=tono*(1+.045*np.sin(np.pi*np.minimum(u*1.25,1))-.05*u**3)*(1+.009*np.sin(2*np.pi*6.5*(t-ini))*np.clip(u*2-.7,0,1)); fase=2*np.pi*np.cumsum(f)/FS
        aire=ruido(azar,n,campana(tono*1.15,.35))
        x+=fuerza*env*(np.sin(fase)+.16*np.sin(2*fase+.4)+.05*np.sin(3*fase)+.07*aire)
    return eco(azar,x,1.1,1300,.38)[:,None]
def guarda(ruta,x,trozo=None):
    fuerte=np.sqrt((x**2).mean()) if trozo is None else np.sqrt((x[:int(trozo*FS)]**2).mean()); x=x/fuerte*NIVEL
    if trozo is not None: x=x*np.clip((len(x)-np.arange(len(x)))/(.3*FS),0,1)[:,None]
    print(ruta.split('/')[-1],'%.1f s'%(len(x)/FS),'pico %.2f'%abs(x).max()); assert abs(x).max()<.98
    with wave.open(ruta,'wb') as w: w.setnchannels(x.shape[1]); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
if __name__=='__main__':
    carpeta=sys.argv[1]; azar=np.random.default_rng(7)
    guarda(f'{carpeta}/viento.wav',en_calma(viento(azar))); guarda(f'{carpeta}/grillos.wav',en_calma(grillos(azar)))
    # cada nota: cuando empieza, cuanto dura, tono en Hz y fuerza
    for i,notas in enumerate([[(0,.85,365,1)],[(0,.26,350,.6),(.62,.20,345,.55),(.90,.95,368,1)],[(0,.55,372,.85),(.95,.80,352,1)]]):
        guarda(f'{carpeta}/buho_{i+1}.wav',buho(azar,notas),max(a+d for a,d,_,_ in notas))
