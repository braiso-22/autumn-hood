# Genera la explosion de la bomba (explosion.wav) y el salto del gigante enfadado (estruendo.wav): python3 fuentes/sonidos/estruendo.py carpeta_de_salida
# Un golpe grave y, detras, un retumbar que rueda y se va alejando. Lleva bastante entre 80 y 400 Hz para que se note tambien en altavoces pequenos
import sys, wave
import numpy as np
from scipy.signal import butter, sosfiltfilt

FS = 44100


def banda(x, a, b): return sosfiltfilt(butter(2, [a, b], 'band', fs=FS, output='sos'), x)
def grave(x, f): return sosfiltfilt(butter(2, f, 'low', fs=FS, output='sos'), x)
def un(x): return x/np.abs(x).max()


def estruendo(semilla, dura, golpe, chasquido, retumbo):
    azar = np.random.default_rng(semilla); n = int(dura*FS); t = np.arange(n)/FS
    def ruido(a, b): return un(banda(azar.standard_normal(n), a, b))
    f = 34+golpe*np.exp(-t/.07)
    x = np.sin(2*np.pi*np.cumsum(f)/FS)*np.exp(-t/(dura*.16))*np.minimum(t/.003, 1)
    x += chasquido*(ruido(500, 5000)*np.exp(-t/.035)+.5*ruido(200, 1500)*np.exp(-t/.12))
    # El retumbar va a oleadas, como un trueno, y cada vez mas apagado.
    olas = .45+.55*np.clip(.5+un(grave(azar.standard_normal(n), 5)), 0, 1)
    x += retumbo*olas*np.minimum(t/.04, 1)*(ruido(45, 160)*np.exp(-t/(dura*.6))+.8*ruido(120, 420)*np.exp(-t/(dura*.45)))
    return .95*un(np.tanh(1.8*un(x)))*np.clip((dura-t)/(dura*.25), 0, 1)


def guarda(nombre, x):
    with wave.open(f'{sys.argv[1]}/{nombre}.wav', 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(FS); w.writeframes((x*32767).round().astype('<i2').tobytes())
    v = [20*np.log10(np.sqrt((x[i:i+FS//5]**2).mean())+1e-9) for i in range(0, x.size-FS//10, FS//5)]
    print(f'{nombre}.wav {x.size/FS:.1f} s, dB cada 0,2 s:', ' '.join('%.0f' % d for d in v))


guarda('explosion', estruendo(3, 3.0, 120, .9, 1.5))
guarda('estruendo', estruendo(8, 1.6, 80, .35, 1.4))
