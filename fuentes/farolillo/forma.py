# La forma del farolillo de mano, que comparten el modelo del juego (de_mano.py) y su imagen (imagen.py)
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','encapuchado'))
from nucleo import *
V=Vector; METAL,LATON,VIDRIO,MECHA=lin('55504E'),lin('A67C3E'),lin('A9C4C8'),lin('2A211C')
def farolillo(n=1): # n: finura
    Z=.145; S=int(18*n)
    def torno(m,perfil,c): v,f,uv=loft([V((0,0,z)) for z,_ in perfil],[r for _,r in perfil],[r for _,r in perfil],seg=S); add(m,v,f,c,uv,grad=.15)
    def aro(m,c,r,g,col,eje='Y',de=0,a=2*math.pi,k=int(18*n)):
        cierra=a>6.2; P=[V(c)+(V((r*math.cos(de+a*i/k),0,r*math.sin(de+a*i/k))) if eje=='Y' else V((r*math.cos(de+a*i/k),r*math.sin(de+a*i/k),0))) for i in range(k+(not cierra))]; v,f,uv=loft(P,[g]*len(P),[g]*len(P),ref=(0,1,0) if eje=='Y' else (0,0,1),seg=max(int(7*n),7),cerrado=cierra); add(m,v,f,col,uv)
    torno('metal',[(0,.092),(.006,.106),(.030,.108),(.040,.100),(.052,.080),(.056,.040)],METAL) # la base, donde iria lo que arde
    torno('metal',[(Z+.105,.150),(Z+.118,.158),(Z+.130,.150),(Z+.180,.078),(Z+.198,.044),(Z+.222,.046),(Z+.230,.030),(Z+.236,.004)],METAL)
    aro('laton',(0,0,Z+.113),.153,.007,LATON,'Z'); aro('laton',(0,0,.040),.102,.006,LATON,'Z')
    v,f,uv=esfera((0,0,Z+.012),(.094,.094,.108),nu=int(24*n),nv=int(14*n)); add('vidrio',v,f,VIDRIO,uv)
    torno('laton',[(.050,.034),(.066,.036),(.074,.020),(.090,.018)],LATON); torno('mecha',[(.086,.009),(.110,.008),(.122,.004)],MECHA)
    for k in range(4): # las varillas, algo panzudas
        a=math.pi/4+k*math.pi/2; c,s=math.cos(a),math.sin(a); q=[(.092+.026*math.sin(math.pi/2*t/6)**1.3,.035+(Z+.112-.035)*t/6) for t in range(7)]; v,f,uv=loft([V((r*c,r*s,z)) for r,z in q],[.0070]*7,[.0070]*7,ref=(-s,c,0),seg=max(int(7*n),7)); add('metal',v,f,METAL,uv)
    k=int(24*n); P=[V((.112,0,Z+.150))]+[V((.112*math.cos(math.pi*i/k),0,Z+.205+.112*math.sin(math.pi*i/k))) for i in range(k+1)]+[V((-.112,0,Z+.150))]; v,f,uv=loft(P,[.0075]*len(P),[.0075]*len(P),ref=(0,1,0),seg=max(int(7*n),7)); add('metal',v,f,METAL,uv) # el asa
    for l in (-1,1): v,f,uv=esfera((l*.112,0,Z+.158),(.014,.014,.014),nu=int(12*n),nv=int(8*n)); add('laton',v,f,LATON,uv)
    q=[math.pi/2+.30*(i/6-1)*1 for i in range(0,13)]; v,f,uv=loft([V((.112*math.cos(a),0,Z+.205+.112*math.sin(a))) for a in q],[.009+.005*math.sin(math.pi*(i+1)/14)**.5 for i in range(13)],[.009+.005*math.sin(math.pi*(i+1)/14)**.5 for i in range(13)],ref=(0,1,0),seg=int(10*n)); add('madera',v,f,lin('7A5438'),uv)
