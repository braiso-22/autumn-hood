# Genera encapuchado.glb: blender -b --python fuentes/encapuchado/ropa.py -- carpeta_de_salida
# Despues hay que pasarle manto.py, que le anade la forma con la que lleva el farolillo
# Ropa hecha jirones sobre el cuerpo base. Cada prenda es una superficie S(u,v) con grosor y borde rasgado
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from cuerpo import *
del PARTS['base'] # el maniqui queda tapado por la ropa
CAPUCHA,CAPA,BUFANDA,PANO_I,PANO_D,PANO_L,PANT,VUELTA,VENDA='6B624F','5F5745','6D6349','4F4938','6B624D','5B533F','2B302B','5A5548','777063'
AZULON,GRANATE,HILO,HILO2='3F5052','4E332E','5E5540','342F25'
rnd=random.Random(11)
_lin=lin
def lin(h,claro=(PIEL,)): return _lin(h)*(np.array([.71,.665,.61]) if h not in (AZULON,GRANATE,PANT,HILO) else np.array([.85,.80,.72]))
def curva(pts,n=200): # perfil suave por longitud de arco
    P=np.array(pts,float); s=np.r_[0,np.cumsum(np.hypot(*np.diff(P,axis=0).T))]; q=np.linspace(0,s[-1],n); A=np.c_[np.interp(q,s,P[:,0]),np.interp(q,s,P[:,1])]
    for _ in range(60): A[1:-1]=(A[:-2]+2*A[1:-1]+A[2:])/4
    x=np.linspace(0,1,n); return lambda v: (float(np.interp(v,x,A[:,0])),float(np.interp(v,x,A[:,1]))),s[-1]
def jirones(paso,hondo,fino=.12,cerrado=True): # perfil rasgado: picos desiguales con dientes pequenos
    k=[0]
    while k[-1]<1: k.append(k[-1]+paso*rnd.uniform(.35,1.6))
    k[-1]=1; h=[(rnd.uniform(.45,1) if i%2 else rnd.uniform(0,.35))*hondo for i in range(len(k))]
    if cerrado: h[-1]=h[0]
    m=int(1/paso*7); d=[rnd.uniform(-1,1)*fino*hondo for _ in range(m+1)]; d[-1]=d[0]
    return lambda t: max(float(np.interp(t,k,h))+float(np.interp(t,np.linspace(0,1,m+1),d)),0)
class Tela:
    """S(u,v)->punto; uv(u,v)->metros; signo: hacia donde mira la cara buena"""
    def __init__(s,S,uv,fuera): s.S=S; s.uv=uv; s.polo=None; n=s._n(.37,.5); s.sg=1 if n.dot(fuera(S(.37,.5)))>0 else -1
    def _d(s,u,v,e=.003): a,b=max(u-e,0),min(u+e,1); c,d=max(v-e,0),min(v+e,1); return (s.S(b,v)-s.S(a,v))/(b-a),(s.S(u,d)-s.S(u,c))/(d-c)
    def _n(s,u,v): a,b=s._d(u,v); n=a.cross(b); return n.normalized() if n.length>1e-9 and not (s.polo and v>.985) else (s.polo or Vector((0,0,1)))*getattr(s,'sg',1)
    def n(s,u,v): return s._n(u,v)*s.sg
    def p(s,u,v,h=0): return s.S(u,v)+s.n(u,v)*h
def lamina(name,T,nu,nv,col,lim=lambda u:(0,1),grosor=.005,cerrada=False,dentro=.5,junta=1.): # junta>1: filas mas juntas en el primer borde
    v,f,c,uv=[],[],[],[]; W=nu+1
    for capa in (0,1):
        for j in range(nv+1):
            for i in range(W):
                u=i/nu; a,b=lim(u); w=a+(b-a)*(j/nv)**junta; v.append(T.p(u,w,-grosor*capa)); uv.append(T.uv(u,w)); q=col(u,w) if callable(col) else col
                borde=1+.10*ss(.85,1,j/nv); c.append(q*(dentro if capa else borde))
    o=W*(nv+1); g=lambda i,j,k: k*o+j*W+i; F=lambda *q: f.append(q if T.sg>0 else q[::-1])
    for j in range(nv):
        for i in range(nu): F(g(i,j,0),g(i+1,j,0),g(i+1,j+1,0),g(i,j+1,0)); F(g(i,j,1),g(i,j+1,1),g(i+1,j+1,1),g(i+1,j,1))
    for i in range(nu): F(g(i,nv,0),g(i+1,nv,0),g(i+1,nv,1),g(i,nv,1)); F(g(i,0,0),g(i,0,1),g(i+1,0,1),g(i+1,0,0))
    if not cerrada:
        for j in range(nv): F(g(0,j,0),g(0,j+1,0),g(0,j+1,1),g(0,j,1)); F(g(nu,j,0),g(nu,j,1),g(nu,j+1,1),g(nu,j+1,0))
    add(name,v,f,c,uv)
def tubo(pts,r,col,name='hilo',seg=5):
    n=len(pts); d=(Vector(pts[-1])-Vector(pts[0])); ref=(1,0,0) if abs(d.x)<.7*d.length else (0,0,1); rr=[r*(.75 if i in (0,n-1) else 1) for i in range(n)]; v,f,_=loft(pts,rr,rr,ref=ref,seg=seg); add(name,v,f,col)
def hilo(p,d,l,col,r=.0013): # hebra suelta que cae
    d=Vector(d).normalized(); q=Vector((rnd.uniform(-1,1),rnd.uniform(-1,1),rnd.uniform(-1,.2)))*.55; tubo([Vector(p)+d*l*t+q*l*t*t+Vector((0,0,-.35*l*t*t)) for t in (-.15,.35,.7,1)],r,col,seg=3)
def flecos(T,borde,sale,n,largo,col): # borde(t)->(u,v), sale: +-1 en v hacia fuera
    for i in range(n):
        u,w=borde((i+rnd.random())/n); _,dv=T._d(u,w); l=largo*rnd.uniform(.35,1)*(2.0 if rnd.random()<.08 else 1); hilo(T.p(u,w,-.002),dv.normalized()*sale,l,col*rnd.uniform(.8,1.25))
def puntada(T,a,b,r=.0026,alto=.0045,col=None,base=.001): tubo([T.p(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,base+alto*math.sin(math.pi*t)**.6-.002*(t in (0,1))) for t in (0,.12,.3,.5,.7,.88,1)],r,lin(HILO)*rnd.uniform(.85,1.1) if col is None else col,seg=6)
def metros(T,u,v): a,b=T._d(u,v); return a.length,b.length
def costura(T,a,b,n,largo=.022,r=.0024,surco=True): # linea cosida con puntadas cruzadas
    su,sv=metros(T,(a[0]+b[0])/2,(a[1]+b[1])/2); dx,dy=(b[0]-a[0])*su,(b[1]-a[1])*sv; L=math.hypot(dx,dy); nx,ny=-dy/L/su,dx/L/sv
    if surco: tubo([T.p(a[0]+(b[0]-a[0])*t/16,a[1]+(b[1]-a[1])*t/16,.0002) for t in range(17)],.0022,lin(HILO2)*.35)
    for i in range(n): t=(i+.5+rnd.uniform(-.2,.2))/n; u,v=a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t; k=largo/2*rnd.uniform(.8,1.2); z=rnd.uniform(-.25,.25)*k; puntada(T,(u-nx*k+z/su,v-ny*k),(u+nx*k,v+ny*k+z/sv),r)
def parche(name,T,uc,vc,an,al,col,giro=0.,alto=.0040,cose=True,n=12,rasgo=.10):
    su,sv=metros(T,uc,vc); cg,sn=math.cos(giro),math.sin(giro); fa,fb=rnd.uniform(0,9),rnd.uniform(0,9)
    def loc(a,b): x,y=a*an/2,b*al/2; return uc+(x*cg-y*sn)/su,vc+(x*sn+y*cg)/sv
    v,f,uv,c=[],[],[],[]
    for j in range(n+1):
        for i in range(n+1):
            a,b=2*i/n-1,2*j/n-1; m=1-rasgo*(.5+.5*noise.noise(Vector((a*2.3+fa,b*2.3+fb,0)))+.35*((i*7+j*5)%3-1)); e=max(abs(a),abs(b)); A,B=(a*m,b*m) if e>.99 else (a*(1-rasgo*.4*e),b*(1-rasgo*.4*e))
            u,w=loc(A,B); h=alto*(1-ss(.80,1.0,e))+.0004; v.append(T.p(u,w,h)); uv.append((A*an/2*1.1+.3,B*al/2*1.1)); c.append(col*(1-.25*ss(.8,1,e)))
    for j in range(n):
        for i in range(n): q=(j*(n+1)+i,j*(n+1)+i+1,(j+1)*(n+1)+i+1,(j+1)*(n+1)+i); f.append(q if T.sg>0 else q[::-1])
    add(name,v,f,c,uv)
    if cose:
        for lado in range(4):
            k=max(2,round((an if lado%2==0 else al)/.021))
            for i in range(k):
                q=-1+2*(i+.5+rnd.uniform(-.15,.15))/k; d=.020/((al if lado%2==0 else an)/2)/2; s=-1 if lado<2 else 1; g=q+rnd.uniform(-.1,.1)
                A,B=((q,s*(1-d*1.1)),(g,s*(1+d*.8))) if lado%2==0 else ((s*(1-d*1.1),q),(s*(1+d*.8),g)); puntada(T,loc(*A),loc(*B),.0018,.0030,base=.0025)
def agujero(T,uc,vc,r):
    su,sv=metros(T,uc,vc); v=[T.p(uc,vc,.0012)]; k=14; f=[]; R=[r*rnd.uniform(.55,1.15) for _ in range(k)]
    for i in range(k): t=2*math.pi*i/k; v.append(T.p(uc+R[i]*math.cos(t)*.75/su,vc+R[i]*1.3*math.sin(t)/sv,.0010)); f.append((0,1+i,1+(i+1)%k)if T.sg>0 else (0,1+(i+1)%k,1+i))
    add('hilo',v,f,lin('14120E'))
    for i in range(k): t=2*math.pi*i/k; hilo(v[1+i],T.S(uc,vc)-v[1+i],R[i]*rnd.uniform(.4,.9),lin(HILO)*.8,.0010)
    for q in (-.35,.2): puntada(T,(uc-r*.8/su,vc+q*r/sv),(uc+r*.8/su,vc+(q+.2)*r/sv),.0010,.0008,lin(HILO)*.7)
radial=lambda p: Vector((p.x,p.y,0))

# ---------- capucha: saco con la abertura delante y la punta caida atras. Por abajo se estrecha, pasa por dentro de la bufanda y cierra en los hombros, junto al cuello
grupo('capucha')
CC=Vector((0,.014,.712)); EJ=dirh(0,-.42); UP=(Vector((0,0,1))-EJ*EJ.z).normalized()
AB=[(-math.pi,1.02),(-2.6,.98),(-2.0,.95),(-1.25,.93),(-.70,.81),(-.25,.745),(.15,.72),(.55,.670),(.95,.72),(1.35,.88),(2.0,.95),(2.6,.98),(math.pi,1.02)]; jc=jirones(.060,1.0)
ROTO=.56 # desgarron
BUF=((.608,.133,.07,.026,.022,0.),(.596,.139,-.12,.029,.023,2.),(.578,.135,.12,.027,.021,4.)) # vueltas de la bufanda: altura, radio, inclinacion, grosores y fase
def bufanda_z(a): return max(z+inc*R*math.sin(a) for z,R,inc,*_ in BUF[:2])-.038*max(math.cos(a),0)**1.3+.027 # lo alto de la bufanda en cada direccion
RC=np.linspace(.05,.27,111); perfil=lambda z: np.convolve(np.pad(np.interp(RC,[.070,.078,.090,.102,.114,.130,.150,.175,.200,.225,.27],z),3,'edge'),np.ones(7)/7,'valid') # de los hombros hacia fuera
ZD,ZT=perfil([-.046,-.036,-.024,-.010,.002,.010,.014,.019,.028,.040,.055]),perfil([-.046,-.036,-.024,-.010,.002,.007,.005,-.004,-.012,-.012,-.005]) # altura sobre la bufanda, por delante y por detras: ahi cuelga mas, para tapar la nuca
def cuello_r(p): return math.hypot(p.x,(p.y-.004)/.94)
def suelo(p): q=cuello_r(p); a=math.atan2(p.x,-p.y); k=ss(.085,.115,q); b=ss(.45,-.35,math.cos(a)); return k*bufanda_z(a)+(1-k)*.635+(1-b)*float(np.interp(q,RC,ZD))+b*float(np.interp(q,RC,ZT))
def saco(d):
    up=max(d.z,0); ab=max(-d.z,0); p=Vector((d.x*.226*(1-.10*up*up+.05*ab),d.y*.236*(1-.06*up*up),d.z*.322))
    if d.z<0: p.z=(suelo(CC+p)-CC.z)*math.sqrt(1-min(math.hypot(d.x,d.y),1)**6) # media bolsa de abajo
    return p
def rayo(fi,th): return EJ*math.cos(th)+(UP*math.cos(fi)+Vector((1,0,0))*math.sin(fi))*math.sin(th)
HUECO=[max([t for t in np.linspace(.8,2,241) if rayo(fi,t).z<0 and cuello_r(CC+saco(rayo(fi,t)))<.072],default=0) for fi in np.linspace(-math.pi,math.pi,361)] # por donde sale el cuello: la abertura llega hasta detras de el
def abre(u):
    fi=(u-.5)*2*math.pi; h=float(np.interp(fi,np.linspace(-math.pi,math.pi,361),HUECO)); t=float(np.interp(fi,[a for a,_ in AB],[b for _,b in AB])); w=1-ss(1.0,2.0,abs(fi)); q=abs(fi-ROTO-.02)/.085
    return max(t+jc(u)*(.035+.045*w)*(1-.8*ss(2.2,2.6,abs(fi)))-.02*w+.19*max(1-q,0)**.8,h)
PUNTA=Vector((.50,.56,.66)).normalized()
def S_cap(u,v): # campana: estrecha arriba, ancha abajo
    fi=(u-.5)*2*math.pi; th=.28+(math.pi-.28)*v; d=rayo(fi,th); up=max(d.z,0)
    g=math.acos(max(min(d.dot(PUNTA),1),-1)); k=1+.034*noise.noise(d*2.3+Vector((3,1,5)))+.020*noise.noise(d*5+Vector((1,7,2)))+.012*math.cos(7*fi+2*math.sin(2*fi)+3*th)*ss(1.2,.6,th)
    k-=.028*math.exp(-((g-.38)/.13)**2)*(.6+.4*math.cos(3*fi)) # la tela se frunce alrededor de la punta
    k+=.016*math.sin(d.x*9+d.y*7+up*13)*ss(.1,.5,up)*ss(1.6,.5,g)
    if d.z<0: k=1+(k-1)*ss(.12,.21,cuello_r(CC+saco(d))) # junto a la bufanda, sin arrugas
    p=CC+saco(d)*k
    p+=(PUNTA*.036+Vector((.008,.010,-.012)))*math.exp(-(g/.20)**2)
    if fi>ROTO: p+=(EJ*.012-UP*.004)*math.exp(-((fi-ROTO-.08)/.10)**2)*ss(abre(u)+.22,abre(u),th) # la solapa rota se levanta
    return p
def uv_cap(u,v): th=.28+(math.pi-.28)*v; return ((u-.5)*2*math.pi*math.sin(th)*.235,th*.265)
vt=lambda th: (th-.28)/(math.pi-.28)
CAP=Tela(S_cap,uv_cap,lambda p: p-CC); fu=lambda fi: fi/(2*math.pi)+.5
SEAM=-.20
def col_cap(u,v): fi=(u-.5)*2*math.pi; return lin(CAPUCHA)*(1.0 if fi>SEAM else .93)*(1+.10*noise.noise(S_cap(u,v)*9))
CAP.polo=-EJ
lamina('capucha',CAP,190,30,col_cap,lambda u:(vt(abre(u)),1),.006,cerrada=True,dentro=.30,junta=1.5)
flecos(CAP,lambda t:(t,vt(abre(t))),-1,120,.007,lin(CAPUCHA)*1.1)
CAP.polo=None
costura(CAP,(fu(SEAM-.10),vt(.72)),(fu(SEAM),vt(1.55)),8,.030); costura(CAP,(fu(SEAM),vt(1.55)),(fu(SEAM),vt(2.8)),6,.026)
parche('capucha',CAP,fu(-.60),vt(1.34),.140,.150,lin(AZULON),.10)
agujero(CAP,fu(.45),vt(1.42),.0055)
for fi,th in ((.05,1.95),(1.55,1.2),(-1.3,1.15),(.9,2.1)): # nudos
    for _ in range(5): hilo(CAP.p(fu(fi),vt(th),.001),CAP.n(fu(fi),vt(th))+Vector((rnd.uniform(-1,1),rnd.uniform(-1,1),rnd.uniform(-1,1))),.018,lin(HILO)*.8,.0016)

# ---------- capa
grupo('capa')
PC,LC=curva([(.096,.606),(.108,.601),(.146,.574),(.184,.522),(.212,.45),(.234,.37),(.250,.28),(.264,.19),(.276,.080)])
def lados(v): return .48+.20*ss(0,.55,v),.46+.10*v
def S_capa(u,v):
    a,b=lados(v); az=a+(2*math.pi-a-b)*u; r,z=PC(v); A=ss(.10,1,v); r+=A*(.020*math.cos(7*az+1.5*math.sin(2*az+1)+.8*v)+.011*math.cos(13*az+2+1.4*math.sin(3*az)-1.5*v))+.010*noise.noise(Vector((math.cos(az)*2,math.sin(az)*2,z*5)))*A
    b_=.17*(1-ss(0,.07,u))+.12*(1-ss(0,.06,1-u)); r*=1-b_*A*.6; z-=.045*(1-ss(0,.22,v))*ss(-.2,.7,math.cos(az)); return Vector((r*math.sin(az),-r*math.cos(az)*.86+.012,z))
def uv_capa(u,v): a,b=lados(v); return ((a+(2*math.pi-a-b)*u-math.pi)*PC(v)[0]*.93,v*LC)
jk=jirones(.045,.21); CPA=Tela(S_capa,uv_capa,radial)
lamina('capa',CPA,230,18,lambda u,v: lin(CAPA)*(1-.16*ss(.6,1,v))*(1+.12*noise.noise(S_capa(u,v)*8)),lambda u:(0,1-jk(u)),.005,dentro=.38)
flecos(CPA,lambda t:(t,1-jk(t)),1,230,.014,lin(CAPA)*1.1)
for lado in (0,1):
    for i in range(36): v=rnd.uniform(.12,.8); hilo(CPA.p(lado,v),(Vector((-1,0,-.5)) if lado==0 else Vector((1,0,-.5)))+Vector((0,rnd.uniform(-.6,.2),0)),rnd.uniform(.004,.013),lin(CAPA)*1.15)
parche('capa',CPA,.112,.37,.070,.070,lin(GRANATE),.12); parche('capa',CPA,.845,.42,.060,.085,lin(AZULON),-.10); parche('capa',CPA,.52,.55,.095,.080,lin(PANO_D)*.8,.2)
agujero(CPA,.105,.74,.013); agujero(CPA,.62,.70,.012); costura(CPA,(.115,.83),(.125,.76),3,.016,surco=False); costura(CPA,(.40,.50),(.44,.66),4,.022)

# ---------- chaleco de retales
grupo('chaleco')
PT_,LT=curva([(.030,.602),(.058,.594),(.090,.574),(.112,.530),(.124,.45),(.134,.36),(.146,.29),(.158,.214)])
def az_t(u): return -.10+(2*math.pi+.17)*u
def S_tun(u,v):
    az=az_t(u); r,z=PT_(v); r+=.010*ss(.90,.965,u)+.007*ss(.4,1,v)*math.cos(6*az+1)+.006*noise.noise(Vector((math.cos(az)*2.5,math.sin(az)*2.5,z*9))); return Vector((r*math.sin(az),-r*math.cos(az)*.87,z))
TUN=Tela(S_tun,lambda u,v:((az_t(u)-math.pi)*.125,v*LT),radial); jt=jirones(.055,.24); ut=lambda az:((az if az>-.05 else az+2*math.pi)+.10)/(2*math.pi+.17)
def col_tun(u,v):
    a=az_t(u); a=a if a<math.pi else a-2*math.pi
    c=PANO_D if (a<0 or u>.9) else PANO_I
    if abs(a)>1.15: c=PANO_L
    if 0<a<1.15 and v>.66 and u<.9: c='5E553F'
    if -1.15<a<0 and v<.42: c='7F7355'
    return lin(c)*(1+.12*noise.noise(S_tun(u,v)*10))
lamina('chaleco',TUN,170,18,col_tun,lambda u:(0,1-jt(u)),.0045,dentro=.35)
flecos(TUN,lambda t:(t,1-jt(t)),1,130,.014,lin(PANO_L)*1.2)
for v in np.linspace(.2,.8,26): hilo(TUN.p(1,v+rnd.uniform(-.01,.01)),(1,-.2,-.4),rnd.uniform(.004,.010),lin(PANO_D)*1.1)
for v in (.36,.60): # aspas gruesas del cierre
    for s in (-1,1): puntada(TUN,(ut(-.13)+0,v-s*.040),(ut(-.13)+.044,v+s*.040),.0046,.009+.003*s,lin(HILO)*.95,base=.004)
costura(TUN,(ut(-1.10),.44),(ut(-.22),.42),6,.024); costura(TUN,(ut(.16),.665),(ut(1.10),.66),7,.024); costura(TUN,(ut(-.62),.60),(ut(-.60),.80),4,.020)
parche('chaleco',TUN,ut(.66),.70,.080,.080,lin('756A4E'),.03,.011,rasgo=.05); parche('chaleco',TUN,ut(.66),.612,.084,.018,lin('83775A'),.03,.014,cose=False,n=8,rasgo=.05)
parche('chaleco',TUN,ut(-.92),.66,.050,.065,lin('7F7355'),-.05,.009,rasgo=.05); agujero(TUN,ut(.28),.80,.007)
# mangas
for s in (-1,1):
    grupo('brazo'+'DI'[s>0]); ej=(brazo_pt(s,1)-brazo_pt(s,0)).normalized(); e1=Vector((0,1,0)); e1=(e1-ej*ej.dot(e1)).normalized(); e2=ej.cross(e1); jm=jirones(.16,.12)
    def S_m(u,v,s=s,e1=e1,e2=e2): t=2*math.pi*u; r=.040+.010*v+.0025*math.sin(v*34+2*math.sin(t)); return brazo_pt(s,v*.84)+e1*(r*math.cos(t))+e2*(r*math.sin(t)*.95)
    M_=Tela(S_m,lambda u,v:(u*.28,v*.24),lambda p,s=s: p-brazo_pt(s,.42)); lamina('chaleco',M_,40,14,lin(PANO_L),lambda u,jm=jm:(0,1-jm(u)),.004,cerrada=True,dentro=.35); flecos(M_,lambda t,jm=jm:(t,1-jm(t)),1,26,.010,lin(PANO_L)*1.2)

# ---------- bufanda: tres vueltas y un cabo que cuelga
grupo('bufanda')
for k,(z,R,inc,ra,rb,f0) in enumerate(BUF):
    n=110; P=[]
    for i in range(n): a=2*math.pi*i/n; P.append(Vector((R*math.sin(a),-R*.94*math.cos(a)+.004,z+inc*R*math.sin(a)-.038*max(math.cos(a),0)**1.3+.004*math.sin(3*a+f0))))
    v,f,uv=loft(P,[ra]*n,[rb]*n,ref=lambda i:(math.sin(2*math.pi*i/n),-math.cos(2*math.pi*i/n),0),seg=22,cerrado=True,radio=lambda i,t,f0=f0:1+.10*math.cos(4*t+2.2*math.sin(2*math.pi*i/n*2+f0)+f0)+.06*math.cos(7*t+f0+4*math.sin(2*math.pi*i/n*3))+.17*noise.noise(Vector((math.cos(2*math.pi*i/n)*3+f0,math.sin(2*math.pi*i/n)*3,1.3*math.cos(t)+f0)))+.09*noise.noise(Vector((math.cos(2*math.pi*i/n)*9,math.sin(2*math.pi*i/n)*9+f0,2*math.sin(t)))))
    osc=[1+.55*((Vector(p)-P[i//23%n]).length/((ra+rb)/2)-1) for i,p in enumerate(v)]; add('bufanda',v,f,lin(BUFANDA)*(1-.05*k),uv,osc)
grupo('cabo')
def S_cabo(u,v): x=(u-.5)*(.068+.026*v+.012*math.sin(v*7)); return Vector((.062+.018*v+x,-.132-.050*ss(0,.20,v)+.012*v+.0095*math.cos(u*7+3.0*v+.8)*(.5+.5*v)+.012*noise.noise(Vector((u*2.6,v*3.2,4)))+.006*noise.noise(Vector((u*6,v*8,9)))+.25*abs(x)*.5,.574-.190*v+.10*x))
CB=Tela(S_cabo,lambda u,v:(u*.075,v*.19),lambda p: Vector((0,-1,0))); jb=jirones(.22,.16,cerrado=False)
lamina('bufanda',CB,34,14,lambda u,v: lin(BUFANDA)*(1-.13*math.cos(u*7+3.0*v+.8)+.25*noise.noise(Vector((u*6,v*8,9)))),lambda u:(0,1-jb(u)),.006,dentro=.5)
for i in range(30): u=(i+rnd.random())/30; hilo(CB.p(u,1-jb(u),-.003),(rnd.uniform(-.25,.25),0,-1),rnd.uniform(.008,.019),lin(BUFANDA)*rnd.uniform(.9,1.25),.0017)

# ---------- pantalon con vueltas y parches; pies vendados
for s in (-1,1):
    grupo('pierna'+'DI'[s>0])
    def S_p(u,v,s=s): t=-math.pi+2*math.pi*u; z=.285-.155*v; r=.057+.005*math.sin(math.pi*v)+.0040*math.sin(v*17+2*math.sin(t+s))*ss(.2,.6,v)+.004*noise.noise(Vector((math.cos(t)*2,math.sin(t)*2+s*4,z*16))); return Vector((s*(.062+.008*v)+r*math.sin(t)*.95,.003-r*math.cos(t)*1.03,z))
    PN=Tela(S_p,lambda u,v:(u*.38,v*.155),lambda p,s=s: Vector((p.x-s*.066,p.y,0))); lamina('pantalon',PN,48,16,lin(PANT),grosor=.004,cerrada=True)
    parche('capa',PN,.5+(.030 if s<0 else .035),.68,.044,.048,lin(GRANATE)*.8 if s<0 else lin('3A4C49'),.08*s,.0030)
    n=48; P=[Vector((s*.070+.056*math.sin(2*math.pi*i/n),.003-.059*math.cos(2*math.pi*i/n),.130+.003*math.sin(4*math.pi*i/n+s))) for i in range(n)]
    v,f,uv=loft(P,[.0090]*n,[.0190]*n,ref=lambda i:(math.sin(2*math.pi*i/n),-math.cos(2*math.pi*i/n),0),seg=16,cerrado=True,radio=lambda i,t,s=s:1+.10*noise.noise(Vector((math.cos(2*math.pi*i/48)*3,math.sin(2*math.pi*i/48)*3+s*5,2*math.sin(t))))*2); add('pantalon',v,f,lin(VUELTA),uv)
    M=Matrix.Rotation(s*.22,3,'Z'); pts=[(0,.004,.086),(0,.003,.064),(0,-.004,.045),(0,-.024,.036),(0,-.048,.032),(0,-.070,.029),(0,-.088,.026),(0,-.099,.024)]; ra=[.037,.037,.038,.041,.044,.042,.033,.008]; rb=[.037,.037,.037,.035,.032,.029,.021,.006]
    n=64; q=np.linspace(0,7,n); P=[Vector((s*PX,0,0))+M@Vector([float(np.interp(a,range(8),[p[k] for p in pts])) for k in range(3)]) for a in q]
    for _ in range(4): P=[P[0]]+[(P[i-1]+P[i]*2+P[i+1])/4 for i in range(1,n-1)]+[P[-1]]
    A=[float(np.interp(a,range(8),ra)) for a in q]; B=[float(np.interp(a,range(8),rb)) for a in q]; ba=loft(P,A,B,seg=36)[0]; fr=lambda i,t: (lambda p:((-(p.y*M[1][1]+(p.x-s*PX)*M[0][1]*-1)*.42-p.z*.88+(p.x-s*PX)*.38*s+.0025*math.sin(p.x*70+p.z*50))/.0165)%1)(ba[i*37+int(round(t*36/2/math.pi))%36]); dz=lambda i,t: 1-fr(i,t)
    v,f,uv=loft(P,A,B,seg=36,radio=lambda i,t:1+.125*ss(0,.12,1-dz(i,t))*(1-.75*(1-dz(i,t)))*(1 if i<n-3 else .4)); v=[Vector((p.x,p.y,max(p.z,0))) for p in v]; osc=[.38+.72*ss(0,.34,fr(i//37,2*math.pi*(i%37)/36)) for i in range(len(v))]; add('venda',v,f,lin(VENDA),uv,osc)
    v,f,uv=esfera((s*(PX-.002),.013,.034),(.036,.036,.033),None,20,14); add('venda',v,f,lin(VENDA)*.9,[(a*.25,b*.12) for a,b in uv])
from esqueleto import monta, peso, anima
if __name__=='__main__': rig=monta(brazo_pt); anima(rig); exporta('encapuchado',{'cabeza':cara()},rig,peso) # norma.py lo aprovecha todo menos esto
