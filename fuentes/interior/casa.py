# Genera la casita por dentro, abierta por delante y sin techo: blender -b --python fuentes/interior/casa.py -- carpeta_de_salida
# El suelo mide 4,2 x 3,4 m, como la casita por fuera. Las paredes son de ladrillo visto, del mismo tamano que el de la fachada. Las paredes de los lados bajan hacia delante para no tapar. Delante es -Y; la puerta del bosque esta en la pared del fondo
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carpintero import *
rnd=random.Random(5); X,Y,ALTO,BAJO,G=2.1,1.7,2.15,.30,.18; PUERTA,ENTRADA=.02,-.72 # a lo ancho, la del bosque y la de delante, que esta donde la puerta de la fachada (DX en casita.py)
# ---------- suelo de tablas, con las juntas a distinta altura
x=-X
while x<X-.01:
    w=min(rnd.uniform(.24,.33),X-x); w=X-x if X-x-w<.12 else w; y=-Y-.02
    while y<Y:
        l=min(rnd.uniform(1.1,2.1),Y-y); l=Y-y if Y-y-l<.5 else l; caja('madera',(x+w/2,y+l/2,-.05+rnd.uniform(-.004,.004)),(w-.012,l-.012,.10),tono(MADERA,rnd,.17),.010,grad=0); y+=l
    x+=w
caja('madera',(0,0,-.13),(2*X+2*G,2*Y+2*G,.10),OSCURA*.35) # lo de debajo, que asoma por las juntas
# ---------- paredes
def pared(P,a,b,grosor,col=YESO): # poligono en el plano, con altura; de a a b en grosor
    n=len(P); v=[V(q(a)) for q in P]+[V(q(b)) for q in P]; f=[list(range(n)),list(range(n,2*n))[::-1]]+[[i,(i+1)%n,n+(i+1)%n,n+i] for i in range(n)]; c=sum(v,V((0,0,0)))/len(v)
    for q in f:
        p=[v[i] for i in q]; k=(p[1]-p[0]).cross(p[2]-p[0]); q.reverse() if k.dot(sum(p,V((0,0,0)))/len(p)-c)<0 else None
    w=[];g=[] # caras sueltas, para que las esquinas salgan vivas
    for q in f: o=len(w); w+=[v[i]+V((0,0,0)) for i in q]; g.append([o+i for i in range(len(q))])
    add('pared',w,g,col,grad=.10)
def corte(y): t=ss(Y-.5,-Y+.2,y); return ALTO+(BAJO-ALTO)*t
N=14; ys=[-Y-G+(2*Y+2*G)*k/N for k in range(N+1)]
def lado(s,hueco=None):
    for k in range(N):
        a,b=ys[k],ys[k+1]
        def trozo(za,zb,wa,wb): pared([lambda x,a=a,z=za:(x,a,z),lambda x,b=b,z=zb:(x,b,z),lambda x,b=b,z=wb:(x,b,z),lambda x,a=a,z=wa:(x,a,z)],s*X,s*(X+G),G)
        if hueco and a<hueco[1]-.01 and b>hueco[0]+.01: trozo(-.08,-.08,hueco[2],hueco[2]); trozo(hueco[3],hueco[3],corte(a),corte(b))
        else: trozo(-.08,-.08,corte(a),corte(b))
        L=math.hypot(b-a,corte(b)-corte(a)); caja('madera',(s*(X+G/2),(a+b)/2,(corte(a)+corte(b))/2+.02),(G+.05,L+.012,.07),tono(OSCURA,rnd,.05),.012,Matrix.Rotation(math.atan2(corte(b)-corte(a),b-a),3,'X')) # remate del corte
fila=lambda i:ys[i]
VENTANA=(ys[9],ys[11],.92,1.52); lado(-1,VENTANA); lado(1)
def frente(y0,y1,huecos,alto): # una pared de lado a lado con huecos (x0,x1,z0,z1)
    x=-X; q=lambda x0,x1,z0,z1: pared([lambda y,x=x0,z=z0:(x,y,z),lambda y,x=x1,z=z0:(x,y,z),lambda y,x=x1,z=z1:(x,y,z),lambda y,x=x0,z=z1:(x,y,z)],y0,y1,G)
    for x0,x1,z0,z1 in sorted(huecos):
        q(x,x0,-.08,alto)
        if z0>-.08: q(x0,x1,-.08,z0)
        if z1<alto: q(x0,x1,z1,alto)
        x=x1
    q(x,X,-.08,alto)
PW,PH=.48,1.66
frente(Y,Y+G,[(PUERTA-PW,PUERTA+PW,-.08,PH)],ALTO); caja('madera',(0,Y+G/2,ALTO+.02),(2*X+2*G+.05,G+.05,.07),OSCURA)
frente(-Y-G,-Y,[(ENTRADA-.62,ENTRADA+.62,-.08,BAJO+1)],BAJO)
for a,b in ((-X-G,ENTRADA-.62),(ENTRADA+.62,X+G)): caja('madera',((a+b)/2,-Y-G/2,BAJO+.02),(b-a+.03,G+.05,.07),OSCURA)
caja('madera',(ENTRADA,-Y-.12,-.03),(1.24,.34,.09),MADERA*.8) # el umbral de delante
for s in (-1,1): caja('madera',(ENTRADA+s*.62,-Y-G/2,.24),(.13,G+.08,.66),OSCURA)
# ---------- ladrillo visto por dentro, y por fuera en el murete de delante. La pared de detras es el mortero
CH,LL,JT=.165,.37,.022; TONOS=[lin(h) for h in ('7E5447','875D4E','75503F','8D6858','6A4A40','806055','5F453E','98786A')]
def ladrillos(donde,u0,u1,alto,huecos=(),fila=0,z0=0): # donde(u,z,sale): punto y giro; alto(u): hasta donde llega
    z=z0; k=fila
    while z<ALTO:
        tr=[(u0,u1)]
        for a,b,c,d in huecos:
            if z+CH>c+.03 and z<d-.03: tr=[t for p,q in tr for t in ((p,min(q,a)),(max(p,b),q)) if t[1]-t[0]>.05]
        for p,q in tr:
            m=[p]; u=math.floor(p/LL)*LL+(LL/2 if k%2 else 0)
            while u<q-.10:
                if u>p+.10: m.append(u+rnd.uniform(-.02,.02))
                u+=LL
            m.append(q)
            for a,b in zip(m,m[1:]):
                h=min(z+CH,alto(a)-.01,alto(b)-.01)-z-JT
                if h<.04: continue
                c,giro_=donde((a+b)/2,z+JT/2+h/2,rnd.uniform(-.004,.006)); caja('ladrillo',c,(b-a-JT,.07,h),tono(TONOS[rnd.randrange(8)],rnd,.13),.016,giro_@giro(rnd.uniform(-.6,.6),'X')@giro(rnd.uniform(-.5,.5)))
        z+=CH; k+=1
ladrillos(lambda u,z,s:((u,Y-.002-s,z),giro(0)),-X,X,lambda u:ALTO,[(PUERTA-PW-.06,PUERTA+PW+.06,-1,PH+.08)])
ladrillos(lambda u,z,s:((-X+.002+s,u,z),giro(90)),-Y-G,Y,corte,[(VENTANA[0]-.03,VENTANA[1]+.03,VENTANA[2]-.06,VENTANA[3]+.05)],1); ladrillos(lambda u,z,s:((X-.002-s,u,z),giro(90)),-Y-G,Y,corte,(),1)
for a,b in ((-X-G,ENTRADA-.62),(ENTRADA+.62,X+G)): ladrillos(lambda u,z,s:((u,-Y-G+.002-s,z),giro(0)),a,b,lambda u:BAJO,(),0,-.075); ladrillos(lambda u,z,s:((u,-Y-.002+s,z),giro(0)),max(a,-X),min(b,X),lambda u:BAJO)
# ---------- vigas: esquinas y una alta
for s in (-1,1): caja('madera',(s*(X-.05),Y-.05,ALTO/2),(.15,.15,ALTO),tono(OSCURA,rnd))
caja('madera',(0,Y-.06,ALTO-.09),(2*X,.16,.16),OSCURA)
# ---------- ventana: cristal, marco, cruceta y alfeizar
def cruz(c,w,h,eje): # eje: hacia donde mira
    m=giro(90) if eje=='x' else giro(0); p=lambda x,y,z:V(c)+m@V((x,y,z))
    caja('ventana',p(0,.06,0),(w,.02,h),lin('8093B4'),.002,m,0)
    for s in (-1,1): caja('madera',p(s*w/2,0,0),(.07,.14,h+.12),OSCURA,.012,m); caja('madera',p(0,0,s*h/2),(w+.07,.14,.07),OSCURA,.012,m)
    caja('madera',p(0,.03,0),(.035,.05,h),OSCURA,.006,m); caja('madera',p(0,.03,0),(w,.05,.035),OSCURA,.006,m); caja('madera',p(0,-.07,-h/2-.05),(w+.22,.22,.05),MADERA,.012,m)
cruz((-X-.02,(VENTANA[0]+VENTANA[1])/2,(VENTANA[2]+VENTANA[3])/2),VENTANA[1]-VENTANA[0],VENTANA[3]-VENTANA[2],'x')
# ---------- la puerta del bosque: tablas, dos travesanos con herrajes, marco y pomo
for k in range(5): caja('madera',(PUERTA-PW+.096+k*.192,Y+.05,PH/2),(.184,.06,PH-.02),tono(lin('5C5148'),rnd,.10),.012)
for z in (.38,1.32): caja('madera',(PUERTA,Y+.01,z),(2*PW-.08,.04,.13),tono(OSCURA,rnd)); caja('metal',(PUERTA-.22,Y-.014,z),(.50,.012,.045),HIERRO,.004)
for s in (-1,1): caja('madera',(PUERTA+s*(PW+.05),Y-.03,PH/2+.02),(.13,.16,PH+.06),OSCURA)
caja('madera',(PUERTA,Y-.035,PH+.07),(2*PW+.34,.18,.15),OSCURA)
v,f,uv=esfera((PUERTA+PW-.13,Y-.05,.86),(.042,.036,.042),nu=16,nv=10); add('metal',v,f,LATON,uv); tubo('metal',[(PUERTA+PW-.13,Y+.02,.86),(PUERTA+PW-.13,Y-.05,.86)],.016,LATON)
# ---------- balda con cacharros, junto al tubo de la cocina
caja('madera',(-1.62,Y-.18,1.72),(.80,.26,.045),MADERA)
for x in (-1.93,-1.31): caja('madera',(x,Y-.14,1.62),(.045,.18,.16),OSCURA)
for x,r,h,c in ((-1.90,.07,.19,BARRO),(-1.70,.06,.14,CREMA),(-1.47,.075,.17,BARRO*.75)): torno('barro',x,Y-.19,[(1.743,r*.7),(1.76,r*.85),(1.745+h*.45,r),(1.745+h*.8,r*.72),(1.745+h,r*.78),(1.745+h+.004,r*.60)],tono(c,rnd))
# ---------- alfombra trenzada de trapo crudo, delante de la puerta del bosque
for k in range(9):
    a,b=.10+k*.058,.055+k*.040; n=34; q=[V((PUERTA+a*math.cos(2*math.pi*i/n),.35+b*math.sin(2*math.pi*i/n),.006)) for i in range(n)]
    v,f,uv=loft(q,[.031]*n,[.014]*n,ref=lambda i:(math.cos(2*math.pi*i/n),math.sin(2*math.pi*i/n),0),seg=6,cerrado=True,radio=lambda i,t:1+.10*(i%2)); add('alfombra',v,f,tono([lin('6A6058'),lin('8C8376'),lin('57504A')][k%3],rnd,.08),uv)
exporta('casa')
