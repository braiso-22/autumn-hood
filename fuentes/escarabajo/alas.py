# Genera las alas finas con las que vuelan los castañitos, las que llevan debajo del caparazon: blender -b --python fuentes/escarabajo/alas.py -- carpeta_de_salida
# Las dos en una malla, abiertas hacia los lados y un poco hacia atras, con el origen entre las dos raices. Miran hacia -Y. Las bate shaders/alas.gdshader:
# en la UV va lo lejos de la raiz (u) y del borde de delante (v)
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','encapuchado'))
from nucleo import *
import nucleo
V=Vector; LARGO,RAIZ,PASOS,CRUZA=.50,.035,24,6
AMBAR,NERVIO=[np.array(nucleo.lin(h)) for h in ('F2D3A0','6B4426')]
def ancho(u): return .19*math.sin(math.pi*min(.14+.86*u**.8,1))**.62+.004 # estrecha en la raiz y redonda en la punta
v,f,c,uv=[],[],[],[]
for s in (-1,1):
    b=len(v)
    for i in range(PASOS+1):
        u=math.sin(math.pi/2*i/PASOS) # mas juntos en la punta, para que salga redonda
        for j in range(CRUZA+1):
            w=j/CRUZA; y=-.05*math.sin(math.pi*u*.9)+.16*u*u+w*ancho(u); v.append(V((s*(RAIZ+LARGO*u),y,.02*math.sin(math.pi*w)*(1-u))))
            c.append(NERVIO if j==0 or (j in (2,4) and u<.8) else AMBAR); uv.append((u,w))
    for i in range(PASOS):
        for j in range(CRUZA): q=[b+i*(CRUZA+1)+j,b+(i+1)*(CRUZA+1)+j,b+(i+1)*(CRUZA+1)+j+1,b+i*(CRUZA+1)+j+1]; f.append(tuple(q if s>0 else q[::-1]))
PARTS.clear(); PARTS['alas']=dict(v=v,f=f,c=c,uv=uv,g=['']*len(v)); exporta('alas')
