# Genera el bicho que baila cuando se mete un gol: blender -b --python fuentes/bailarin/bailarin.py -- carpeta_de_salida
# Como en el dibujo: la cabeza y los brazos miran al frente, hacia -Y, y el cuerpo se va hacia un lado. Mide 0,80 m. D es su derecha (x<0), I su izquierda
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','encapuchado'))
from nucleo import *
import nucleo
V=Vector; g=math.radians; X,Y,Z=(1,0,0),(0,1,0),(0,0,1); LADOS=((-1,'D'),(1,'I')); TAU=2*math.pi
def lin(h): return V(nucleo.lin(h))
ROJO,MORADO,MALVA,TINTA,LILA=[lin(h) for h in ('CE3A2C','7D5896','7A4868','1B1115','8A66AC')]
LADEADO=Matrix.Rotation(g(-56),3,'Z') # el cuerpo se piensa recto, hacia +Y, y se gira
def F(p): return LADEADO@(V(p)-V((0,.10,0)))

# ---------- piezas
def curva(P,K,sub=6):
    P=[V(p) for p in P]; n=len(P); q,k=[],[]
    for i in range(n-1):
        a,b,c,d=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,n-1)]
        for j in range(sub+(i==n-2)): t=j/sub; q.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3)); k.append(K[i]+(K[i+1]-K[i])*ss(0,1,t))
    return q,k
def mete(v,f,col): add('bicho',v,f,[np.array(col(V(p)) if callable(col) else col) for p in v])
def tubo(P,K,col,seg=14,sub=5,plano=1): # con las puntas redondas
    q,k=curva(P,K,sub)
    for _ in (0,1):
        d=(q[-1]-q[-2]).normalized(); e,h=q[-1],k[-1]
        for s in (.45,.80,.97): q.append(e+d*h*s); k.append(h*math.sqrt(1-s*s))
        q.reverse(); k.reverse()
    d=(q[-1]-q[0]).normalized(); v,f,uv=loft(q,k,[h*plano for h in k],ref=X if abs(d.x)<.7 else Z,seg=seg); mete(v,f,col)
def bola(c,r,col,nu=24,nv=16,shape=None,M=None): v,f,uv=esfera(c,r if hasattr(r,'__len__') else (r,r,r),M=M,nu=nu,nv=nv,shape=shape); mete(v,f,col)
def cono(a,b,r,col,seg=10): tubo([a,V(a).lerp(V(b),.5),b],[r,r*.62,r*.14],col,seg=seg,sub=3)

# ---------- cuerpo: una alubia roja, con el pecho levantado hacia la cabeza y encima dos placas moradas con una franja malva
LOMO=[(0,.322,.262),(0,.27,.254),(0,.17,.250),(0,.06,.240),(0,-.035,.275),(0,-.105,.355),(0,-.135,.430)]; GORDO=[.046,.104,.128,.122,.108,.090,.066]
grupo('cuerpo'); tubo([F(p) for p in LOMO],GORDO,ROJO,seg=30,sub=6)
def placa(a,b,alza,lados): # un trozo de lomo levantado, entre a y b (de 0, la cola, a 1, el cuello), con canto
    q,k=curva(LOMO,GORDO,8); n=len(q); i0,i1=round(a*(n-1)),round(b*(n-1)); m=36; W=m+1; v,c=[],[]
    for i in range(i0,i1+1):
        u=(i-i0)/(i1-i0); d=(q[min(i+1,n-1)]-q[max(i-1,0)]).normalized(); arriba=V(X).cross(d); arriba=arriba if arriba.z>0 else -arriba; punta=math.sqrt(max(1-(2*u-1)**6,0)); abre=g(lados)*(.62+.38*punta)
        for j in range(W):
            t=(2*j/m-1)*abre; e=abs(2*j/m-1); borde=min(ss(1,.86,e),ss(0,.07,min(u,1-u))); r=k[i]*(1+alza*punta)*(.93+.07*borde)+.010*borde
            v.append(F(q[i]+V(X)*math.sin(t)*r+arriba*math.cos(t)*r)); franja=abs(t)/g(34)
            raya=max(math.exp(-((franja-1)/.085)**2),ss(.90,.97,e),ss(.045,.015,min(u,1-u))); c.append((MALVA if franja<1 else MORADO)*(1-raya)+TINTA*raya)
    it=iter(c); mete(v,[(i*W+j,i*W+j+1,(i+1)*W+j+1,(i+1)*W+j)[::-1] for i in range(i1-i0) for j in range(m)],lambda p: next(it))
placa(.0,.60,.15,104); grupo('torax'); placa(.55,.93,.12,100)

# ---------- cabeza: ancha por abajo, con dos pinzas dentadas, dos dientecillos en medio y los ojos morados
grupo('cabeza'); CUELLO=F((0,-.13,.43)); CC=CUELLO+V((0,-.034,.088)); RC=V((.146,.112,.116))
def cara(q,d): k=1-.24*ss(-.15,1,d.z); return V((q.x*k,q.y*k,q.z*(1 if d.z>0 else .70)))
bola(CC,RC,ROJO,nu=36,nv=26,shape=cara)
def en_la_cara(x,z): return CC+V((x,-RC.y*math.sqrt(max(1-(x/RC.x)**2-(z/RC.z)**2,0))*(1-.24*ss(-.15,1,z/RC.z)),z))
for s,l in LADOS: o=en_la_cara(s*.074,.022); bola(o,(.0175,.011,.0165),TINTA,nu=16,nv=12); bola(o+V((0,-.005,0)),(.0125,.010,.0115),LILA,nu=16,nv=12)
for s,l in LADOS: cono(CC+V((s*.013,0,.098)),CC+V((s*.017,0,.146)),.0145,ROJO)
for s,l in LADOS:
    grupo('pinza.'+l); A=[CC+V((s*x,y,z)) for x,y,z in ((.056,0,.080),(.090,0,.140),(.099,0,.212),(.080,0,.280),(.046,0,.318))]; K=[.030,.040,.040,.031,.013]; tubo(A,K,ROJO,seg=18,sub=6,plano=.72)
    q,k=curva(A,K,12)
    for u in (.22,.34,.46,.58,.70,.81,.92): i=round(u*(len(q)-1)); d=(q[i+1]-q[i-1]).normalized(); dentro=V((-s*d.z*s*s,0,s*d.x*s)); dentro=dentro if dentro.x*s<0 else -dentro; cono(q[i]+dentro*k[i]*.72,q[i]+dentro*(k[i]+.026)+V((0,0,-.004)),.0115,ROJO)

# ---------- brazos y patas, como cordones, con las manos de tres deditos y los pies hacia fuera
HOMBRO,CODO,MANO={}, {}, {}
for s,l in LADOS:
    grupo('brazo.'+l); H=CUELLO+V((s*.055,.02 if s>0 else .005,-.075)); C=CUELLO+V((s*.222,-.01,-.085)); M=CUELLO+V((s*.282,-.012,.165)); HOMBRO[l],CODO[l],MANO[l]=H,C,M
    tubo([H,H.lerp(C,.55)+V((0,0,-.012)),C+V((-s*.008,0,.008)),C.lerp(M,.30)+V((s*.024,0,0)),C.lerp(M,.66)+V((s*.008,0,0)),M],[.0175,.0165,.0165,.0160,.0150,.0155],ROJO,sub=6)
    for a in (-32,0,32): d=V((math.sin(g(a)),0,math.cos(g(a)))); tubo([M,M+d*.014,M+d*.030],[.0085,.0080,.0070],ROJO,seg=10,sub=3)
CAD,PIE={},{}
for s,l in LADOS:
    for n,y in ((1,.035),(2,.225)):
        b=f'{n}.{l}'; A=F((s*.062,y,.165)); T=F((s*.088,y+(-.012 if n==1 else .018),.016)); CAD[b],PIE[b]=A,T; grupo('pata'+b); tubo([A,A.lerp(T,.5)+(F((s,0,0))-F((0,0,0)))*.006,T],[.0185,.0160,.0150],ROJO)
        grupo('pie'+b); d=(F((s*.75,-.65,0))-F((0,0,0))).normalized(); tubo([T-d*.006,T+d*.022+V((0,0,-.001)),T+d*.046+V((0,0,-.002))],[.0150,.0150,.0130],ROJO,seg=12,sub=3)

# ---------- huesos. Las patas son de goma: se estiran y se giran para que el pie no se mueva de su sitio
ar=bpy.data.armatures.new('Esqueleto'); rig=bpy.data.objects.new('Bailarin',ar); bpy.context.collection.objects.link(rig); bpy.context.view_layer.objects.active=rig; bpy.ops.object.mode_set(mode='EDIT')
def hueso(n,a,b,p=None): e=ar.edit_bones.new(n); e.head=a; e.tail=b; e.parent=ar.edit_bones[p] if p else None
PANZA,PECHO=F((0,.13,.23)),F((0,-.01,.25))
hueso('raiz',(0,0,0),(0,0,.1)); hueso('cuerpo',PANZA,PANZA+V((0,0,.12)),'raiz'); hueso('torax',PECHO,PECHO+V((0,0,.12)),'cuerpo'); hueso('cabeza',CUELLO,CUELLO+V((0,0,.15)),'torax')
for s,l in LADOS: hueso('pinza.'+l,CC+V((s*.05,0,.065)),CC+V((s*.07,0,.25)),'cabeza'); hueso('brazo.'+l,HOMBRO[l],CODO[l],'torax'); hueso('mano.'+l,CODO[l],MANO[l],'brazo.'+l)
for b in CAD: hueso('pata'+b,CAD[b],PIE[b],'raiz'); hueso('pie'+b,PIE[b],PIE[b]+V((0,0,.05)),'raiz')
bpy.ops.object.mode_set(mode='OBJECT'); bpy.context.scene.render.fps=30; ad=rig.animation_data_create()
def peso(pieza,gr,p):
    p=V(p)
    if gr=='cuerpo': y=(LADEADO.inverted()@p).y+.10; k=ss(.09,-.03,y); return {'torax':k,'cuerpo':1-k}
    if gr[:5]=='brazo': l=gr[6]; b=ss(CODO[l].z+.005,CODO[l].z+.055,p.z); return {'mano.'+l:b,gr:1-b}
    return {gr:1}
def giro(rots):
    M=Matrix.Identity(3)
    for ax,an in rots: M=Matrix.Rotation(an,3,V(ax))@M
    return M
def clava(pb,fr,q,loc,esc=None):
    pb.rotation_mode='QUATERNION'
    if fr and q.dot(pb.rotation_quaternion)<0: q.negate()
    pb.rotation_quaternion=q; pb.location=loc; pb.scale=esc or (1,1,1)
    for c in ('rotation_quaternion','location','scale'): pb.keyframe_insert(c,frame=fr)
def pon(fr,b,rots=(),loc=(0,0,0),esc=None): # giros en ejes del bicho, no del hueso
    pb=rig.pose.bones[b]; R0=pb.bone.matrix_local.to_3x3(); clava(pb,fr,(R0.inverted()@giro(rots)@R0).to_quaternion(),R0.inverted()@V(loc),esc)
def pisa(fr,b,alza=0,lado=(0,0)): # el pie donde estaba, o levantado, y la pata estirada desde la cadera hasta el
    M=rig.data.bones['cuerpo'].matrix_local; A=(M@rig.pose.bones['cuerpo'].matrix_basis@M.inverted())@CAD[b]; T=PIE[b]+V((lado[0],lado[1],alza)); pon(fr,'pie'+b,loc=T-PIE[b])
    pb=rig.pose.bones['pata'+b]; R0=pb.bone.matrix_local.to_3x3(); d0,d=(PIE[b]-CAD[b]),(T-A); q=d0.rotation_difference(d).to_matrix(); clava(pb,fr,(R0.inverted()@q@R0).to_quaternion(),R0.inverted()@(A-CAD[b]),(1,d.length/d0.length,1))
def brazos(fr,abre,dobla,delante=0): # abre: grados que sube el brazo; dobla: los que se cierra la mano hacia dentro; delante: los que se adelanta. Cada uno puede ser (D, I)
    for i,(s,l) in enumerate(LADOS): e=lambda v: v[i] if isinstance(v,tuple) else v; pon(fr,'brazo.'+l,[(Y,-s*g(e(abre))),(Z,-s*g(e(delante)))]); pon(fr,'mano.'+l,[(Y,-s*g(e(dobla)))])
def pinzas(fr,abre):
    for s,l in LADOS: pon(fr,'pinza.'+l,[(Y,s*g(abre))])
def accion(nombre,N,fn):
    a=bpy.data.actions.new(nombre); ad.action=a
    for fr in range(N+1): fn(fr,fr/N)
    tr=ad.nla_tracks.new(); tr.name=nombre; st=tr.strips.new(nombre,0,a); st.action_slot=a.slots[0]; ad.action=None
    for pb in rig.pose.bones: pb.matrix_basis=Matrix.Identity(4)

# ---------- animaciones. Un golpe de la musica son 14 fotogramas: GOLPE en fuentes/sonidos/gol.py
FONDO=V((0,.72,-1.25)) # de donde sale y donde se esconde: detras de la piedra y pegado al suelo
def bicho(fr,sube=0,ladea=0,vuelve=0,cara=(0,0,0),cabecea=0): # el cuerpo entero, sin brazos ni patas
    pon(fr,'cuerpo',[(X,g(cabecea)),(Y,g(ladea)),(Z,g(vuelve))],(0,0,sube)); pon(fr,'torax',[(X,-g(cabecea*.6)),(Y,g(ladea*.5))],(0,0,sube*.35)); pon(fr,'cabeza',[(X,g(cara[0])),(Y,g(cara[1])),(Z,g(cara[2]))])
CAE=18 # fotograma en el que cae encima de la piedra: caida en escenas/bicho_bailarin.tscn
def salir(fr,u): # sin bucle: salta desde detras dando vuelta y media de mas, cae con las patas y los brazos abiertos y aguanta la pose
    w=min(fr/CAE,1); p=FONDO*(1-ss(0,.92,w))
    alto=FONDO.z*(1-w)+1.05*4*w*(1-w)*.62; pon(fr,'raiz',[(Z,g(-540)*(1-ss(.10,1,w)))],(p.x,p.y,alto))
    golpe=math.exp(-max(fr-CAE,0)/3.2)*math.cos(max(fr-CAE,0)*.75) if fr>=CAE else 0; pose=ss(CAE-3,CAE+1,fr); fin=ss(44,50,fr)
    bicho(fr,sube=-.075*golpe-.012*pose*(1-fin),ladea=0,cara=(-16*pose*(1-fin)+8*golpe,0,0),cabecea=-6*pose*(1-fin)); tiembla=1.6*math.sin(fr*2.4)*pose*(1-fin)
    brazos(fr,30*(1-pose)+(-62+tiembla)*pose*(1-fin),45*(1-pose)-48*pose*(1-fin)); pinzas(fr,-14*(1-pose)+20*pose*(1-fin))
    for b in CAD: fuera_=(F((.03 if b[-1]=='I' else -.03,0,0))-F((0,0,0)))*pose*(1-fin); pisa(fr,b,.050*(1-pose),(fuera_.x,fuera_.y))
GOLPE=14
def culea(fr,grados,sube,ladea,cabecea): # menea el culo sin mover el pecho: el cuerpo gira alrededor del pecho, y el pecho deshace el giro
    G=giro([(Z,g(grados))]); d=PECHO+G@(PANZA-PECHO)-PANZA; pon(fr,'cuerpo',[(X,g(cabecea)),(Y,g(ladea)),(Z,g(grados))],(d.x,d.y,sube)); pon(fr,'torax',[(X,-g(cabecea)*.6),(Y,g(ladea)*.4),(Z,-g(grados)*.8)],(0,0,sube*.35))
def barre(fr,q,codo): # los dos brazos hacia el mismo lado, de -1 a 1: el que se abre se estira y el otro se dobla por delante del pecho. El codo llega algo mas tarde
    e=lambda s,v,a,b: a+(b-a)*(s*v+1)/2; brazos(fr,tuple(e(s,q,-30,16) for s,l in LADOS),tuple(e(s,codo,88,-42) for s,l in LADOS),tuple(e(s,q,34,4) for s,l in LADOS))
def baile(fr,u): # ocho golpes: con cada uno bota y cambia de lado. En los cuatro ultimos menea el culo al doble
    t=math.pi*fr/GOLPE; seco=lambda a: math.tanh(1.9*math.sin(a))/math.tanh(1.9); bota=abs(math.cos(t)); doble=ss(3.6*GOLPE,4.4*GOLPE,fr)*ss(8*GOLPE,7.4*GOLPE,fr); q=seco(t)
    culo=-24*q*(1-doble)+19*seco(2*t)*doble; culea(fr,culo,.034*bota-.026,5*q,-4*bota); pon(fr,'cabeza',[(X,g(-4+9*bota)),(Y,g(11*seco(t-.35))),(Z,g(8*q))])
    barre(fr,q,seco(t-.55)); pinzas(fr,10*math.cos(2*t)-5)
    for b in CAD: pisa(fr,b,.045*max((1 if b in ('1.D','2.I') else -1)*math.sin(t),0)**1.3*(1-doble))
def esconder(fr,u): # sin bucle: se agacha, saluda y se tira de espaldas detras de la piedra
    k=ss(0,.22,u)*ss(.40,.26,u); w=max(u-.30,0)/.70; p=FONDO*ss(0,1,w); pon(fr,'raiz',[(X,-g(50)*ss(.1,1,w))],(p.x,p.y,FONDO.z*w*w+.34*4*w*(1-w)))
    bicho(fr,sube=-.060*k,cara=(8*k-14*w,0,0)); pinzas(fr,14*math.sin(fr*1.4)*(1-w)); brazos(fr,(10+20*math.sin(fr*1.1)*(1-w),20*w),(0,0)); [pisa(fr,b,.05*ss(0,.3,w)) for b in CAD]
ASOMA=V((.07,.34,-.71)); ESTIRA=.10 # hasta donde sube al asomarse, y lo que separa las pinzas de la cabeza para que por encima de la piedra solo salgan ellas
def asomar(fr,u): # sin bucle: suben las pinzas por detras de la piedra, miran a un lado y a otro como cotilleando, y se esconden de golpe
    k=ss(4,13,fr)*(1-ss(40,46,fr)); abajo=V((.07,.40,-1.30)); p=abajo.lerp(ASOMA,k); q=ss(14,18,fr)-2*ss(23,28,fr)+ss(34,38,fr)
    pon(fr,'raiz',loc=(p.x+.03*q,p.y,p.z)); bicho(fr,cara=(0,9*q,14*q))
    for s,l in LADOS: pon(fr,'pinza.'+l,[(Y,s*g(7*math.sin(fr*.9)*k))],(0,0,ESTIRA)); pon(fr,'brazo.'+l,esc=(.01,)*3); pon(fr,'mano.'+l) # lo demas asomaria por el costado: sin brazos ni patas, y el culo hacia dentro de la piedra
    G=giro([(Z,g(-110))]); pon(fr,'cuerpo',[(Z,g(-110))],PECHO+G@(PANZA-PECHO)-PANZA); pon(fr,'torax',[(Z,g(110))])
    for b in CAD: pon(fr,'pata'+b,esc=(.01,)*3); pon(fr,'pie'+b,esc=(.01,)*3)
accion('salir',50,salir); accion('asomar',46,asomar); accion('baile-loop',8*GOLPE,baile); accion('esconder',22,esconder)
exporta('bailarin',rig=rig,peso=peso)
