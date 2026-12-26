# Convierte las tomas de vidas.py en dibujos a tinta y acuarela, como la llave: python3 fuentes/vidas/acabado.py carpeta_de_tomas carpeta_de_salida lado
# En el juego se ven muy pequenos: por eso la linea es mucho mas gorda, y las rayas de la sombra, pocas y anchas. Los del juego salen a 256
import importlib.util, os, sys; sys.dont_write_bytecode=True
import numpy as np, cv2
donde=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','farolillo','acabado.py'); ficha=importlib.util.spec_from_file_location('del_farolillo',donde); F=importlib.util.module_from_spec(ficha); ficha.loader.exec_module(F)
suave,paso,hexc=F.suave,F.paso,F.hexc
def vida(t,sombra,luz,fuera,dentro): # fuera y dentro: lo gordas que son las lineas
    az=np.random.default_rng(4); g=lambda s:(lambda r:(r-r.mean())/r.std())(suave(az.standard_normal((t.N,t.N)).astype(np.float32),s*t.u)); den=t.alfa>.5; a=t.alfa_cruda
    c=np.where(a[...,None]>.999,t.cruda,suave(t.cruda*a[...,None],3)/np.maximum(suave(a,3),1e-4)[...,None]); c=F.kuwahara(c,max(round(9*t.u),2))
    lum=(c@np.array([.3,.59,.11],np.float32))[...,None]; c=c+(hexc(sombra)-c)*.45*paso(lum,.26,.05); c=c+(hexc(luz)-c)*.60*paso(lum,.60,.95)
    c=np.clip(c*1.15+.03,0,1)*(1+.05*(g(60)*.6+g(20)*.4)[...,None])
    L=np.array([-.52,.62,.60],np.float32); q=suave((t.n*L/np.linalg.norm(L)).sum(-1),2*t.u); y,x=np.mgrid[0:t.N,0:t.N].astype(np.float32); raya=abs(((x*.55+y+g(40)*8*t.u)/(62*t.u))%1-.5)
    h=paso(raya,.30,.38)*paso(q,-.02,-.40)*.40*den; m=np.maximum(t.linea(fuera,dentro)*np.clip(.97+.05*g(30),.8,1),h)[...,None]; return np.clip(c,0,1)*(1-m)+hexc('33190F')*m,np.maximum(den.astype(np.float32),m[...,0])
ent,sal,lado=sys.argv[1],sys.argv[2],int(sys.argv[3])
for nombre,sombra,luz,fuera,dentro in (('hoja','6A1E16','FFE7A8',46,12),('castana','3A160C','FFE3B5',58,9)):
    c,a=vida(F.Camara(ent,nombre),sombra,luz,fuera,dentro); s=np.dstack([np.clip(c,0,1)[...,::-1]*a[...,None],a]).astype(np.float32)
    s=cv2.resize(s,(lado,lado),interpolation=cv2.INTER_AREA); s[...,:3]=np.where(s[...,3:]>1e-4,s[...,:3]/np.maximum(s[...,3:],1e-4),0); cv2.imwrite(f'{sal}/vida_{nombre}.png',(np.clip(s,0,1)*255).round().astype(np.uint8))
