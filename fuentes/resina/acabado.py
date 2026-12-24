# Convierte las tomas de ambar.py en dibujos a tinta y acuarela, como la llave: python3 fuentes/resina/acabado.py carpeta_de_tomas carpeta_de_salida lado [tomas]
# El color sale de la toma, porque la gracia es lo que se ve a traves; la tinta, de la silueta y las roturas. Lo de dentro no lleva contorno.
import sys, os, glob
from multiprocessing import Pool
import numpy as np, cv2
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','llave'))
from acabados import Toma, suave, paso, hexc, lee, engorda
def kuwahara(c,r): # manchas de color con el borde nitido
    lum=c@np.array([.3,.59,.11],np.float32); k=(r+1,r+1); suma=0; peso=0
    for x in (0,r):
        for y in (0,r): f=lambda q:cv2.boxFilter(q,-1,k,anchor=(x,y),borderType=cv2.BORDER_REFLECT); w=1/(1e-5+np.maximum(f(lum*lum)-f(lum)**2,0))**2; suma=suma+f(c)*w[...,None]; peso=peso+w
    return suma/peso[...,None]
def ambar(t,dentro,linea='33190F'):
    az=np.random.default_rng(4); g=lambda s:(lambda r:(r-r.mean())/r.std())(suave(az.standard_normal((t.N,t.N)).astype(np.float32),s*t.u)); den=t.alfa>.5
    a=t.alfa_cruda; c=t.cruda; c=np.where(a[...,None]>.999,c,suave(c*a[...,None],3)/np.maximum(suave(a,3),1e-4)[...,None]); c=kuwahara(c,max(round(5*t.u),2)); lum=(c@np.array([.3,.59,.11],np.float32))[...,None]
    c=c+(hexc('7A2C12')-c)*.45*paso(lum,.34,.05) # sombras de castana
    m=c.mean(2,keepdims=True); c=np.clip(m+(c-m)*1.12,0,1); c=c*(1+.035*(g(38)*.6+g(12)*.4)[...,None])*(1+.016*g(1.2)[...,None])
    L=np.array([-.52,.62,.60],np.float32); q=suave((t.n*L/np.linalg.norm(L)).sum(-1),3*t.u); ve=1-.6*suave(dentro,5*t.u) # volumen: aguada de castana en la sombra y en los cantos, y miel clara donde da la luz
    m=(paso(q,.45,-.15)*.40*ve)[...,None]; c=c*(1-m)+hexc('B0480F')*m; m=(paso(q,.62,.95)*.32*ve*paso(lum[...,0],.12,.40))[...,None]; c=c*(1-m)+hexc('FFDF86')*m; m=(paso(suave(t.n[...,2],2*t.u),.62,.15)*.28*ve)[...,None]; c=c*(1-m)+hexc('A23C0C')*m
    c=c+(hexc('FFFBEA')-c)*.90*paso(lum,.72,.86)*(1-dentro[...,None]) # brillos de mojado, encima de la aguada
    k=max(int(2.5*t.u),1); M=lambda q,a,b:np.roll(q,(b,a),(0,1)); salto=0 # los cantos de lo roto cogen la luz; Toma.linea solo pinta los rincones
    for dx,dy in ((k,0),(0,k),(k,k),(k,-k)): salto=np.maximum(salto,1-(M(t.n,dx,dy)*M(t.n,-dx,-dy)).sum(-1))
    m=(suave(paso(salto,.035,.09),1.2*t.u)*paso(t.ao,.90,.97)*cv2.erode(t.alfa,np.ones((int(16*t.u)|1,)*2))*.60)[...,None]; c=c*(1-m)+hexc('FFF0B4')*m
    m=(t.chispa(.955)*den*.92)[...,None]; c=c*(1-m)+hexc('FFFDF0')*m # brillos de mojado
    y,x=np.mgrid[0:t.N,0:t.N].astype(np.float32); raya=abs(((x*.55+y+g(20)*3*t.u)/(11*t.u))%1-.5); tapa=suave(dentro,6*t.u)
    h=paso(raya,.36,.42)*paso(q,.08,-.30)*.45*(1-tapa)*den
    tin=np.maximum(t.linea(14,3.0,.10)*np.clip(.97+.06*g(16),.8,1),h); mm=tin[...,None]; return np.clip(c,0,1)*(1-mm)+hexc(linea)*mm,np.maximum(den.astype(np.float32),tin)
def hace(x):
    ent,sal,lado,n=x; t=Toma(ent,n); d,_=lee(f'{ent}/{n}_dentro.png'); c,a=ambar(t,d[...,0]); s=np.dstack([np.clip(c,0,1)[...,::-1]*a[...,None],a]).astype(np.float32)
    s=cv2.resize(s,(lado,lado),interpolation=cv2.INTER_AREA); s[...,:3]=np.where(s[...,3:]>1e-4,s[...,:3]/np.maximum(s[...,3:],1e-4),0); cv2.imwrite(f'{sal}/{n}.png',(np.clip(s,0,1)*255).round().astype(np.uint8))
if __name__=='__main__':
    ent,sal,lado=sys.argv[1],sys.argv[2],int(sys.argv[3]); tomas=sys.argv[4:] or sorted(os.path.basename(p)[:-10] for p in glob.glob(f'{ent}/*_datos.png'))
    with Pool(4) as p: p.map(hace,[(ent,sal,lado,n) for n in tomas])
