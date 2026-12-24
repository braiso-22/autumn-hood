# Genera el colmillo del castañito gigante, entero (colmillo) y roto por la base (colmillo_roto): blender -b --python fuentes/escarabajo/colmillo.py -- carpeta_de_salida
# Como el de un elefante: sale hacia delante, baja un poco y sube en punta, con una curva suave. El origen esta en la encia y mira hacia -Y. A la escala
# del castañito normal. La curva no se tuerce hacia los lados, asi que sirve igual para el derecho y para el izquierdo
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','encapuchado'))
from nucleo import *
import nucleo
V=Vector
def lin(h): return V(nucleo.lin(h))
def mezcla(a,b,t): return a*(1-t)+b*t
ENCIA,HUESO,PUNTA,CORTE,HUECO=[lin(h) for h in ('4A2A20','C9A877','F0DDB4','F3E3C0','5A3826')]
P=[V(p) for p in ((0,.030,.016),(0,-.012,-.008),(0,-.052,-.023),(0,-.090,-.024),(0,-.122,-.009),(0,-.146,.018))]; K=[.030,.030,.027,.022,.0145,.0045]
def en(t): # punto y radio de la curva, con t de 0 a 1
    n=len(P); x=min(t*(n-1),n-1-1e-6); i=int(x); t=x-i; a,b,c,d=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,n-1)]
    return .5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3),K[i]+(K[i+1]-K[i])*t
def colmillo(roto=False,fino=1):
    seg=18*fino; pasos=25*fino; ini=.17 if roto else 0; filas=[]; X=V((1,0,0)) # cada fila: centro, radio, direccion, t y lo que entra en el hueco
    for j in range(pasos+1): t=ini+(1-ini)*j/pasos; c,r=en(t); filas.append((c,r,(en(min(t+.01,1))[0]-en(max(t-.01,0))[0]).normalized(),t,0))
    c,r,d,_,_=filas[-1]; filas+=[(c+d*r*s,r*math.sqrt(1-s*s),d,1,0) for s in (.5,.85,.99)]
    c,r,d,t,_=filas[0]
    if roto: filas=[(c+d*h,r*k,d,t,q) for h,k,q in ((.016,.02,1),(.015,.35,1),(.009,.62,.75),(.001,.80,.2))]+filas
    v,f,col=[],[],[]
    for i,(c,r,d,t,q) in enumerate(filas):
        w=d.cross(X).normalized(); cerca=1-ss(ini,ini+.10,t) if roto and q<.5 else 0
        for k in range(seg+1):
            a=2*math.pi*(k%seg)/seg; pico=.0075*(abs(((a/math.tau*7)%1)*2-1)-.5)+.006*math.sin(2*a+1)+.003*math.sin(11*a) # el borde roto, a dientes
            p=c+X*(r*math.cos(a))+w*(r*math.sin(a)*(1+.022*math.sin(5*a+t*14)*(1-t)))+d*pico*cerca; v.append(p); veta=1+.22*noise.noise(V((math.cos(a)*2.2,t*3,math.sin(a)*2.2)))
            b=mezcla(HUESO if roto else mezcla(ENCIA,HUESO,ss(.13,.36,t)),PUNTA,ss(.45,.95,t))
            if roto: b=mezcla(CORTE,HUECO,ss(.1,.8,q)) if i<4 else mezcla(CORTE,b,ss(ini,ini+.05,t))
            col.append(np.array(b*veta))
    W=seg+1; n=len(filas)
    for i in range(n-1): f+=[(i*W+k,i*W+k+1,(i+1)*W+k+1,(i+1)*W+k) for k in range(seg)]
    f+=[tuple(range(seg))[::-1],tuple(range((n-1)*W,(n-1)*W+seg))]; PARTS.clear(); add('colmillo',v,f,col)
if __name__=='__main__':
    colmillo(); exporta('colmillo'); bpy.ops.wm.read_factory_settings(use_empty=True); colmillo(True); exporta('colmillo_roto')
