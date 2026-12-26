# Huesos, reparto de la piel entre ellos y animaciones. El muneco mira hacia -Y; D es su derecha (x<0), I su izquierda
from nucleo import *
LADOS=((-1,'D'),(1,'I'))
def monta(brazo_pt):
    ar=bpy.data.armatures.new('Esqueleto'); rig=bpy.data.objects.new('Encapuchado',ar); bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active=rig; bpy.ops.object.mode_set(mode='EDIT')
    def hueso(n,a,b,p=None): e=ar.edit_bones.new(n); e.head=a; e.tail=b; e.parent=ar.edit_bones[p] if p else None
    hueso('raiz',(0,0,0),(0,0,.12)); hueso('cadera',(0,0,.27),(0,0,.36),'raiz'); hueso('torso',(0,0,.36),(0,0,.60),'cadera'); hueso('cabeza',(0,.006,.60),(0,.006,1.0),'torso')
    hueso('capa_atras',(0,.10,.55),(0,.18,.30),'torso'); hueso('capa_cola',(0,.18,.30),(0,.22,.08),'capa_atras'); hueso('cabo',(.062,-.150,.565),(.075,-.17,.39),'torso')
    for s,l in LADOS:
        hueso('capa.'+l,(s*.13,0,.55),(s*.24,0,.12),'torso'); hueso('brazo.'+l,brazo_pt(s,0),brazo_pt(s,1),'torso')
        hueso('pierna.'+l,(s*.068,.003,.27),(s*.069,.003,.18),'cadera'); hueso('espinilla.'+l,(s*.069,.003,.18),(s*.070,.003,.09),'pierna.'+l); hueso('pie.'+l,(s*.070,.004,.085),(s*.085,-.09,.025),'espinilla.'+l) # la rodilla solo se dobla al dormir y al despertar
    bpy.ops.object.mode_set(mode='OBJECT'); return rig
def peso(pieza,g,p):
    x,y,z=p; l='DI'[x>0]
    if g=='cabeza': return {'cabeza':1}
    if g=='capucha': b=ss(.45,-.35,math.cos(math.atan2(x,-y))); k=max(ss(.655,.70+.08*b,z),ss(.105,.145+.08*b,math.hypot(x,(y-.004)/.94))); return {'cabeza':k,'torso':1-k} # el borde del cuello se queda con la bufanda y la nuca se reparte el estiron
    if g=='cuello': k=ss(.57,.625,z); return {'cabeza':k,'torso':1-k}
    if g=='bufanda': return {'torso':1}
    if g=='cabo': k=ss(.57,.50,z); return {'cabo':k,'torso':1-k}
    if g=='chaleco': k=ss(.42,.28,z); q=.35*ss(.34,.22,z)*ss(.0,.05,abs(x)); return {'torso':1-k,'cadera':k*(1-q),'pierna.'+l:k*q}
    if g[:5]=='brazo': k=ss(.57,.50,z); return {'brazo.'+g[5]:k,'torso':1-k}
    if g[:6]=='pierna': l=g[6]; k=ss(.29,.21,z); r=ss(.205,.155,z); q=ss(.105,.075,z); return {'cadera':1-k,'pierna.'+l:k*(1-r),'espinilla.'+l:k*r*(1-q),'pie.'+l:k*r*q}
    if g=='capa': # cuelga de los hombros: atras, cola y los dos lados
        az=math.atan2(x,-y); t=ss(.57,.34,z); a=max(-math.cos(az),0)**2; c=ss(.36,.16,z); return {'torso':1-t,'capa_atras':t*a*(1-c),'capa_cola':t*a*c,'capa.'+l:t*(1-a)}
    raise ValueError(g)
# la cabeza va algo levantada: la camara mira desde arriba y si no la capucha taparia los ojos
VEL,ESCALA=2.4,1.3 # velocidad_de_la_animacion en ajustes_jugador.tres y escala del modelo en encapuchado.tscn: si cambian, regenerar
X,Y,Z=(1,0,0),(0,1,0),(0,0,1); g=math.radians
def anima(rig):
    bpy.context.scene.render.fps=30; ad=rig.animation_data_create()
    def pon(fr,b,rots=(),loc=None): # giros en ejes del muneco, no del hueso
        pb=rig.pose.bones[b]; pb.rotation_mode='QUATERNION'; R0=pb.bone.matrix_local.to_3x3(); R=Matrix.Identity(3)
        for ax,an in rots: R=Matrix.Rotation(an,3,Vector(ax))@R
        pb.rotation_quaternion=(R0.inverted()@R@R0).to_quaternion(); pb.keyframe_insert('rotation_quaternion',frame=fr)
        if loc is not None: pb.location=R0.inverted()@Vector(loc); pb.keyframe_insert('location',frame=fr)
    def accion(nombre,N,fn):
        a=bpy.data.actions.new(nombre); ad.action=a
        for fr in range(N+1): fn(fr,2*math.pi*fr/N)
        tr=ad.nla_tracks.new(); tr.name=nombre; st=tr.strips.new(nombre,0,a); st.action_slot=a.slots[0]; ad.action=None
        for pb in rig.pose.bones: pb.matrix_basis=Matrix.Identity(4)
    def quieto(fr,t): # respira; la tela llega un poco tarde
        b=math.sin(t); pon(fr,'cadera',loc=(0,0,0)); pon(fr,'torso',[(X,g(1.0)*b)]); pon(fr,'cabeza',[(X,-g(9)+g(1.3)*math.sin(t-.7)),(Z,g(2.5)*math.sin(t))])
        pon(fr,'capa_atras',[(X,g(1.6)*math.sin(t-.9))]); pon(fr,'capa_cola',[(X,g(2.0)*math.sin(t-1.5))]); pon(fr,'cabo',[(X,-g(1.5)*max(math.sin(t-.8),0))])
        for s,l in LADOS: pon(fr,'capa.'+l,[(Y,-s*g(1.0)*(1+math.sin(t-1.0)))]); pon(fr,'brazo.'+l,[(X,g(1.5)*math.sin(t-.5))]); pon(fr,'pierna.'+l,loc=(0,0,0)); pon(fr,'pie.'+l)
    def piernas(fr,t,h,avance,sube,phi=0): # cada pie pisa en t=0 (derecho) y t=pi (izquierdo) y se queda clavado en el suelo hasta que despega
        J0=Vector((-.001,-.185)); TAL,PUN=Vector((-.031,-.085)),Vector((.064,-.085)) # tobillo desde la cadera; talon y punta desde el tobillo (adelante, arriba)
        D=.36; d=D/avance; R=lambda a,v: Vector((v.x*math.cos(a)+v.y*math.sin(a),-v.x*math.sin(a)+v.y*math.cos(a)))
        def apoyo(w): # w: 0 pisa, 1 despega. Primero gira sobre el talon y al final sobre la punta
            th=g(-10)*(1-ss(0,.25,w))+g(34)*ss(.5,1,w); piv=TAL if th<0 else PUN; return Vector((.185-D*w,.085))+piv-R(th,piv),th
        for s,l in LADOS:
            u=(t/(2*math.pi)+(0 if s<0 else .5))%1
            if u<d: J,th=apoyo(u/d)
            else:
                w=(u-d)/(1-d); (A,ta),(B,tb)=apoyo(1),apoyo(0); m=-.45*avance*(1-d); w2,w3=w*w,w*w*w
                J=Vector((A.x*(2*w3-3*w2+1)+m*(w3-2*w2+w)+B.x*(3*w2-2*w3)+m*(w3-w2),A.y+(B.y-A.y)*w+sube*math.sin(math.pi*w))); th=ta+(tb-ta)*ss(.15,1,w)+g(22)*math.sin(math.pi*w)*(1-w)
            v=J-Vector((-.003,h)); a=math.atan2(-v.x,-v.y); q=v-R(a,J0); q=R(-phi,q)
            pon(fr,'pierna.'+l,[(X,a-phi)],loc=(0,-q.x,q.y)); pon(fr,'pie.'+l,[(X,th-a)])
        return d
    def bote(t,d): return -math.cos(4*math.pi*((t/(2*math.pi))%.5-d/2)) # abajo a mitad del apoyo, arriba a mitad del vuelo
    def andar(fr,t): # trote: a VEL metros por segundo el pie apoyado no se mueve del sitio
        avance=VEL/ESCALA*20/30; b=bote(t,.36/avance); c=-math.cos(t); s_=math.sin(t); pon(fr,'cadera',[(Y,g(3)*s_)],loc=(0,0,-.010+.017*b)); piernas(fr,t,.27-.010+.017*b,avance,.055)
        pon(fr,'torso',[(X,g(7)-g(1.5)*b),(Z,-g(9)*c),(Y,-g(2)*s_)]); pon(fr,'cabeza',[(X,-g(15)+g(1.5)*bote(t-.5,.29)),(Z,g(4)*c),(Y,-g(3)*math.sin(t-.4))])
        pon(fr,'capa_atras',[(X,g(11)-g(5)*bote(t-.5,.29)),(Y,g(4)*math.sin(t-.7))]); pon(fr,'capa_cola',[(X,g(10)-g(8)*bote(t-.9,.29)),(Y,g(6)*math.sin(t-1.4))]); pon(fr,'cabo',[(X,-g(7)+g(6)*bote(t-.6,.29)),(Y,g(6)*math.sin(t-.6))])
        for s,l in LADOS: q=-s; pon(fr,'brazo.'+l,[(X,g(3)-g(7)*c*q),(Y,s*g(5))]); pon(fr,'capa.'+l,[(X,g(7)+g(5)*c*q),(Y,-s*(g(5)-g(3)*bote(t-.6,.29)))])
    def dash(fr,t): # sprint echado hacia delante, con la tela volando detras; el juego lo acelera (sprint_pasos_por_segundo)
        avance=1.5/ESCALA; b=bote(t,.36/avance); c,v=-math.cos(t),math.sin(t); phi=g(8); pon(fr,'cadera',[(X,phi)],loc=(0,0,-.022+.012*b)); piernas(fr,t,.27-.022+.012*b,avance,.080,phi)
        pon(fr,'torso',[(X,g(16)),(Z,-g(12)*c)]); pon(fr,'cabeza',[(X,-g(24)),(Z,g(3)*c)]); pon(fr,'capa_atras',[(X,g(26)+g(3)*math.sin(2*t))]); pon(fr,'capa_cola',[(X,g(18)+g(7)*math.sin(2*t-1))]); pon(fr,'cabo',[(X,g(20)+g(6)*v)])
        for s,l in LADOS: q=-s; pon(fr,'brazo.'+l,[(X,g(12)-g(8)*c*q),(Y,s*g(5))]); pon(fr,'capa.'+l,[(X,g(20)+g(4)*math.sin(2*t)),(Y,-s*g(5))])
    def patada(fr,L): # con la pierna L; la izquierda es la derecha en espejo. Sin bucle: coge impulso (2), el pie llega en el fotograma 4 de 12 (momento_del_golpe en ajustes_patada.tres), sigue (6) y vuelve
        def k(*v): i=max(j for j in range(5) if TIEMPOS[j]<=fr); i=min(i,3); return v[i]+(v[i+1]-v[i])*ss(TIEMPOS[i],TIEMPOS[i+1],fr)
        TIEMPOS=(0,2,4,6,12); m,O=(1,'I') if L=='D' else (-1,'D'); c=k(0,8,-13,-9,0); pon(fr,'cadera',[(X,g(c)),(Z,m*g(k(0,-10,14,10,0)))],loc=(0,k(0,.02,-.05,-.05,0),k(0,-.015,.012,.006,0)))
        pon(fr,'pierna.'+L,[(X,g(k(0,48,-88,-72,0)))],loc=(0,0,0)); pon(fr,'pie.'+L,[(X,g(k(0,25,22,14,0)))]); pon(fr,'pierna.'+O,[(X,g(k(0,-14,24,20,0)))],loc=(0,0,0)); pon(fr,'pie.'+O,[(X,g(k(0,4,-8,-8,0)))])
        pon(fr,'torso',[(X,g(k(0,12,-6,-2,0))),(Z,m*g(k(0,-14,20,14,0)))]); pon(fr,'cabeza',[(X,g(k(-9,-24,6,0,-9))),(Z,m*g(k(0,14,-24,-16,0)))])
        pon(fr,'capa_atras',[(X,g(k(0,-4,30,34,0)))]); pon(fr,'capa_cola',[(X,g(k(0,-8,26,36,0)))]); pon(fr,'cabo',[(X,g(k(0,12,-18,-10,0)))])
        for s,l in LADOS: q=-s*m; pon(fr,'brazo.'+l,[(X,g(k(0,-34,46,34,0)*q)),(Y,s*g(k(0,18,30,24,0)))]); pon(fr,'capa.'+l,[(X,g(k(0,0,14,16,0))),(Y,-s*g(k(0,6,16,12,0)))])
    def carga(fr,t,L): # la pierna L atras del todo, lista para la patada fuerte y temblando un poco. Es el impulso de la patada (su fotograma 2, pierna_atras en ajustes_patada.gd) mas exagerado, y levanta la capa para que asome el pie
        m,O=(1,'I') if L=='D' else (-1,'D'); v=math.sin(3*t); pon(fr,'cadera',[(X,g(14)),(Z,-m*g(16))],loc=(0,.01,-.018))
        pon(fr,'pierna.'+L,[(X,g(78+3*v)),(Z,m*g(8))],loc=(0,.11,.015)); pon(fr,'pie.'+L,[(X,g(18+4*v))]); pon(fr,'pierna.'+O,[(X,-g(20))],loc=(0,0,0)); pon(fr,'pie.'+O,[(X,g(6))])
        pon(fr,'torso',[(X,g(17+.7*v)),(Z,-m*g(17))]); pon(fr,'cabeza',[(X,-g(34+.6*v)),(Z,m*g(22))])
        pon(fr,'capa_atras',[(X,g(58)+g(1.4)*math.sin(3*t-1)),(Z,-m*g(34))]); pon(fr,'capa_cola',[(X,g(16)+g(3)*math.sin(3*t-2)),(Z,-m*g(10))]); pon(fr,'cabo',[(X,g(12)+g(2)*math.sin(3*t-1))])
        for s,l in LADOS: q=-s*m; pon(fr,'brazo.'+l,[(X,-g(40+1.5*v)*q),(Y,s*g(22))]); pon(fr,'capa.'+l,[(X,-g(16 if l==L else 4)),(Y,-s*g((2 if l==L else 8)+.8*v))])
    def derribo(fr,t): # sin bucle: cae de culo (4), rebota un poco (7), se queda sentado y mareado y se levanta (18 a 24). Lo que dura lo pone derribo_en_el_suelo en ajustes_jugador.tres
        T=(0,4,7,10,17,21,24)
        def k(*v): i=min(max(j for j in range(7) if T[j]<=fr),5); return v[i]+(v[i+1]-v[i])*ss(T[i],T[i+1],fr)
        c=k(0,-24,-14,-10,-6,14,0); p=k(0,-84,-92,-84,-80,-42,0); mareo=ss(7,10,fr)*ss(20,16,fr); q=math.sin(2*math.pi*(fr-7)/7)
        pon(fr,'cadera',[(X,g(c))],loc=(0,k(0,.02,.03,.02,.02,.05,0),k(0,-.165,-.135,-.170,-.170,-.060,0)))
        for s,l in LADOS: pon(fr,'pierna.'+l,[(X,g(p-c)+g(k(0,6,-9,0,0,0,0))*s),(Z,s*g(k(0,14,16,16,16,6,0)))],loc=(0,0,0)); pon(fr,'pie.'+l,[(X,g(k(0,-10,14,0,0,30,0)))])
        pon(fr,'torso',[(X,g(k(0,26,8,12,14,20,0))),(Y,g(5)*q*mareo)]); pon(fr,'cabeza',[(X,g(k(-9,20,-20,-8,-8,-22,-9))),(Y,g(11)*q*mareo),(Z,g(9)*math.cos(2*math.pi*(fr-7)/7)*mareo)])
        pon(fr,'capa_atras',[(X,g(k(0,58,40,42,38,20,0)))]); pon(fr,'capa_cola',[(X,g(k(0,40,48,38,38,10,0)))]); pon(fr,'cabo',[(X,g(k(0,-30,12,-10,-10,-14,0)))])
        for s,l in LADOS: pon(fr,'brazo.'+l,[(X,g(k(0,-46,30,34,30,-16,0))),(Y,-s*g(k(0,40,24,22,20,14,0)))]); pon(fr,'capa.'+l,[(X,g(k(0,22,16,14,12,8,0))),(Y,-s*g(k(0,30,20,22,20,8,0)))])
    def sentado(fr,s,l,cadera,de_pie=0.,pierna=0.,pie=0.): # la pierna derecha estirada y la izquierda doblada, con el pie en el suelo. Los grados cuentan desde estar de pie; con de_pie a 1 las dos van rectas, a los grados de pierna
        M,E,P=(-135,-38,38) if l=='I' else (-75,-75,2); q=1-de_pie; m=M*q+pierna*de_pie; e=E*q+pierna*de_pie # muslo, espinilla y pie
        pon(fr,'pierna.'+l,[(X,g(m-cadera)),(Z,s*g(15)*q)],loc=(0,0,0)); pon(fr,'espinilla.'+l,[(X,g(e-m))]); pon(fr,'pie.'+l,[(X,g(P*q+pie)),(Y,s*g(10)*q)])
    def dormido(fr,t): # sentado con la espalda en una roca, las piernas abiertas (hacia dentro, un pie se mete en el otro), la cabeza caida y respirando despacio
        b=math.sin(t); r=math.sin(t-.6); pon(fr,'cadera',[(X,-g(15))],loc=(0,ATRAS,ASIENTO)); pon(fr,'torso',[(X,g(5)+g(1.6)*b)]); pon(fr,'cabeza',[(X,g(24)+g(2.4)*r),(Y,g(9)),(Z,g(4))])
        for s,l in LADOS: sentado(fr,s,l,-15); pon(fr,'brazo.'+l,[(X,-g(26)+g(1.2)*r),(Y,s*g(2))]); pon(fr,'capa.'+l,[(X,g(10)),(Y,-s*(g(20)+g(1.2)*r))])
        pon(fr,'capa_atras',[(X,g(24)+g(.8)*r)]); pon(fr,'capa_cola',[(X,g(44))]); pon(fr,'cabo',[(X,-g(14)-g(1.5)*b)])
    def despertar(fr,t): # sin bucle: empieza como dormido, levanta la cabeza y mira (10 a 18), se echa hacia delante (27) y se pone de pie. Lo que dura es lo que tarda en poder moverse
        T=(0,10,18,27,34,42)
        def k(*v): i=min(max(j for j in range(6) if T[j]<=fr),4); return v[i]+(v[i+1]-v[i])*ss(T[i],T[i+1],fr)
        c=k(-15,-14,-13,8,14,0); p=k(-87,-87,-87,-84,-42,0)
        pon(fr,'cadera',[(X,g(c))],loc=(0,k(ATRAS,ATRAS,ATRAS,.07,.05,0),k(ASIENTO,ASIENTO,ASIENTO,-.160,-.060,0)))
        for s,l in LADOS: sentado(fr,s,l,c,k(0,0,0,.5,1,1),p,k(0,0,0,16,30,0))
        pon(fr,'torso',[(X,g(k(5,0,1,16,20,0)))]); pon(fr,'cabeza',[(X,g(k(24+2.4*math.sin(-.6),-12,-8,-18,-22,-9))),(Y,g(k(9,-3,2,0,0,0))),(Z,g(k(4,12,-14,-4,0,0)))])
        pon(fr,'capa_atras',[(X,g(k(24+.8*math.sin(-.6),24,24,34,20,0)))]); pon(fr,'capa_cola',[(X,g(k(44,44,44,36,10,0)))]); pon(fr,'cabo',[(X,g(k(-14,-8,-10,-16,-14,0)))])
        for s,l in LADOS: pon(fr,'brazo.'+l,[(X,g(k(-26+1.2*math.sin(-.6),-24,-20,26,-14,0))),(Y,s*g(k(2,2,0,-18,-12,0)))]); pon(fr,'capa.'+l,[(X,g(k(10,10,10,12,8,0))),(Y,-s*g(k(20+1.2*math.sin(-.6),20,20,20,8,0)))])
    ASIENTO=-.200 # lo que baja la cadera al sentarse a dormir: el pantalon se hunde un poco en la hierba, para que no parezca que flota
    ATRAS=.08 # lo que se echa hacia atras para apoyarse: el choque del personaje no cabe mas cerca de la roca
    accion('patada_derecha',12,lambda fr,t:patada(fr,'D')); accion('patada_izquierda',12,lambda fr,t:patada(fr,'I'))
    accion('carga_derecha-loop',12,lambda fr,t:carga(fr,t,'D')); accion('carga_izquierda-loop',12,lambda fr,t:carga(fr,t,'I'))
    accion('derribo',24,derribo); accion('despertar',42,despertar)
    accion('dash-loop',12,dash); accion('quieto-loop',90,quieto); accion('andar-loop',20,andar); accion('dormido-loop',80,dormido)
