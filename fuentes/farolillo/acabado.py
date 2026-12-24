# Convierte las tomas de imagen.py en un dibujo a tinta y acuarela, como la llave: python3 fuentes/farolillo/acabado.py carpeta_de_tomas carpeta_de_salida lado
import sys, os; sys.dont_write_bytecode=True
import numpy as np, cv2
RAIZ=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[os.path.join(RAIZ,'..','resina'),os.path.join(RAIZ,'..','llave')]
from acabados import Toma, suave, paso, hexc
from acabado import kuwahara
class Camara(Toma): # aqui se mira hacia +Y, y las cuentas de luz de Toma cuentan con mirar hacia -Z
    def __init__(s,*a): super().__init__(*a); s.n=np.stack([s.n[...,0],s.n[...,2],-s.n[...,1]],-1)
def farolillo(t):
    az=np.random.default_rng(4); g=lambda s:(lambda r:(r-r.mean())/r.std())(suave(az.standard_normal((t.N,t.N)).astype(np.float32),s*t.u)); den=t.alfa>.5
    a=t.alfa_cruda; c=np.where(a[...,None]>.999,t.cruda,suave(t.cruda*a[...,None],3)/np.maximum(suave(a,3),1e-4)[...,None]); c=kuwahara(c,max(round(5*t.u),2))
    lum=(c@np.array([.3,.59,.11],np.float32))[...,None]; c=c+(hexc('4A2A20')-c)*.45*paso(lum,.30,.04); c=c+(hexc('FFF1CC')-c)*.55*paso(lum,.62,.95) # sombras de castana y luces de papel
    c=np.clip(c*1.12+.03,0,1)*(1+.045*(g(38)*.6+g(12)*.4)[...,None])*(1+.018*g(1.2)[...,None])
    L=np.array([-.52,.62,.60],np.float32); q=suave((t.n*L/np.linalg.norm(L)).sum(-1),2*t.u); y,x=np.mgrid[0:t.N,0:t.N].astype(np.float32); raya=abs(((x*.55+y+g(20)*3*t.u)/(11*t.u))%1-.5)
    h=paso(raya,.36,.42)*paso(q,.10,-.25)*.50*den; tin=np.maximum(t.linea(10,2.8)*np.clip(.97+.06*g(16),.8,1),h); m=tin[...,None]; return np.clip(c,0,1)*(1-m)+hexc('33190F')*m,np.maximum(den.astype(np.float32),tin)
if __name__=='__main__':
    ent,sal,lado=sys.argv[1],sys.argv[2],int(sys.argv[3]); c,a=farolillo(Camara(ent,'farolillo')); s=np.dstack([np.clip(c,0,1)[...,::-1]*a[...,None],a]).astype(np.float32)
    s=cv2.resize(s,(lado,lado),interpolation=cv2.INTER_AREA); s[...,:3]=np.where(s[...,3:]>1e-4,s[...,:3]/np.maximum(s[...,3:],1e-4),0); cv2.imwrite(f'{sal}/farolillo.png',(np.clip(s,0,1)*255).round().astype(np.uint8))
