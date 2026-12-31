# Genera norma.glb: el cuerpo y la ropa del encapuchado, sin capucha, con otra cabeza, el pelo y una hoja de arce de horquilla.
# blender -b --python fuentes/norma/norma.py -- carpeta_de_salida ; y despues, python3 fuentes/encapuchado/manto.py carpeta_de_salida/norma.glb
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','encapuchado'))
from ropa import *
from ropa import _lin # sin apagar, que lo de la ropa va sucio
def quita(pieza,fuera): # las partes de una pieza que son de esos grupos
    P=PARTS[pieza]; nu={}; 
    for i,g in enumerate(P['g']):
        if g not in fuera: nu[i]=len(nu)
    P['f']=[tuple(nu[i] for i in q) for q in P['f'] if all(i in nu for i in q)]
    for k in ('v','c','uv','g'): P[k]=[P[k][i] for i in nu]
del PARTS['cabeza'],PARTS['capucha']; quita('hilo',('capucha',)); quita('piel',('cabeza',)); quita('capa',('capucha',))
TEZ='F2C6A6'; k=_lin(TEZ)/_lin(PIEL); PARTS['piel']['c']=[c*k for c in PARTS['piel']['c']]
rz=random.Random(5)

# ---------- cara: ojos grandes y verdes con pestanas, cejas finas, colorete, pecas y una sonrisa pequena
OJO=(.395,-.215); RO=(.110,.150)
def rostro(W=2048,H=1024):
    q=2; W*=q; H*=q; u=(np.arange(W)+.5)/W; vv=(np.arange(H)+.5)/H; A,E=np.meshgrid((u-.5)*2*np.pi,(vv-.5)*np.pi); A=(A*np.cos(E*.85)).astype('f'); E=E.astype('f'); rng=np.random.default_rng(8)
    img=np.broadcast_to(srgb(TEZ),(H,W,3)).astype('f').copy(); px=np.pi/H
    def pinta(m,col): nonlocal img; m=np.clip(m,0,1)[...,None]; img=img*(1-m)+(col if isinstance(col,np.ndarray) and col.ndim==3 else srgb(col))*m
    def mancha(ax,ey,rx,ry,col,f): pinta(f*np.exp(-(((A-ax)/rx)**2+((E-ey)/ry)**2)),col)
    def elipse(ax,ey,rx,ry,suave=1.): d=np.sqrt(((A-ax)/rx)**2+((E-ey)/ry)**2); return np.clip(.5-(d-1)*min(rx,ry)/(px*1.5*suave),0,1)
    def trazo(pts,g): # linea con grosor por punto
        m=np.zeros_like(A); P=np.array(pts,'f')
        for (x0,y0),(x1,y1),g0,g1 in zip(P[:-1],P[1:],g[:-1],g[1:]):
            dx,dy=x1-x0,y1-y0; t=np.clip(((A-x0)*dx+(E-y0)*dy)/(dx*dx+dy*dy),0,1); d=np.hypot(A-x0-t*dx,E-y0-t*dy); m=np.maximum(m,np.clip(.5-(d-(g0+(g1-g0)*t))/(px*1.5),0,1))
        return m
    for s in (-1,1): mancha(s*.60,-.50,.17,.105,'E8735E',.50)
    mancha(0,-.44,.075,.045,'DE8F72',.35)
    for s in (-1,1): # pecas, pocas y pequenas
        for _ in range(11): r=rng.uniform(.0065,.0115); pinta(.55*elipse(s*(.47+rng.normal(0,.115)),-.455+rng.normal(0,.036),r,r,3.),'B96A45')
    for s in (-1,1):
        cx,cy=s*OJO[0],OJO[1]; rx,ry=RO; a=(A-cx)*s # a>0, hacia fuera
        dentro=elipse(cx,cy,rx,ry); pinta(dentro,'FFFBF4')
        ix,iy=cx-s*.010,cy-.004; irx,iry=.087,.126
        t=np.clip((E-(iy-iry))/(2*iry),0,1)[...,None]; iris=srgb('7CC48C')*(1-t)+srgb('1F5B48')*t
        pinta(dentro*elipse(ix,iy,irx,iry),'16382F'); pinta(dentro*elipse(ix,iy,irx*.90,iry*.92),iris.astype('f')); pinta(dentro*elipse(ix,iy+.008,irx*.50,iry*.55),'10201D')
        pinta(dentro*.45*np.clip((E-(cy+ry*.35))/(ry*.6),0,1),'2B1A1E') # sombra del parpado
        pinta(dentro*elipse(ix-.028,iy+.052,.025,.033),'FFFFFF'); pinta(dentro*.9*elipse(ix+.031,iy-.062,.013,.017),'EFFFF2')
        w=np.linspace(math.radians(168),math.radians(8),26); arco=[(cx+s*rx*1.02*math.cos(x),cy+ry*1.03*math.sin(x)) for x in w]; pinta(trazo(arco,list(np.interp(np.linspace(0,1,26),[0,.35,.8,1],[.004,.013,.019,.012]))),'3A1A16') # raya de arriba
        for x,l,g in ((52,.040,.0075),(30,.052,.0085),(9,.050,.0080)): x=math.radians(x); b=(cx+s*rx*math.cos(x),cy+ry*math.sin(x)); pinta(trazo([b,(b[0]+s*l*.62*math.cos(x*.75),b[1]+l*.42),(b[0]+s*l*1.02,b[1]+l*1.02)],[g,g*.72,.0012]),'3A1A16') # pestanas
        w=np.linspace(math.radians(215),math.radians(325),12); pinta(.55*trazo([(cx+s*rx*math.cos(x),cy+ry*math.sin(x)) for x in w],[.002]+[.0045]*10+[.002]),'8A4A38')
        w=np.linspace(0,1,14); pinta(trazo([(s*(.265+.235*x),.058+.050*math.sin(math.pi*(.18+.72*x))) for x in w],list(np.interp(w,[0,.3,1],[.010,.0125,.003]))),'9A4320') # cejas
    w=np.linspace(-1,1,21); pinta(trazo([(.078*x,-.712+.026*x*x) for x in w],list(.0072*np.sqrt(np.clip(1.05-np.abs(w)**2.2,0,1))+.0012)),'A2433C')
    mancha(0,-.752,.036,.014,'D9705F',.55)
    for s in (-1,1): mancha(s*.092,-.684,.014,.014,'C9785E',.45)
    return np.clip(img.reshape(H//q,q,W//q,q,3).mean((1,3)),0,1)
grupo('cabeza')
def sup_n(d): p=sup(d); k=ss(.05,-.95,d.z); return Vector((p.x*(1-.13*k),p.y*(1-.03*k),p.z)) # la barbilla, mas fina que la de su hermano
v,f,uv=esfera(HC,(1,1,1),nu=72,nv=44,shape=lambda q,d: sup_n(d)); add('cabeza',v,f,np.ones(3),uv)
v,f,uv=esfera(HC+sup_n(dirh(0,-.43))+Vector((0,.003,0)),(.0118,.0100,.0092),None,24,16); add('piel',v,f,_lin('EBAF90'),grad=.08)

# ---------- pelo: un casco pegado a la cabeza y, encima, mechones ondulados que caen por detras de los hombros
OSCURO,COBRE,CLARO=_lin('74200F'),_lin('AE3A18'),_lin('D9692F')
def H(az,el,sale): d=dirh(az,el); return HC+sup(d)+d*sale
def raiz_del_pelo(az): a=abs((az+math.pi)%(2*math.pi)-math.pi); return .74-1.97*ss(.62,1.35,a)
def casco(q,d): az=math.atan2(d.x,-d.y); el=math.asin(max(min(d.z,1),-1)); h=raiz_del_pelo(az); k=ss(h-.08,h+.10,el); return sup(d)+d*(-.012+.034*k+.0022*k*math.cos(az*31+2*math.sin(el*3)))
v,f,uv=esfera(HC,(1,1,1),nu=120,nv=60,shape=casco); add('pelo',v,f,[OSCURO*(.80+.45*noise.noise(Vector(p)*22)) for p in v],uv)
def mechon(P,ancho,gordo,tono,hacia,punta=.10,raiz=.35,seg=14):
    n=len(P); t=np.linspace(0,1,n); per=np.interp(t,[0,.14,.45,.82,1],[raiz,.85,1,.80,punta]); fa=rz.uniform(0,6)
    v,f,uv=loft(P,[ancho*x for x in per],[gordo*x for x in per],ref=hacia,seg=seg,radio=lambda i,a:1+.085*math.cos(5*a+fa+2.0*i/n)+.04*math.cos(9*a+fa))
    W=seg+1; col=[]
    for j in range(len(v)): i=min(j//W,n-1); a=2*math.pi*(j%W)/seg; x=t[i]; c=OSCURO*(1-ss(0,.35,x))+COBRE*ss(0,.35,x); c=c+(CLARO-c)*(.62*ss(.45,1,x)+.20*max(math.sin(3*a+fa),0)); col.append(c*tono*(.90+.16*math.cos(5*a+fa+2.0*i/n)))
    add('pelo',v,f,col,uv)
def larga(az,cae,ancho,sale,ondas,desde=1.18,n=26): # sigue la cabeza hasta la sien y luego cuelga
    fa,am=rz.uniform(0,6),rz.uniform(.75,1.15); T=Vector((math.cos(az),math.sin(az),0)); O=Vector((math.sin(az),-math.cos(az),0)); P=[]
    a0=az*.86 if abs(az)<math.pi*.6 else az
    for i in range(n):
        t=i/(n-1)
        if t<.42: k=t/.42; p=H(a0+(az-a0)*k,desde+(-.12-desde)*k,sale*ss(0,.5,k)+.010)
        else:
            k=(t-.42)/.58; b=H(az,-.12,sale+.010); p=Vector((b.x,b.y,b.z+(cae-b.z)*k))+O*(.022*math.sin(math.pi*k*.9))
        w=ss(.30,1,t); p=p+T*(.0190*am*w*math.sin(ondas*t*6.283+fa))+O*(.0130*am*w*math.cos(ondas*t*6.283+fa)); P.append(p)
    mechon(P,ancho,ancho*.46,rz.uniform(.86,1.12),lambda i: T)
for capa,(N,sale,ancho,z) in enumerate(((17,.010,.036,.540),(15,.022,.035,.515))):
    for i in range(N): az=1.22+(2*math.pi-2.44)*(i+.5*capa)/(N-1+capa*.5); az=az if az<math.pi else az-2*math.pi; larga(az,z+rz.uniform(-.018,.022),ancho*rz.uniform(.9,1.12),sale,1.55)
for s in (-1,1): # los que enmarcan la cara, mas largos y por delante de los hombros
    larga(s*1.17,.475,.031,.012,1.75); larga(s*1.02,.505,.025,.020,1.9,desde=1.10)
def flequillo(az0,el0,az1,el1,ancho,sale=.020,n=16,arq=.10,raiz=.12):
    P=[]
    for i in range(n): t=i/(n-1); az=az0+(az1-az0)*(t**.85); el=el0+(el1-el0)*t**1.25+arq*math.sin(math.pi*t); P.append(H(az,el,.012+sale*math.sin(math.pi*min(t*.80+.12,1))))
    mechon(P,ancho,ancho*.40,rz.uniform(.93,1.12),lambda i: (P[min(i+1,n-1)]-P[max(i-1,0)]).cross(P[i]-HC),punta=.08,raiz=raiz)
def coronilla(az): # sale de la raya y cae por encima de los largos. Junto a la cara, cortos, para no tapar los ojos
    O=H(.22,1.12,0)-HC; a,b=HC+O*.97,H(az+rz.uniform(-.06,.06),(.20+rz.uniform(-.05,.08)) if min(az,2*math.pi-az)<1.45 else rz.choice((.30,.02,-.30))+rz.uniform(-.12,.10),.024); P=[]; n=16
    for i in range(n): t=i/(n-1); q=(a-HC).lerp(b-HC,t); d=q.normalized(); P.append(HC+sup(d)+d*(.012+.026*ss(0,.35,t)))
    mechon(P,rz.uniform(.034,.044),.013,rz.uniform(.90,1.10),lambda i: (P[min(i+1,n-1)]-P[max(i-1,0)]).cross(P[i]-HC),punta=.03,raiz=.15)
R0=(.22,1.02) # la raya, un poco a su izquierda
for az1,el1,an in ((-1.12,-.16,.030),(-.94,.00,.034),(-.72,.10,.035),(-.46,.17,.036),(-.20,.225,.036),(.04,.30,.034),(.17,.44,.030)): flequillo(R0[0]-.05,R0[1],az1,el1,an)
for az1,el1,an in ((1.14,-.16,.030),(.98,.00,.033),(.80,.12,.034),(.60,.21,.034),(.43,.32,.032),(.31,.44,.028)): flequillo(R0[0]+.05,R0[1],az1,el1,an,arq=.06)
for i in range(26): az=.62+(2*math.pi-1.24)*i/25; coronilla(az) # tapan la coronilla

# ---------- horquilla: la hoja de arce con la que firma
hj=[(0,-.30),(.24,-.20),(.52,-.36),(.52,-.15),(.95,-.12),(.70,.12),(.82,.26),(1.20,.56),(.84,.56),(.80,.80),(.46,.55),(.36,.62),(.48,1.02),(.25,.98),(0,1.50)]; hj=hj+[(-a,b) for a,b in hj[-2:0:-1]]
az,el=.98,.40; c=H(az,el,.064); N_=(c-HC).normalized(); U=Vector((0,0,1)); U=(U-N_*N_.dot(U)).normalized(); L=U.cross(N_); e=.038; gi=-.55
def punto(a,b,h): a,b=a*math.cos(gi)-b*math.sin(gi),a*math.sin(gi)+b*math.cos(gi); return c+L*(a*e)+U*(b*e)+N_*(h-.10*e*(a*a+b*b)*.5)
n=len(hj); v=[punto(0,.3,.0055)]+[punto(a,b-.0,.0025) for a,b in hj]+[punto(a,b,-.0025) for a,b in hj]; f=[(0,1+i,1+(i+1)%n) for i in range(n)]+[(1+i,1+n+i,1+n+(i+1)%n,1+(i+1)%n) for i in range(n)]
if (v[1]-v[0]).cross(v[2]-v[0]).dot(N_)<0: f=[q[::-1] for q in f]
add('hoja',v,f,[_lin('F2B640')]+[_lin('E0912A')]*n+[_lin('9A5A1C')]*n)
for a,b in ((0,1.25),(.80,.45),(-.80,.45)): tubo([punto(a*t,-.2+(b+.2)*t,.0048-.002*t) for t in np.linspace(0,1,6)],.0011,_lin('A9661E'),name='hoja')

rig=monta(brazo_pt); anima(rig)
for t in list(rig.animation_data.nla_tracks): # solo las que usa
    if t.name not in ('quieto-loop','andar-loop'): rig.animation_data.nla_tracks.remove(t)
for a in list(bpy.data.actions):
    if a.name not in ('quieto-loop','andar-loop'): bpy.data.actions.remove(a)
exporta('norma',{'cabeza':rostro()},rig,peso)
