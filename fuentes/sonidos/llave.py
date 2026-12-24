# Genera el «clin clin» de la llave al caer al suelo: python3 fuentes/sonidos/llave.py carpeta_de_salida
import sys, wave
import numpy as np
FS=44100; NIVEL=.6 # pico
REBOTES=[(0,1),(.17,.72),(.285,.36),(.355,.16)] # cuando y con cuanta fuerza da en el suelo; el primer rebote dura lo mismo que el del destello (rebote_duracion en scripts/escondido.gd)
def clin(azar,fuerza): # barra de laton: cana y cabeza suenan cada una a lo suyo, con parciales que no casan entre si
    n=int(.6*FS); t=np.arange(n)/FS; x=np.zeros(n)
    for tono,peso,cola in [(2140,.55,.15),(3270,1,.19),(5890,.60,.10),(7450,.32,.07),(9010,.34,.055),(11600,.16,.03)]: # cada bote cae de otra manera y despierta otros parciales
        x+=peso*azar.uniform(.45,1.2)*np.exp(-t/(.8*cola*(.55+.45*fuerza)))*np.sin(2*np.pi*tono*azar.uniform(.997,1.003)*t+azar.uniform(0,2*np.pi))
    x/=np.sqrt((x[:int(.02*FS)]**2).mean()); x+=.5*azar.standard_normal(n)*np.exp(-t/.0012) # todos igual de fuertes antes de aplicar la fuerza, y el toque
    return fuerza*x*np.minimum(t/.0004,1)
if __name__=='__main__':
    azar=np.random.default_rng(8); x=np.zeros(int(.95*FS))
    for ini,fuerza in REBOTES: # al tocar otra vez el suelo se apaga casi todo lo que aun sonaba, y asi se oye cada bote
        y=clin(azar,fuerza); i=int(ini*FS); x[i:]*=.25+.75*np.exp(-np.arange(len(x)-i)/(.002*FS)); x[i:i+len(y)]+=y[:len(x)-i]
    x*=np.clip((len(x)-np.arange(len(x)))/(.2*FS),0,1); x*=NIVEL/abs(x).max()
    with wave.open(f'{sys.argv[1]}/llave.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
    f=np.abs(np.fft.rfft(x))**2; F=np.fft.rfftfreq(len(x),1/FS); e=np.sqrt(np.convolve(x**2,np.ones(221)/221,'same'))
    print('llave.wav %.2f s rms %.3f centro %.0f Hz, botes'%(len(x)/FS,np.sqrt((x**2).mean()),(f*F).sum()/f.sum()),[(i,round(float(e[int(i*FS):int((i+.02)*FS)].max()/e.max()),2)) for i,_ in REBOTES])
