# Genera la musica de la pelea con el gigante, un bucle de cuatro compases por ronda, y el compas de ejemplo del menu: python3 fuentes/sonidos/musica_de_pelea.py carpeta_de_salida
# Tambien la de la batalla en el hielo, navidad_*: la de los minijuegos, bosque_*, con campanas en la melodia y cascabeles en lugar de la madera y de la maraca
# Todas llevan el mismo ritmo: negra, dos corcheas y blanca. La maraca es la de los castañitos, assets/sonidos/sonajero.wav, sin cambiarle ni el tono ni la velocidad
# Hacen falta numpy, scipy y ffmpeg. En la importacion de cada bucle van sus pulsos por minuto (los del nombre), 16 pulsos y 4 por compas
import os, subprocess, sys
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, fftconvolve, sosfilt

FS = 44100
COMPASES = 4
RITMO = [0, 1, 1.5, 2]
FUERZA = 1.6  # cuanto se aprieta el volumen al final
AQUI = os.path.dirname(os.path.abspath(__file__))
SONAJERO = wavfile.read(f'{AQUI}/../../assets/sonidos/sonajero.wav')[1]/32768
azar = np.random.default_rng(7)
azar_de_navidad = np.random.default_rng(25)  # aparte, para que las demas no cambien


def t(s): return np.arange(int(FS*s))/FS
def filtro(x, f, tipo): return sosfilt(butter(2, f, tipo, fs=FS, output='sos'), x)


def tambor(f0, f1, dura, golpe=.35):
    x = t(dura*3); f = f1+(f0-f1)*np.exp(-x*28)
    y = np.sin(2*np.pi*np.cumsum(f)/FS)*np.exp(-x/dura*2.2)
    y += .3*np.sin(2*np.pi*np.cumsum(f*1.59)/FS)*np.exp(-x/dura*5)
    y += golpe*filtro(azar.standard_normal(x.size), [300, 3500], 'band')*np.exp(-x*90)
    return y*np.minimum(1, x*900)


def palo(f):
    x = t(.18)
    return (np.sin(2*np.pi*f*x)+.6*np.sin(2*np.pi*f*2.71*x))*np.exp(-x*48)*np.minimum(1, x*2500)


def marimba(f):
    x = t(.7)
    return (np.sin(2*np.pi*f*x)*np.exp(-x*7)+.35*np.sin(2*np.pi*4*f*x)*np.exp(-x*22))*np.minimum(1, x*700)


def campana(f):  # de torre: el golpe es brillante y se apaga pronto; lo que queda sonando es el tono y su octava de abajo
    x = t(2.2)
    y = sum(v*np.sin(2*np.pi*f*k*x)*np.exp(-x/c) for k, v, c in ((.5, .25, .5), (1, 1, .42), (1.004, .4, .4), (1.19, .12, .25), (1.5, .15, .22), (2, .6, .3), (2.74, .3, .2), (3.76, .2, .12), (5.4, .14, .06)))
    return y*np.minimum(1, x*1200)*np.minimum(1, (2.2-x)*8)


def cascabel():  # una bola de laton con su bolita dentro: tonos agudos que no casan entre si
    x = t(.34); f = azar_de_navidad.uniform(3300, 6400)
    y = sum(v*np.sin(2*np.pi*f*k*x+azar_de_navidad.uniform(0, 6))*np.exp(-x/c) for k, v, c in ((1, 1, .085), (1.34, .55, .06), (1.83, .5, .045), (2.41, .3, .03)))
    return y*np.minimum(1, x*1250)


def cascabeles():  # la correa entera: muchos casi a la vez, y un rebote mas flojo al volver
    y = np.zeros(int(.5*FS))
    for cuantos, desde, ancho, v in ((16, 0, .022, 1), (9, .055, .03, .35)):
        for _ in range(cuantos):
            i = int((desde+azar_de_navidad.random()*ancho)*FS); x = cascabel(); y[i:i+x.size] += x*v*azar_de_navidad.uniform(.4, 1)
    return filtro(y, 2200, 'high')/6


def cuerdas(f, s):
    x = t(s); y = sum(((f*d*x+q) % 1)*2-1 for d, q in [(1, 0), (1.004, .3), (.996, .7), (2.002, .5)])
    return filtro(y, 900, 'low')*np.minimum(1, x*18)*np.minimum(1, (s-x)*14)*.3


def plato():
    x = t(1.8)
    return filtro(azar.standard_normal(x.size), 4500, 'high')*np.exp(-x*2.6)


def cascabeleo(s):  # como cuando un castañito se sacude antes de embestir, cada vez mas fuerte
    y = SONAJERO[:int(FS*s)].copy(); y *= np.linspace(.35, 1, y.size)
    y[-200:] *= np.linspace(1, 0, 200)
    return y


# Lo que tocan las cuerdas de la ritual en cada compas, una nota por golpe del ritmo: la de siempre y la de la ultima ronda, que se mueve mas.
LA, SI, DO, RE_S, MI, FA, SOL_S = 110, 123.5, 130.8, 155.6, 164.8, 174.6, 103.8
MELODIA = [[LA]*4, [LA]*4, [DO]*4, [SOL_S]*4]
MELODIA_FINAL = [[LA, LA, DO, MI], [LA, LA, DO, RE_S], [DO, DO, MI, FA], [SOL_S, SOL_S, SI, MI]]


def grabar(estilo, ppm, melodia):
    n = 60/ppm; largo = int(FS*n*4*COMPASES); y = np.zeros(largo+FS*4)
    def pon(x, compas, pulso, v):
        i = int(FS*n*(compas*4+pulso)); y[i:i+x.size] += x*v
    for c in range(COMPASES):
        # En el ultimo pulso, mientras suena la blanca: avisa y cae el golpe del compas siguiente.
        if estilo == 'navidad':
            for k in range(4): pon(cascabeles(), c, 3+k/4, .5+.3*k)
        else:
            pon(cascabeleo(n), c, 3, MARACA[estilo])
        if estilo in ('bosque', 'navidad'):
            for p, v in zip(RITMO, [1, .62, .72, 1.1]):
                pon(tambor(150, 62, .5 if p == 2 else .3), c, p, v)
                if estilo == 'bosque': pon(palo(780 if p in (0, 2) else 1040), c, p, .28*v)
            for p, f in zip(RITMO, [[110, 130.8, 146.8, 110], [110, 130.8, 164.8, 155.6]][c % 2]):
                if estilo == 'bosque': pon(marimba(f*2), c, p, .55); pon(marimba(f), c, p, .4)
                else: pon(campana(f*4), c, p, .3); pon(campana(f*8), c, p, .12)
            if estilo == 'navidad':
                for k in range(6): pon(cascabeles(), c, k/2, .65 if k % 2 else 1.3)  # a corcheas, como el trote de un trineo; el ultimo pulso ya lo lleva
            for p in (3, 3.5): pon(tambor(260, 150, .16), c, p, .45)
            continue
        for p, v in zip(RITMO, [1, .55, .68, 1.2]):
            pon(tambor(95, 48, .95 if p == 2 else .5, .5), c, p, v); pon(tambor(170, 98, .3, .3), c, p, .4*v)
        if melodia:
            for p, s, f in zip(RITMO, [.9, .42, .42, 1.8], melodia[c]):
                pon(cuerdas(f, s*n), c, p, .75)
                if melodia is MELODIA_FINAL: pon(cuerdas(f*2, s*n), c, p, .4)
            for k in range(16): pon(tambor(330, 230, .07, .8), c, k/4, .16 if k % 4 else .28)
            if c % 2 == 0: pon(plato(), c, 0, .22)
    return y, largo


def guardar(nombre, y):
    wav = f'{sys.argv[1]}/{nombre}.wav'
    wavfile.write(wav, FS, (y*32767).astype(np.int16))
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', wav, '-c:a', 'libmp3lame', '-q:a', '2', wav[:-4]+'.mp3'], check=True)
    if '--wav' not in sys.argv: os.remove(wav)


MARACA = {'bosque': 2.2, 'ritual': 2.6}
for estilo, sala, humedad, rondas in [('bosque', .5, .12, [(116, None), (144, None)]), ('ritual', 1.5, .3, [(96, None), (116, MELODIA), (144, MELODIA_FINAL)]), ('navidad', .9, .2, [(116, None), (144, None)])]:
    x = t(sala); eco = filtro(azar.standard_normal(x.size), 2500, 'low')*np.exp(-x/sala*5); eco /= np.sqrt((eco**2).sum())
    hechas = []
    for ppm, melodia in rondas:
        y, largo = grabar(estilo, ppm, melodia)
        hechas.append((ppm, y+humedad*fftconvolve(y, eco)[:y.size], largo))
    pico = max(np.abs(y).max() for _, y, _ in hechas)
    def apretar(y): return np.tanh(y/pico*FUERZA)*.85/np.tanh(FUERZA)
    for ppm, y, largo in hechas:
        # Lo que resuena al acabar cae sobre el principio, para que al repetirse no se corte.
        bucle = np.zeros(largo)
        for i in range(0, y.size, largo): bucle[:y[i:i+largo].size] += y[i:i+largo]
        guardar(f'{estilo}_{ppm}', apretar(bucle))
    if estilo == 'bosque':
        _, y, largo = hechas[0]; compas = apretar(y[:largo//COMPASES]); compas[-8000:] *= np.linspace(1, 0, 8000)
        guardar('compas', compas)
