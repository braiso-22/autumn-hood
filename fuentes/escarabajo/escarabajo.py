# Genera el escarabajo: blender -b --python fuentes/escarabajo/escarabajo.py -- carpeta_de_salida
# Rinoceronte redondo: el cuerpo es una esfera, las alas un caparazon como el de referencia.png y la cara una mascara con el cuerno.
# Mide 0,45 m de alto sin contar el cuerno. Mira hacia -Y; D es su derecha (x<0), I su izquierda
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','encapuchado'))
from nucleo import *
import nucleo
V=Vector; g=math.radians; X,Y,Z=(1,0,0),(0,1,0),(0,0,1); LADOS=((-1,'D'),(1,'I')); TAU=2*math.pi; E=1.045
def lin(h): return V(nucleo.lin(h))
def nz(p,e): return noise.noise(V(p)*e)
def mezcla(a,b,t): return a*(1-t)+b*t
ALA,ALA_B,OSC,MAS,MAS_B,CUE,PUNTA,OJO=[lin(h) for h in ('6B3A28','38211D','2B1C1A','95603A','5A3425','8A5A34','D2AC78','FFB02E')]
C=V((0,.02,.205)); R=.178 # la esfera del cuerpo

# ---------- piezas
def mete(pieza,v,f,col,uv=None): add(pieza,[V(p)*E for p in v],f,[np.array(col(V(p)) if callable(col) else col) for p in v],uv)
def bola(pieza,c,r,col,nu=20,nv=14,shape=None,M=None): v,f,uv=esfera(c,r if hasattr(r,'__len__') else (r,r,r),M=M,nu=nu,nv=nv,shape=shape); mete(pieza,v,f,col,uv)
def tubo(pieza,P,K,col,seg=12,sub=4): # curva suave por los puntos, con radio en cada uno y las puntas redondas
    P=[V(p) for p in P]; n=len(P); q,k=[],[]
    for i in range(n-1):
        a,b,c,d=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,n-1)]
        for j in range(sub+(i==n-2)): t=j/sub; q.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3)); k.append(K[i]+(K[i+1]-K[i])*ss(0,1,t))
    for _ in (0,1): # una punta y la otra
        d=(q[-1]-q[-2]).normalized(); e,h=q[-1],k[-1]
        for s in (.45,.80,.97): q.append(e+d*h*s); k.append(h*math.sqrt(1-s*s))
        q.reverse(); k.reverse()
    d=(q[-1]-q[0]).normalized(); v,f,uv=loft(q,k,k,ref=X if abs(d.x)<.7 else Z,seg=seg); mete(pieza,v,f,col,uv)

# ---------- cuerpo: la esfera, con la barriga a pliegues, y detras la panza de la que salen las patas
grupo('cuerpo'); AY=Matrix.Rotation(g(90),3,'X') # los polos de la esfera, delante y detras: asi los pliegues siguen la malla
def oscuro(p): return OSC*(1.35+.5*nz(p,12))*(1-.45*max(0,math.cos((p.y-C.y)/R*13+.6))**14)*(1-.45*ss(-.07,.02,p.y)*ss(.15,.20,p.z)) # mas oscuro donde lo tapan las alas
def pliegues(q,d): w=AY@d; return q*(1-.030*max(0,math.cos(w.y*13+.6))**14*ss(.55,.1,w.z))
bola('cuerpo',C,R,oscuro,nu=36,nv=44,shape=pliegues,M=AY); bola('cuerpo',C+V((0,.095,-.012)),(.168,.112,.160),oscuro,nu=24,nv=16,M=AY)

# ---------- alas: un huevo alto cortado por abajo y por delante, a gajos y con reborde
CC=V((0,.055,.205)); RX,RZ=.218,.222; ry=lambda y: .232 if y<0 else .250; RAYAS=[g(q) for q in (19,39,60,82,104)]
def fuera(p): # metros que se sale del corte, desde el centro del caparazon. La esquina de los dos cortes va redondeada
    u=-p.y-(.150-.030*ss(.05,-.10,p.z)); w=-p.z-(.050+.020*ss(-.10,.20,p.y)); rc=.055
    return math.hypot(u+rc,w+rc)-rc if u>-rc and w>-rc else max(u,w)
def gajo(fi,h): y=math.cos(h); return V((RX*math.sin(h)*math.sin(fi),ry(y)*y,RZ*math.sin(h)*math.cos(fi))) # fi: 0 arriba, 90 grados al lado; h: 0 detras
def ala(s,fi,h,dentro):
    p=gajo(fi,h); polo=ss(.99,.86,abs(p.y)/ry(p.y)); borde=max(-fuera(p),0); raya=max(math.exp(-((fi-q)/.030)**2) for q in RAYAS)*polo; hin=.5+.5*math.cos(fi/g(20.6)*TAU+math.pi); x=abs(p.x)
    k=.95 if dentro else 1-.017*math.exp(-x/.005)-.016*raya*ss(.010,.022,borde)+.006*hin*polo; q=p*k
    raja=.0008+.012*ss(.6,1,p.y/.25)*ss(.05,-.10,p.z)*math.exp(-(p.x/.08)**2) # por detras se abren un poco abajo
    col=OSC*.8 if dentro else mezcla(ALA_B,ALA*1.12,ss(-.12,.21,p.z))*(1+.35*nz(p,14))*(1-.55*raya)*(1-.45*math.exp(-x/.006))
    return CC+V((s*(q.x+raja),q.y,q.z)),col
def tapa(s,dentro,FI,H): # malla de gajos recortada por donde acaba el ala. Devuelve la fila de la costura
    v,f,c,uv,ya=[],[],[],[],{}
    def punto(a,b=None): # a y b: casillas de la malla; con las dos, el punto del corte entre ellas
        k=a if b is None else tuple(sorted((a,b)))
        if k not in ya:
            A=(FI[a[0]],H[a[1]])
            if b:
                B=(FI[b[0]],H[b[1]]); m=A
                if fuera(gajo(*A))>0: A,B=B,A
                for _ in range(18): m=((A[0]+B[0])/2,(A[1]+B[1])/2); A,B=(A,m) if fuera(gajo(*m))>0 else (m,B)
                A=m
            p,col=ala(s,*A,dentro); ya[k]=len(v); v.append(p); c.append(col); uv.append((A[0]*.22,A[1]*.24))
        return ya[k]
    dentro_=lambda a: fuera(gajo(FI[a[0]],H[a[1]]))<=0
    for i in range(len(FI)-1):
        for j in range(len(H)-1):
            Q=[(i,j),(i+1,j),(i+1,j+1),(i,j+1)]; q=[]
            for n,a in enumerate(Q):
                b=Q[(n+1)%4]
                if dentro_(a): q.append(punto(a))
                if dentro_(a)!=dentro_(b): q.append(punto(a,b))
            if len(q)>2: f.append(q if (s>0)==dentro else q[::-1])
    it=iter(c); mete('caparazon',v,f,lambda p: next(it),uv)
    fila=[ya[(0,j)] for j in range(len(H)) if (0,j) in ya]+[i for k,i in ya.items() if isinstance(k[0],tuple) and k[0][0]==k[1][0]==0]; return [v[i] for i in fila]
FI=sorted({0,.012,.03,.07,.17}|{q+d for q in RAYAS for d in (-.075,-.032,0,.032,.075,.18)}|{2.15,2.45,2.8,math.pi}); H=[g(140)*i/30 for i in range(31)]
def canto(b): # el borde del ala, bajando desde lo mas alto hacia donde diga b: 0 detras, 180 grados delante
    en=lambda t: V((RX*math.sin(t)*math.sin(b),ry(math.cos(b))*math.sin(t)*math.cos(b),RZ*math.cos(t))); a=0
    while a<g(155) and fuera(en(a))<=0: a+=g(1)
    A,B=a-g(1),a
    for _ in range(16): m=(A+B)/2; A,B=(A,m) if fuera(en(m))>0 else (m,B)
    return en(A)
for s,l in LADOS:
    grupo('tapa.'+l); a=tapa(s,False,FI,H); b=tapa(s,True,[g(q) for q in (0,15,30,45,60,75,90,100,110,130,155,180)],H); n=min(len(a),len(b))
    mete('caparazon',a[:n]+b[:n],[(i,i+1,n+i+1,n+i) if s>0 else (i,n+i,n+i+1,i+1) for i in range(n-1)],OSC) # el grueso del ala en la costura
    P=[CC+V((s*(p.x+.002),p.y,p.z)) for p in (canto(math.pi*i/150) for i in range(151))]; L=[P[0]]
    for q in P[1:]:
        if (q-L[-1]).length>.022: L.append(q)
    L[-1]=P[-1]; tubo('caparazon',L,[.0125]*len(L),lambda p: mezcla(MAS_B,MAS,ss(.08,.36,p.z))*(1+.3*nz(p,16)),seg=8,sub=2)

# ---------- cabeza: la mascara, un pentagono abombado con la punta abajo, los ojos recortados y el cuerno partido. Hay dos, que se turnan: la de
# siempre, con cara de enfado, y la contenta
grupo('cabeza'); AN,AL,HON,GR=.144,.1126,.076,.013; CM=V((0,C.y-.138,C.z-.004)); INC=Matrix.Rotation(g(2),3,'X'); RC=(AN*AN+HON*HON)/(2*HON); W=lambda p: CM+INC@V(p)
def penta(a): return .84*.955/sum(max(0,math.cos(a-g(q)))**15 for q in (90,18,-54,162,234))**(1/15)+.16 # el exponente redondea las esquinas, y la mezcla con el circulo comba los lados
def contorno(a,rr=1): x,z=math.cos(a),math.sin(a); k=1+(penta(a)-1)*ss(.15,.9,rr); return V((AN*x*k,0,AL*1.03*z*k*(1+.07*ss(-.55,-1,z))))
def bulto(p,rr): return -(math.sqrt(max(RC*RC-(rr*AN)**2,0))-(RC-HON))+(.142-math.sqrt(max(R*R-p.x*p.x-p.z*p.z,0)))*ss(.55,1,rr) # el borde se amolda a la esfera
def en(p): return math.hypot(p.x,p.z)/max(contorno(math.atan2(p.z/AL,p.x/AN)).length,1e-6)
def objeto(v,f):
    me=bpy.data.meshes.new('t'); me.from_pydata([tuple(p) for p in v],[],f); ob=bpy.data.objects.new('t',me); bpy.context.collection.objects.link(ob)
    bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=1e-5); bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]); bm.to_mesh(me); bm.free(); return ob
import bmesh
n=72; fuera_=[0,.1,.2,.3,.4,.5,.58,.66,.72,.77,.81,.84,.87,.91,.96,1]; perfil=[(r,0) for r in fuera_]+[(r,1) for r in fuera_[::-3]]+[(0,1)]; v,f=[],[]
for rr,d in perfil:
    for i in range(n):
        p=contorno(TAU*i/n,rr)*rr; y=bulto(p,rr); p=p*(1-d*GR/AN)+V((0,y+d*GR*ss(1.02,.6,rr)*.95,0))
        if not d: p.y+=-.0040*math.exp(-(p.x/.010)**2)*ss(.95,.2,rr)+.0030*math.exp(-((rr-.84)/.035)**2)
        v.append(p)
for j in range(len(perfil)-1): f+=[(j*n+i,(j+1)*n+i,(j+1)*n+(i+1)%n,j*n+(i+1)%n) for i in range(n)]
def media_luna(s): # de enfado: redonda por abajo, y recta e inclinada por arriba
    P=[]; inc=g(24); m=24
    for k in range(m):
        a=TAU*k/m; x,z=.0375*math.cos(a),min(.031*math.sin(a),.009); P.append(V((s*(.065+x*math.cos(inc)-z*math.sin(inc)),0,.002+x*math.sin(inc)+z*math.cos(inc))))
    return P
def arco(s): # de contento: una sonrisa del reves, con las puntas redondas
    P=[]; m=16; q=6; RX_,RZ_,GO=.0290,.0300,.0082; eje=lambda a: V((RX_*math.cos(a),0,RZ_*math.sin(a))); A,B=g(4),g(176)
    for k in range(m+1): a=A+(B-A)*k/m; P.append(eje(a)+V((math.cos(a),0,math.sin(a)))*GO)
    for k in range(1,q): a=B+math.pi*k/q; P.append(eje(B)+V((math.cos(a),0,math.sin(a)))*GO)
    for k in range(m+1): a=B+(A-B)*k/m; P.append(eje(a)-V((math.cos(a),0,math.sin(a)))*GO)
    for k in range(1,q): a=A+math.pi+math.pi*k/q; P.append(eje(A)+V((math.cos(a),0,math.sin(a)))*GO)
    return [V((s*(.062+p.x),0,p.z-.014)) for p in P]
def mascara(pieza,ojo):
    ma=objeto(v,f); bpy.context.view_layer.objects.active=ma
    for s,l in LADOS:
        P=ojo(s); m=len(P)
        co=objeto([p+V((0,-.15,0)) for p in P]+[p+V((0,.05,0)) for p in P],[tuple(range(m)),tuple(range(m,2*m))[::-1]]+[(i,i+m,(i+1)%m+m,(i+1)%m) for i in range(m)])
        mo=ma.modifiers.new('ojo','BOOLEAN'); mo.operation='DIFFERENCE'; mo.object=co; mo.solver='EXACT'; bpy.ops.object.modifier_apply(modifier='ojo'); bpy.data.objects.remove(co)
    mo=ma.modifiers.new('canto','BEVEL'); mo.width=.0022; mo.segments=2; mo.limit_method='ANGLE'; mo.angle_limit=g(50); bpy.ops.object.modifier_apply(modifier='canto')
    c=[mezcla(MAS_B,MAS,ss(-.09,.08,p.co.z))*(1+.35*nz(p.co,13))*(1-.35*ss(.80,1,en(p.co))) for p in ma.data.vertices]; it=iter(c)
    mete(pieza,[W(p.co) for p in ma.data.vertices],[list(p.vertices) for p in ma.data.polygons],lambda p: next(it)); bpy.data.objects.remove(ma)
mascara('mascara',media_luna); mascara('mascara_contenta',arco)
v,f=[],[]; m=36 # la luz de los ojos: otro casquete por dentro
for k in range(9):
    for i in range(m): p=contorno(TAU*i/m,k/8*.8)*(k/8*.8); v.append(W((p.x,bulto(p,k/8*.8)+GR*1.25,p.z)))
for j in range(8): f+=[(j*m+i,(j+1)*m+i,(j+1)*m+(i+1)%m,j*m+(i+1)%m) for i in range(m)]
mete('ojos',v,f,OJO)
grupo('cuerno'); col=lambda p: mezcla(MAS_B*1.1,CUE,ss(.25,.37,p.z)); P=[W(p) for p in ((0,-.045,.050),(0,-.105,.070),(0,-.158,.125),(0,-.162,.198))]; tubo('caparazon',P,[.038,.036,.032,.029],col,seg=16,sub=5); bola('caparazon',W((0,-.058,.052)),(.042,.022,.036),col)
for s,l in LADOS: tubo('caparazon',[P[-1]+V((0,0,-.012)),P[-1]+V((s*.040,.010,.032)),P[-1]+V((s*.080,.036,.056))],[.029,.025,.015],lambda p: mezcla(CUE,PUNTA,ss(.40,.47,p.z)),seg=12,sub=5)

# ---------- patas: una sola curva que se afina y un piececito redondo
CAD={} # de donde sale cada una y hacia donde apunta
for s,l in LADOS:
    for k,((x,y),(u,w)) in enumerate((((.080,-.050),(.178,-.160)),((.100,.028),(.226,.020)),((.082,.128),(.180,.232)))): # las de delante, mas bajas: pasan por debajo de la mascara
        b=f'pata{k+1}.{l}'; grupo(b); alto=(.072,.076,.060) if k==0 else (.080,.088,.067); en_=lambda t,z: V((s*(x+(u-x)*t),y+(w-y)*t,z)); tono=lambda p: OSC*1.75*(1+.3*nz(p,14)); CAD[b]=(en_(0,alto[0])*E,V((s*(u-x),w-y,0)).normalized(),math.hypot(u-x,w-y)*1.05*E)
        tubo('cuerpo',[en_(0,alto[0]),en_(.50,alto[1]),en_(.86,alto[2]),en_(1,.026)],[.029,.027,.022,.019],tono,seg=12,sub=4); bola('cuerpo',en_(1.05,.0205),(.030,.030,.0205),tono,nu=16,nv=10)

# ---------- huesos. La cabeza gira sobre el centro de la esfera: la mascara resbala por ella sin separarse
EJE=C*E; ar=bpy.data.armatures.new('Esqueleto'); rig=bpy.data.objects.new('Escarabajo',ar); bpy.context.collection.objects.link(rig); bpy.context.view_layer.objects.active=rig; bpy.ops.object.mode_set(mode='EDIT')
def hueso(n,a,b,p=None): e=ar.edit_bones.new(n); e.head=a; e.tail=b; e.parent=ar.edit_bones[p] if p else None
hueso('raiz',(0,0,0),(0,0,.1)); hueso('cuerpo',EJE,EJE+V((0,0,.12)),'raiz'); hueso('cabeza',EJE,EJE-V((0,.15,0)),'cuerpo')
for s,l in LADOS: hueso('tapa.'+l,(s*.02,-.085,.392),(s*.02,.10,.45),'cuerpo')
for b,(A,d,_) in CAD.items(): hueso(b,A,A+d*.08,'cuerpo')
bpy.ops.object.mode_set(mode='OBJECT'); bpy.context.scene.render.fps=30; ad=rig.animation_data_create()
def giro(rots):
    M=Matrix.Identity(3)
    for ax,an in rots: M=Matrix.Rotation(an,3,V(ax))@M
    return M
def pon(fr,b,rots=(),loc=(0,0,0)): # giros en ejes del bicho, no del hueso
    pb=rig.pose.bones[b]; pb.rotation_mode='QUATERNION'; R0=pb.bone.matrix_local.to_3x3(); q=(R0.inverted()@giro(rots)@R0).to_quaternion()
    if fr and q.dot(pb.rotation_quaternion)<0: q.negate()
    pb.rotation_quaternion=q; pb.keyframe_insert('rotation_quaternion',frame=fr); pb.location=R0.inverted()@V(loc); pb.keyframe_insert('location',frame=fr)
def accion(nombre,N,fn):
    a=bpy.data.actions.new(nombre); ad.action=a
    for fr in range(N+1): fn(fr,TAU*fr/N,fr/N)
    tr=ad.nla_tracks.new(); tr.name=nombre; st=tr.strips.new(nombre,0,a); st.action_slot=a.slots[0]; ad.action=None
    for pb in rig.pose.bones: pb.matrix_basis=Matrix.Identity(4)
BULTO=[(V(p)-EJE,q in ('cabeza','cuerno')) for p,q in [q for n in ('caparazon','mascara') for q in zip(PARTS[n]['v'],PARTS[n]['g'])][::5]]
def apoyo(rots,cara): M=giro(rots); N=M@giro(cara); return max(0,-min(((N if q else M)@p).z for p,q in BULTO)-EJE.z) # lo que hay que subirlo para que no se hunda en el suelo
def tapas(fr,abre): # se levantan por detras y se separan un poco
    for s,l in LADOS: pon(fr,'tapa.'+l,[(X,g(abre*.8)),(Y,-s*g(abre*.35)),(Z,-s*g(abre*.35))])
def gira_pata(b,s,adelante,arriba): return [(CAD[b][1].cross(V(Z)),arriba),(Z,-s*g(adelante))]
def pata(fr,s,n,l,adelante,arriba): b=f'pata{n}.{l}'; pon(fr,b,gira_pata(b,s,adelante,g(arriba)))
def pisa(fr,s,n,l,adelante,alza=0,donde=None): # pone el pie en el suelo, o a la altura que se diga, este como este el cuerpo. donde: la y a la que tiene que caer
    b=f'pata{n}.{l}'; A,D,largo=CAD[b]; cu=rig.pose.bones['cuerpo'].matrix_basis; R0=rig.data.bones['cuerpo'].matrix_local; M=R0@cu@R0.inverted(); q=D*largo+V((0,0,.0205*E-A.z)); sube=0
    pie=lambda ad_,ar_: M@(A+giro(gira_pata(b,s,ad_,ar_))@q)
    def busca(fn,lo,hi): # el angulo con el que fn, que va creciendo, llega a cero
        for _ in range(18): m=(lo+hi)/2; lo,hi=(m,hi) if fn(m)<0 else (lo,m)
        return lo
    for _ in range(4):
        sube=busca(lambda m: pie(adelante,m).z-.0205*E-alza,g(-50),g(60))
        if donde is not None: adelante=busca(lambda m: donde-pie(m,sube).y,-60,60)
    pon(fr,b,gira_pata(b,s,adelante,sube))
def cada(fn):
    for s,l in LADOS:
        for n in (1,2,3): fn(s,n,l,(0 if (n+(s>0))%2 else math.pi)) # de tres en tres, como los de verdad

# ---------- animaciones
def quieto(fr,t,u):
    b=math.sin(t); pon(fr,'cuerpo',[(X,g(.8)*b)],(0,0,.005*b)); pon(fr,'cabeza',[(X,g(1.5)*math.sin(t-.6)),(Z,g(4)*math.sin(t))]); tapas(fr,1+b); cada(lambda s,n,l,f: pisa(fr,s,n,l,0))
RECOGE={1:-17,2:3,3:20} # al andar, las de delante y las de detras se cierran hacia el medio
def zancada(fr,s,n,l,f,u,paso,alza): # una pata a la altura u del ciclo: medio ciclo en el suelo y medio en el aire. Con u hacia atras, anda hacia atras
    w=(u+f/TAU)%1; d,h=(1-4*w,0) if w<.5 else (-math.cos(TAU*(w-.5)),math.sin(TAU*(w-.5))); A,D,largo=CAD[f'pata{n}.{l}']; q=giro([(Z,-s*g(RECOGE[n]))])@D*largo
    pisa(fr,s,n,l,0,alza*max(h,0),A.y+q.y-paso/2*d)
def andar(paso,alza,bote,agacha,cara,abre): # en metros y grados. paso: lo que recorre el pie en el suelo, hacia atras y a velocidad constante; en el aire vuelve
    def fn(fr,t,u):
        b=math.cos(2*t); pon(fr,'cuerpo',[(X,g(agacha)),(Y,g(3.5)*math.sin(t)),(Z,g(3)*math.cos(t))],(0,0,bote*b)); pon(fr,'cabeza',[(X,g(cara)+g(2)*math.sin(2*t-.6)),(Z,-g(3)*math.cos(t))]); tapas(fr,abre+1.2*math.sin(2*t))
        cada(lambda s,n,l,f: zancada(fr,s,n,l,f,u,paso,alza))
    return fn
def aviso(fr,t,u): # tiembla, agacha el cuerno, levanta las alas y escarba
    q=math.sin(3*t); pon(fr,'cuerpo',[(X,g(6)),(Y,g(3)*q)],(.007*q,.018,.004)); pon(fr,'cabeza',[(X,g(2)+g(2)*math.sin(2*t)),(Z,g(3)*math.sin(3*t+1))]); tapas(fr,15+6*math.sin(4*t))
    def una(s,n,l,f): h=t+(0 if s>0 else math.pi); pisa(fr,s,n,l,-24+16*math.sin(h) if n==1 else -4,.024*max(0,math.cos(h)) if n==1 else 0)
    cada(una)
def retroceso(fr,t,u): # sin bucle: la ultima sacudida. Se echa atras y levanta el cuerno para coger impulso. Un ciclo entero, o sea 0,17 m: retroceso en ajustes_bicho.gd
    k=ss(0,.65,u); q=math.sin(1.5*t)*(1-u); pon(fr,'cuerpo',[(X,g(6-19*k)),(Y,g(9)*q)],(.008*q,.018+.022*k,.004-.008*k)); pon(fr,'cabeza',[(X,g(2)-g(7)*k),(Z,g(5)*q)]); tapas(fr,15+15*math.sin(math.pi*min(u/.8,1)))
    cada(lambda s,n,l,f: zancada(fr,s,n,l,f,(1-u)**2,.085,.026))
def patalea(fr,t,cuanto,sube=0): cada(lambda s,n,l,f: pata(fr,s,n,l,cuanto*(RECOGE[n]+16*math.sin(2*t+n*2.1+s)),cuanto*(-4+14*math.sin(3*t+n*1.7+s*.8))+sube))
CAIDO=g(9) # panza arriba se apoya en el caparazon y en el cuerno
def vuelta(fr,rots,sube=0,cara=()): pon(fr,'cuerpo',rots,(0,0,apoyo(rots,cara)+sube)); pon(fr,'cabeza',cara)
def volcado(fr,t,u): vuelta(fr,[(X,CAIDO+g(3)*math.sin(t+.8)),(Y,math.pi+g(12)*math.sin(t))],0,[(X,g(4)*math.sin(2*t))]); tapas(fr,1); patalea(fr,t,1)
def volcarse(fr,t,u): e=ss(0,.75,u); vuelta(fr,[(X,CAIDO*e+g(3)*e*math.sin(.8)),(Y,math.pi*e+g(14)*math.sin(math.pi*ss(.75,1,u)))],.12*math.sin(math.pi*min(u/.75,1))); tapas(fr,1+12*math.sin(math.pi*min(u/.5,1))); patalea(fr,0,e)
def levantarse(fr,t,u): e=ss(.25,.85,u); vuelta(fr,[(X,CAIDO*(1-e)),(Y,math.pi*(1+e)-g(24)*math.sin(math.pi*min(u/.25,1))*(u<.25))],.15*math.sin(math.pi*ss(.2,.9,u))); tapas(fr,1+13*math.sin(math.pi*ss(.45,1,u))); patalea(fr,t,1-e)
def lanzado(fr,t,u): pon(fr,'cuerpo',[(X,-g(7)),(Y,g(5)*math.sin(t)),(Z,g(5)*math.sin(t+1))],(0,0,.012)); pon(fr,'cabeza',[(X,-g(4)),(Z,g(6)*math.sin(t))]); tapas(fr,9+4*math.sin(2*t)); cada(lambda s,n,l,f: pisa(fr,s,n,l,(6 if n==2 else 0),.012+.012*math.sin(2*t+f)))
def volar(fr,t,u): # tieso, con el morro alto, las tapas abiertas y las patas colgando. Las alas finas van aparte, en alas.py
    b=math.sin(t); pon(fr,'cuerpo',[(X,-g(16)+g(2)*b),(Y,g(2.5)*math.sin(t+1))],(0,0,.006*b)); pon(fr,'cabeza',[(X,g(9)-g(2)*b)])
    for s,l in LADOS: pon(fr,'tapa.'+l,[(X,g(34+2*b)),(Y,-s*g(30)),(Z,-s*g(38+2*b))])
    cada(lambda s,n,l,f: pata(fr,s,n,l,RECOGE[n]*1.2+5*math.sin(t+n*1.7),-34+6*math.sin(t+n*2.1+s)))
accion('quieto-loop',60,quieto); accion('andar-loop',10,andar(.085,.022,.005,0,0,1)); accion('embestida-loop',6,andar(.085,.030,.010,4,1,8)); accion('aviso-loop',12,aviso); accion('retroceso',6,retroceso)
accion('volcarse',12,volcarse); accion('volcado-loop',30,volcado); accion('levantarse',14,levantarse); accion('lanzado-loop',18,lanzado); accion('volar-loop',12,volar)
exporta('escarabajo',rig=rig,peso=lambda pieza,gr,p: {'cabeza' if gr=='cuerno' else gr:1})

# ---------- trozos que suelta al morir: su cuerno, una pata y un ala, cada uno centrado. El ala mide 1 m de largo; los demas, algo menos
def trozo(pieza,gr,largo):
    P=PIEZAS[pieza]; ids=[i for i,q in enumerate(P['g']) if q==gr]; n={i:k for k,i in enumerate(ids)}; v=np.array([P['v'][i] for i in ids]); a,b=v.min(0),v.max(0)
    return dict(v=[tuple(p) for p in (v-(a+b)/2)*largo/max(b-a)],f=[[n[i] for i in q] for q in P['f'] if all(i in n for i in q)],c=[P['c'][i] for i in ids],uv=[P['uv'][i] for i in ids],g=[gr]*len(ids))
PIEZAS=dict(PARTS); bpy.ops.wm.read_factory_settings(use_empty=True); PARTS.clear()
for n,pieza,gr,largo in (('cuerno','caparazon','cuerno',.85),('pata','cuerpo','pata2.I',.7),('ala','caparazon','tapa.I',1)): PARTS[n]=trozo(pieza,gr,largo)
exporta('trozos')
