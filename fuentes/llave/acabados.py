# Acabados de dibujo para la imagen de la llave: python3 fuentes/llave/acabados.py carpeta_de_tomas carpeta_de_salida lado [vistas] [acabados]
# Parte de lo que deja llave.py (vista_cruda, vista_normal y vista_datos). La linea sale de la silueta y de los saltos de forma y de
# distancia; las sombras planas, de la direccion de cada superficie, con reflejos de metal repartidos en bandas.
import sys, os
from multiprocessing import Pool
import numpy as np, cv2
def suave(x,s): return cv2.GaussianBlur(x,(0,0),s)
def paso(x,a,b): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def hexc(h): return np.array([int(h[i:i+2],16)/255 for i in (0,2,4)],np.float32)
def lee(r): a=cv2.imread(r,cv2.IMREAD_UNCHANGED); a=a.astype(np.float32)/(65535 if a.dtype==np.uint16 else 255); return a[...,2::-1],a[...,3]
def norm(v): return v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-6)
def engorda(m,r): # crece r pixeles con borde suave
    d=cv2.distanceTransform((m<.5).astype(np.uint8),cv2.DIST_L2,5); return np.clip(r-d+.5,0,1)
class Toma:
    def __init__(s,carpeta,vista):
        s.cruda,s.alfa_cruda=lee(f'{carpeta}/{vista}_cruda.png'); n,s.alfa=lee(f'{carpeta}/{vista}_normal.png'); d,_=lee(f'{carpeta}/{vista}_datos.png')
        s.N=s.alfa.shape[0]; dentro=(s.alfa>.5)[...,None]; s.n=norm(np.where(dentro,n*2-1,[0,0,1])).astype(np.float32); s.z=np.where(s.alfa>.5,d[...,0],0); s.ao=np.where(s.alfa>.5,d[...,1],1); s.cobre=np.where(s.alfa>.5,paso(d[...,2],.12,.95),0)[...,None]
        s.u=s.N/1600 # unidad: un pixel a 1600
        g=suave(s.n,5*s.u); liso=((np.linalg.norm(g,axis=-1)>.975)&(suave(s.ao,3*s.u)>.90)).astype(np.float32); liso=cv2.morphologyEx(cv2.morphologyEx(liso,cv2.MORPH_CLOSE,np.ones((int(9*s.u)|1,)*2)),cv2.MORPH_OPEN,np.ones((int(13*s.u)|1,)*2))
        s.liso=paso(suave(liso,2.5*s.u),.4,.6) # lo que es plano
    def linea(s,silueta,interior,umbral=.13): # tinta de 0 a 1; el borde de fuera mas gordo que las lineas de dentro
        k=max(int(2*s.u),1); salto=0; hondo=0
        for dx,dy in ((k,0),(0,k),(k,k),(k,-k)):
            M=lambda q,x,y:np.roll(q,(y,x),(0,1)); salto=np.maximum(salto,1-(M(s.n,dx,dy)*M(s.n,-dx,-dy)).sum(-1)); hondo=np.maximum(hondo,abs(M(s.z,dx,dy)+M(s.z,-dx,-dy)-2*s.z))
        rincon=paso(.93-s.ao,0,.12) # solo donde la forma se mete hacia dentro, no en los cantos que sobresalen
        raya=((salto>umbral)&(rincon>.25))|(hondo>.012); raya&=cv2.erode((s.alfa>.5).astype(np.uint8),np.ones((3,3)))>0
        num,et,st,_=cv2.connectedComponentsWithStats(raya.astype(np.uint8),connectivity=8); raya=np.isin(et,np.where(st[:,4]>90*s.u**2)[0][1:]) # fuera motas
        dentro=engorda(raya.astype(np.float32),interior*s.u)*(s.alfa>.5); libre=(s.alfa<.5).astype(np.uint8); num,et=cv2.connectedComponents(libre,connectivity=4); aire=et==et[0,0] # lo de fuera, sin contar los calados
        fuera=np.where(aire,engorda(s.alfa,silueta*s.u),engorda(s.alfa,min(silueta*.38,4.5)*s.u))*(1-paso(s.alfa,.3,.7)); canto=engorda((s.alfa<.5).astype(np.float32),silueta*.22*s.u)*(s.alfa>.5)
        return np.clip(np.maximum(np.maximum(suave(dentro,.8*s.u),fuera),canto),0,1)
    def luz(s): # cuanto recibe cada punto, mezclando la luz con el reflejo de un cielo claro y un suelo oscuro
        L=norm(np.array([-.52,.62,.60],np.float32)); d=(s.n*L).sum(-1); r=2*s.n[...,2:]*s.n-np.array([0,0,1],np.float32); cielo=.5+.5*np.sin(3.1*(r[...,1]*.85-r[...,0]*.55)+.5)
        q=suave(d*.62+cielo*.42,1.2*s.u); q=q-.30*paso(.90-s.ao,0,.5); return q+max(.76-float(np.median(q[(s.alfa>.5)&(s.cobre[...,0]>.05)])),0) # si la hoja mira a otro lado, la luz la sigue
    def chispa(s,corte=.965):
        H=norm(np.array([-.50,.58,1.35],np.float32)); return paso(suave((s.n*H).sum(-1),1.5*s.u),corte,corte+.006)*(1-s.liso)
    def banda(s): # brillo de dibujo: dos franjas en diagonal que solo cruzan lo que es plano
        y,x=np.mgrid[0:s.N,0:s.N].astype(np.float32)/s.N; k=(x*.92+y*.40)*3.4; f=k%1; b=paso(f,.10,.115)*(1-paso(f,.30,.315))+paso(f,.36,.375)*(1-paso(f,.42,.435)); return b*s.liso
    def filo(s,lado,a=.50,b=.60): # luz por detras en el contorno del objeto
        return paso(1-s.n[...,2]+.35*(s.n[...,:2]*norm(np.array(lado,np.float32))).sum(-1)-.25,a,b)*paso(s.n[...,0]*lado[0],.25,.45)
LATON=['5A2F12','B06A16','EDAA2B','FFE28A']; COBRE=['571A12','A83A16','EB7327','FFC27A']
def plano(t,laton=LATON,cobre=COBRE,cortes=(.12,.44,.93),b=.012):
    q=t.luz(); c=lambda P:sum((np.zeros(3,np.float32),),hexc(P[0]))[None,None]; A,B=c(laton),c(cobre)
    for i,k in enumerate(cortes): m=paso(q,k-b,k+b)[...,None]; A=A*(1-m)+hexc(laton[i+1])*m; B=B*(1-m)+hexc(cobre[i+1])*m
    k=t.cobre; k=paso(k,.32,.62); return A*(1-k)+B*k
def monta(t,color,tinta,tono,alfa=None): # color con la tinta encima; alfa: lo que cubre
    m=tinta[...,None]; return color*(1-m)+hexc(tono)*m, np.maximum(np.where(t.alfa>.5,1,0),tinta) if alfa is None else alfa
def anime(t):
    c=plano(t); f=(t.banda()*.55)[...,None]; c=c*(1-f)+hexc('FFE9A6')*f; s=t.chispa()[...,None]; c=c*(1-s)+hexc('FFFBE6')*s; return monta(t,c,t.linea(13,3.2),'0D0A10')
def pintada(t):
    import subprocess,tempfile
    f=tempfile.mktemp('.png'); g=tempfile.mktemp('.png'); a=np.dstack([t.cruda[...,::-1],t.alfa_cruda]); cv2.imwrite(f,(a*255).round().astype(np.uint8)); subprocess.run([sys.executable,os.path.join(os.path.dirname(os.path.abspath(__file__)),'pintado.py'),f,g],check=True); r=lee(g); os.remove(f); os.remove(g); return r
def actual(t): return pintada(t)
def anime_metal(t):
    c,_=pintada(t); c=np.where((t.alfa>.5)[...,None],c,0); c=np.clip((c-.5)*1.12+.52,0,1); s=(t.chispa(.972)*.85)[...,None]; c=c*(1-s)+hexc('FFFAE0')*s; return monta(t,c,t.linea(14,3.4),'0A080C')
def comic(t):
    c=plano(t,['8A4A14','E09A22','FFC93C','FFF0A8'],['7E2412','D9531E','FF8A33','FFD59A'],(.02,.34,.95)); q=t.luz(); p=15*t.u; y,x=np.mgrid[0:t.N,0:t.N].astype(np.float32); a=(x+y)/p*.7071; b=(y-x)/p*.7071; r=np.hypot(a%1-.5,b%1-.5)
    radio=.62*np.sqrt(np.clip((.84-q)/.84,0,1)); m=(paso(radio-r,-.04,.04)*.62)[...,None]; k=paso(t.cobre,.32,.62); osc=hexc('7A3A10')*(1-k)+hexc('6E1A12')*k; c=c*(1-m)+osc*m; s=t.chispa()[...,None]; c=c*(1-s)+1*s; return monta(t,c,t.linea(17,4.2),'0B0910')
def nocturna(t):
    c=plano(t,['231B4A','6B3A5A','E08A35','FFE09A'],['2A1448','7A2348','E8602E','FFBE80'],(.18,.50,.93)); f=t.filo((.9,-.25),.42,.50)[...,None]; c=c*(1-f)+hexc('6FD3FF')*f; g=(t.banda()*.45)[...,None]; c=c*(1-g)+hexc('FFB56A')*g; s=t.chispa()[...,None]; c=c*(1-s)+hexc('FFF6DC')*s; return monta(t,c,t.linea(13,3.2),'07061A')
TINTA_DIA=dict(laton=('E3B45A','9A6532'),cobre=('D9773F','8C3B26'),luz='FFF1CC',linea='33190F',raya=.55); TINTA_NOCHE=dict(laton=('E9A548','5A3468'),cobre=('E4622F','5E1F52'),luz='FFE3A6',linea='120A24',raya=.70,filo='7CC8F2')
def tinta(t,P=TINTA_DIA):
    az=np.random.default_rng(4); g=lambda s:(lambda r:(r-r.mean())/r.std())(suave(az.standard_normal((t.N,t.N)).astype(np.float32),s*t.u)); mancha=g(38)*.6+g(12)*.4; q=t.luz(); k=paso(t.cobre,.15,.80)
    base=hexc(P['laton'][0])*(1-k)+hexc(P['cobre'][0])*k; som=hexc(P['laton'][1])*(1-k)+hexc(P['cobre'][1])*k; m=(paso(q,.55,.15)*.72)[...,None]; c=base*(1-m)+som*m; m=(paso(q,.66,.92)*.75)[...,None]; c=c*(1-m)+hexc(P['luz'])*m
    if 'filo' in P: m=(suave(t.filo((.9,-.25),.36,.54),1.5*t.u)*.80)[...,None]; c=c*(1-m)+hexc(P['filo'])*m # aguada azul en el canto
    c=c*(1+.045*mancha[...,None])*(1+.018*g(1.2)[...,None])
    y,x=np.mgrid[0:t.N,0:t.N].astype(np.float32); raya=abs(((x*.55+y+g(20)*3*t.u)/(11*t.u))%1-.5); h=paso(raya,.36,.42)*paso(q,.24,.10)*P['raya']; tin=np.maximum(t.linea(10,2.8)*np.clip(.97+.06*g(16),.8,1),h*(t.alfa>.5)); return monta(t,np.clip(c,0,1),tin,P['linea'])
def tinta_noche(t): return tinta(t,TINTA_NOCHE)
def pegatina(t):
    c,a=anime(t); f=engorda(a,24*t.u); sombra=suave(engorda(a,25*t.u),7*t.u); sombra=np.roll(sombra,(int(10*t.u),int(5*t.u)),(0,1))*.5; m=a[...,None]; c=c*m+hexc('FBF1DA')*(1-m); A=f+sombra*(1-f); c=(c*f[...,None]+hexc('0A0818')*(sombra*(1-f))[...,None])/np.maximum(A,1e-4)[...,None]; return c,A
ACABADOS=dict(actual=actual,anime=anime,anime_metal=anime_metal,comic=comic,nocturna=nocturna,tinta=tinta,tinta_noche=tinta_noche,pegatina=pegatina)
def hace(x):
    ent,sal,lado,vista,nombres=x; t=Toma(ent,vista)
    for n in nombres:
        c,a=ACABADOS[n](t); s=np.dstack([np.clip(c,0,1)[...,::-1]*a[...,None],a]).astype(np.float32); s=cv2.resize(s,(lado,lado),interpolation=cv2.INTER_AREA); s[...,:3]=np.where(s[...,3:]>1e-4,s[...,:3]/np.maximum(s[...,3:],1e-4),0); cv2.imwrite(f'{sal}/{vista}__{n}.png',(np.clip(s,0,1)*255).round().astype(np.uint8))
if __name__=='__main__':
    ent,sal,lado=sys.argv[1],sys.argv[2],int(sys.argv[3]); vistas=sys.argv[4].split(',') if len(sys.argv)>4 else ['diagonal']; nombres=sys.argv[5].split(',') if len(sys.argv)>5 else list(ACABADOS)
    with Pool(min(4,len(vistas))) as p: p.map(hace,[(ent,sal,lado,v,nombres) for v in vistas])
