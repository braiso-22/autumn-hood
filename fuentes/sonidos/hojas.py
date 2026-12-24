# Genera el sonido de un bicho que se deshace en hojas: python3 fuentes/sonidos/hojas.py carpeta_de_salida
# Un plof pequeno: un soplo corto de hojarasca y unas pocas hojas sueltas, con el eco del bosque de los pasos
import sys; sys.dont_write_bytecode=True
from pasos import *
azar=np.random.default_rng(5); n=int(.6*FS); t=np.arange(n)/FS; un=lambda x: x/np.sqrt((x**2).mean())
x=un(filtra(rosa(azar,n),'band',[900,7000]))*soplo(t,0,.018,.06)*np.clip(1+.45*un(filtra(azar.standard_normal(n),'low',38)),.2,2.2) # el estallido
x+=.35*un(filtra(rosa(azar,n),'band',[500,3500]))*soplo(t,.05,.05,.09)*np.clip(1+.5*un(filtra(azar.standard_normal(n),'low',22)),.1,2.2) # el revuelo
for i in range(12): # hojas sueltas, cada vez menos
    q=.05+azar.beta(1.1,2.2)*.42; k=azar.uniform(.7,1.4); x+=azar.uniform(.10,.32)*np.exp(-2.2*q)*un(filtra(azar.standard_normal(n),'band',[1500*k,5200*k]))*soplo(t,q,.004,azar.uniform(.010,.026))
x*=np.clip((t[-1]-t)/.15,0,1); x*=.18/np.abs(x).max()
guarda(sys.argv[1]+'/hojas.wav',en_el_claro(np.random.default_rng(4),x,-10,tarda=.040,dura=.60,agudo=3200))
