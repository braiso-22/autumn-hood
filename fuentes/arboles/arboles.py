# Genera los arboles del bosque: blender -b --python fuentes/arboles/arboles.py -- carpeta_de_salida
# Mismo estilo que el arbol de la casita, con hojas mas grandes y menos triangulos para poder poner muchos
import bpy, math, random, sys
from mathutils import Vector, noise
OUT=sys.argv[sys.argv.index('--')+1]
def hexc(h): return Vector([((int(h[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4)])
MADERA=hexc('8E6243')
class Arbol:
    def __init__(s,semilla): s.P={}; s.az=random.Random(semilla)
    def pieza(s,mat,vs,fs,cs,ns=None):
        P=s.P.setdefault(mat,dict(v=[],f=[],c=[],n=[])); o=len(P['v']); P['v']+=[Vector(v) for v in vs]; P['c']+=cs; P['n']+=ns or [None]*len(vs); P['f']+=[[o+i for i in f] for f in fs]
    def rama(s,pts,rad,lados=8):
        vs=[]; fs=[]; n=len(pts); pts=[Vector(p) for p in pts]
        for i,p in enumerate(pts):
            d=(pts[min(i+1,n-1)]-pts[max(i-1,0)]).normalized(); u=(Vector((1,0,0))-d*d.x).normalized(); w=d.cross(u)
            vs+=[p+(u*math.cos(2*math.pi*k/lados)+w*math.sin(2*math.pi*k/lados))*rad[i] for k in range(lados)]
        for i in range(n-1): fs+=[(i*lados+k,i*lados+(k+1)%lados,(i+1)*lados+(k+1)%lados,(i+1)*lados+k) for k in range(lados)]
        z0,z1=min(v.z for v in vs),max(v.z for v in vs); s.pieza('madera',vs,fs,[MADERA*(.7+.4*(v.z-z0)/(z1-z0)) for v in vs])
    def hojas(s,C,r,n,tam,c1,c2,sq=(1,1,.88),cono=0):
        """Bola de hojas sueltas con normales de esfera; con cono, se estrecha hacia arriba."""
        C=Vector(C); f=lambda d: Vector((d.x*sq[0]*(1-cono*d.z),d.y*sq[1]*(1-cono*d.z),d.z*sq[2]))
        m=bpy.data.meshes.new('b'); import bmesh; b=bmesh.new(); bmesh.ops.create_icosphere(b,subdivisions=2,radius=1); vs=[C+f(v.co.normalized())*r*.86*(1+.12*noise.noise(v.co*1.1+C)) for v in b.verts]
        s.pieza('interior',vs,[[v.index for v in q.verts] for q in b.faces],[c1*.55*(.7+.4*(v.co.z*.5+.5)) for v in b.verts]); b.free()
        a=s.az; U=a.uniform
        for i in range(n):
            z=1-2*(i+.5)/n; g=i*2.39996+U(-.2,.2); q=math.sqrt(1-z*z); d=Vector((q*math.cos(g),q*math.sin(g),z))
            if d.z<-.8: continue
            p=C+f(d)*r*U(.86,1.06); t=Vector((0,0,-1))+d*d.z; t=t.normalized() if t.length>.1 else Vector((1,0,0))
            t=(t+Vector((U(-.7,.7),U(-.7,.7),U(-.7,.7)))).normalized(); up=(d-t*.55).normalized(); lado=t.cross(up).normalized(); e=tam*U(.75,1.25)
            k=max(0,min(1,d.z*.5+.5+U(-.18,.18))); col=(c1*(1-k)+c2*k)*(.72+.36*k)*U(.93,1.07); nn=(d+Vector((0,0,.25))).normalized()
            s.pieza('hojas',[p+t*e*b_+lado*e*w+up*e*u for b_,w,u in ((-.5,0,0),(-.15,-.36,.06),(-.15,.36,.06),(.25,-.34,.05),(.25,.34,.05),(.56,0,-.05))],[(0,2,1),(1,2,4,3),(3,4,5)],[col]*6,[nn]*6)
    def guarda(s,nombre):
        bpy.ops.wm.read_factory_settings(use_empty=True); tris=0; alto=0; ancho=0
        for mat,P in s.P.items():
            me=bpy.data.meshes.new(mat); me.from_pydata(P['v'],[],P['f']); me.update(); N=[Vector() for _ in P['v']]
            for pl in me.polygons:
                for i in pl.vertices: N[i]+=pl.normal*pl.area
            N=[(q if q is not None else N[i]).normalized() for i,q in enumerate(P['n'])]
            ca=me.color_attributes.new('Col','FLOAT_COLOR','POINT'); ca.data.foreach_set('color',[x for c in P['c'] for x in (min(c.x,1),min(c.y,1),min(c.z,1),1)]); me.color_attributes.active_color=ca
            me.polygons.foreach_set('use_smooth',[True]*len(me.polygons)); me.normals_split_custom_set_from_vertices([tuple(n) for n in N])
            ob=bpy.data.objects.new(mat,me); bpy.context.collection.objects.link(ob); m=bpy.data.materials.new(mat); m.use_nodes=True; nt=m.node_tree; b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
            at=nt.nodes.new('ShaderNodeVertexColor'); at.layer_name='Col'; nt.links.new(at.outputs[0],b.inputs['Base Color']); me.materials.append(m); me.calc_loop_triangles(); tris+=len(me.loop_triangles)
            alto=max(alto,max(v.z for v in P['v'])); ancho=max(ancho,max(math.hypot(v.x,v.y) for v in P['v']))
        bpy.ops.export_scene.gltf(filepath=f'{OUT}/{nombre}.glb',export_format='GLB',export_vertex_color='ACTIVE',export_normals=True,export_yup=True); print(f'ARBOL {nombre} triangulos {tris} alto {alto:.2f} radio {ancho:.2f}')
V1,V2=hexc('5E9F4A'),hexc('B5D65E')
a=Arbol(3) # copa redonda y ancha
a.rama([(0,0,-.05),(.03,0,.35),(.09,.02,.9),(.03,-.02,1.5),(-.06,0,2.1),(-.03,0,2.7)],[.40,.26,.20,.18,.15,.08]); a.rama([(.04,0,1.4),(.45,-.12,1.9),(.8,-.2,2.4)],[.11,.08,.04],6); a.rama([(0,0,1.65),(-.45,.1,2.05),(-.75,.15,2.5)],[.10,.07,.04],6)
for c,r,n in [((0,0,3.3),1.10,330),((.85,-.25,2.7),.78,190),((-.85,.15,2.75),.80,190),((.1,-.75,2.6),.70,150),((-.1,.75,2.75),.75,160),((.3,.1,3.95),.70,150)]: a.hojas(c,r,n,.36,V1,V2)
a.guarda('redondo')
a=Arbol(8) # mas alto y estrecho, de un verde mas frio
a.rama([(0,0,-.05),(-.02,.02,.4),(-.07,0,1.1),(.02,.03,1.9),(.06,0,2.8),(.02,0,3.6)],[.36,.22,.17,.15,.12,.06]); a.rama([(-.03,0,1.6),(.32,.15,2.1),(.5,.25,2.6)],[.09,.06,.03],6)
f1,f2=hexc('4C9158'),hexc('9CCB66')
for c,r,n in [((0,0,3.1),1.0,280),((.45,.3,2.45),.72,160),((-.5,-.2,2.55),.74,160),((.05,-.45,2.3),.62,120),((.05,.05,4.15),.86,220),((-.05,0,4.95),.58,120)]: a.hojas(c,r,n,.34,f1,f2,(1,1,1))
a.guarda('alto')
a=Arbol(5) # abeto de faldas mullidas
a.rama([(0,0,-.05),(.01,0,.4),(0,.02,1.2),(.02,0,3.4)],[.30,.19,.15,.05])
p1,p2=hexc('37775A'),hexc('7DB56A')
for z,r,n in [(1.35,1.28,300),(2.25,1.04,240),(3.1,.80,180),(3.85,.56,120),(4.5,.34,60)]: a.hojas((a.az.uniform(-.05,.05),a.az.uniform(-.05,.05),z),r,n,.33,p1,p2,(1,1,.62),.42)
a.guarda('abeto')
# ---------- arbustos del seto: bajos, para que no tapen al personaje, y de medio metro de radio
def flores(a,C,r,sq,n,colores):
    U=a.az.uniform
    for i in range(n):
        g=i*2.39996+U(-.4,.4); z=U(.15,.9); q=math.sqrt(1-z*z); d=Vector((q*math.cos(g),q*math.sin(g),z)); p=Vector(C)+Vector((d.x*sq[0],d.y*sq[1],d.z*sq[2]))*r*1.06
        u=d.cross(Vector((0,0,1))).normalized(); w=d.cross(u); col=a.az.choice(colores); e=U(.045,.062)
        for k in range(5):
            t=2*math.pi*k/5; m=u*math.cos(t)+w*math.sin(t); l=u*-math.sin(t)+w*math.cos(t); a.pieza('flor',[p,p+(m*.62-l*.42+d*.18)*e,p+(m*1.05+d*.22)*e,p+(m*.62+l*.42+d*.18)*e],[(0,1,2,3)],[col*.8,col,col,col],[d]*4)
        a.pieza('flor',[p+d*e*.22+(u*math.cos(t)+w*math.sin(t))*e*.26 for t in (0,2.1,4.2)],[(0,1,2)],[hexc('F2C14E')]*3,[d]*3)
R,B,L=hexc('FF8FA3'),hexc('FFF3EC'),hexc('B79CED')
a=Arbol(21); [a.hojas(c,r,n,.17,V1*.85,hexc('A4CC5C'),(1,1,.85)) for c,r,n in [((0,0,.27),.42,120),((.22,.1,.2),.28,60),((-.2,-.12,.2),.30,60)]]; a.guarda('arbusto')
a=Arbol(22); a.hojas((0,0,.25),.46,150,.16,f1,f2,(1,1,.78)); a.hojas((.1,-.2,.18),.27,50,.16,f1,f2,(1,1,.8)); a.guarda('arbusto_ancho')
a=Arbol(23); a.hojas((0,0,.26),.43,130,.16,V1*.8,hexc('8FC257'),(1,1,.82)); flores(a,(0,0,.26),.43,(1,1,.82),9,[R,R,B]); a.guarda('arbusto_rosa')
a=Arbol(24); a.hojas((0,0,.25),.44,130,.16,f1,f2,(1,1,.8)); flores(a,(0,0,.25),.44,(1,1,.8),9,[L,L,B]); a.guarda('arbusto_lila')
# ---------- arboles viejos: la camara casi nunca llega a la copa, asi que la edad se tiene que ver en el tronco
MUSGO=hexc('6F9A45')
def tronco_viejo(a,pts,rad,nudos=5,lados=20):
    """Tronco grueso con costillas que se abren en raices, y musgo por abajo y por un lado."""
    n0=len(a.P.get('madera',{'v':[]})['v']); a.rama(pts,rad,lados); P=a.P['madera']; eje=[Vector(p) for p in pts]
    for i,c in enumerate(eje):
        for k in range(lados):
            j=n0+i*lados+k; v=P['v'][j]; g=2*math.pi*k/lados; costilla=math.cos(nudos*g+i*.35); f=1+(.30 if i==0 else .20 if i==1 else .09)*costilla+.10*noise.noise(v*1.7); P['v'][j]=c+(v-c)*f
            m=max(0,min(1,1.05-v.z/1.7+.7*noise.noise(v*2.1)+.25*math.cos(g-2))); P['c'][j]=(P['c'][j]*(.80+.16*costilla)).lerp(MUSGO*.8,m*.75)
def raices(a,n,r0,r1,gordo):
    for i in range(n):
        g=2*math.pi*(i+a.az.uniform(-.25,.25))/n; l=r1*a.az.uniform(.75,1.15); q=g+a.az.uniform(-.35,.35); n0=len(a.P['madera']['v'])
        a.rama([(math.cos(g)*r0*.5,math.sin(g)*r0*.5,.62),(math.cos(g)*r0,math.sin(g)*r0,.30),(math.cos(q)*(r0+l)*.62,math.sin(q)*(r0+l)*.62,.10),(math.cos(q)*l*1.05,math.sin(q)*l*1.05,-.10)],[gordo,gordo*.85,gordo*.6,gordo*.25],7)
        P=a.P['madera']
        for j in range(n0,len(P['v'])): P['c'][j]=(MADERA*.75).lerp(MUSGO*.8,max(0,min(1,.45+1.1*noise.noise(P['v'][j]*2.3))))
a=Arbol(31) # roble viejo: tronco retorcido y copa ancha y alta
tronco_viejo(a,[(0,0,-.1),(.03,0,.45),(.16,.05,1.3),(.10,.12,2.3),(-.12,.06,3.3),(-.08,0,4.4),(0,0,5.6)],[.86,.62,.50,.46,.42,.30,.14]); raices(a,6,.62,1.55,.24)
for q in ([(.05,0,2.7),(.75,-.25,3.3),(1.35,-.45,4.3)],[(-.1,.05,3.0),(-.8,.25,3.5),(-1.4,.4,4.4)],[(-.1,0,3.4),(-.1,-.8,4.0),(0,-1.3,4.8)],[(-.1,0,3.5),(.1,.8,4.1),(.2,1.3,4.9)]): a.rama(q,[.24,.17,.08],8)
a.rama([(.12,-.05,1.9),(.62,-.42,2.25),(.85,-.62,2.75),(1.12,-.70,2.95)],[.13,.09,.05,.015],6); a.rama([(.72,-.5,2.45),(1.05,-.35,2.6)],[.05,.012],5) # rama seca
o1,o2=hexc('4A8347'),hexc('A3C659')
for c,r,n in [((0,0,5.6),1.65,400),((1.5,-.4,4.7),1.20,250),((-1.55,.4,4.8),1.25,260),((.05,-1.45,4.9),1.15,230),((.2,1.5,5.0),1.15,230),((.5,.2,6.9),1.10,210),((-.7,-.3,6.5),.95,160)]: a.hojas(c,r,n,.46,o1,o2)
a.guarda('roble_viejo')
a=Arbol(32) # abeto viejo: casi el doble de alto, con el tronco al aire y munones de ramas
tronco_viejo(a,[(0,0,-.1),(0,.02,.4),(.04,.03,1.4),(.02,0,2.8),(0,.02,4.6),(0,0,8.2)],[.64,.45,.37,.32,.25,.05],4,16); raices(a,5,.45,1.1,.17)
for z,g,l in ((1.35,.4,.55),(1.75,2.6,.7),(2.05,4.4,.5),(1.05,5.4,.45)): a.rama([(0,0,z),(math.cos(g)*l*.7,math.sin(g)*l*.7,z+.02),(math.cos(g)*l*1.3,math.sin(g)*l*1.3,z-.12)],[.09,.05,.012],5)
v1,v2=hexc('2F6B54'),hexc('74A964')
for z,r,n in [(2.75,1.70,380),(3.9,1.48,320),(4.95,1.24,260),(5.9,1.00,200),(6.75,.78,140),(7.5,.55,90),(8.15,.34,50)]: a.hojas((a.az.uniform(-.09,.09),a.az.uniform(-.09,.09),z),r,n,.40,v1,v2,(1,1,.60),.42)
a.guarda('abeto_viejo')
a=Arbol(33) # matorral del sotobosque: hoja mas grande, para llenar mucho con pocos triangulos
for c,r,n in [((0,0,.50),.62,95),((.48,.15,.36),.44,50),((-.42,-.25,.38),.46,50),((.05,.45,.32),.40,40)]: a.hojas(c,r,n,.30,hexc('3F7F48'),hexc('8DBB57'),(1,1,.88))
a.guarda('matorral')
