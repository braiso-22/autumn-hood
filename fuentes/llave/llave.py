# Modela la llave antigua y saca su imagen: blender -b --factory-startup -P fuentes/llave/llave.py -- carpeta_de_salida [lado] [muestras] [vistas]
# Por cada vista deja vista_cruda.png (sin fondo), vista_normal.png y vista_datos.png (distancia, rincones y cobre). Despues, acabados.py
# le da el aspecto de dibujo. La del juego es la vista «diagonal» a 2400 con el acabado «tinta», reducida a 1280.
import bpy, sys, math
from mathutils import Vector, Matrix
arg=sys.argv[sys.argv.index('--')+1:]; OUT=arg[0]; LADO=int(arg[1]) if len(arg)>1 else 1280; MUESTRAS=int(arg[2]) if len(arg)>2 else 160; PEDIDAS=arg[3].split(',') if len(arg)>3 else ['diagonal']
def hexc(h): return [x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in (int(h[i:i+2],16)/255 for i in (0,2,4))]
bpy.ops.wm.read_factory_settings(use_empty=True)
col=bpy.context.scene.collection; piezas=[]
def malla(nombre,v,f):
    m=bpy.data.meshes.new(nombre); m.from_pydata(v,[],f); m.update(); o=bpy.data.objects.new(nombre,m); col.objects.link(o); piezas.append(o); return o
def tubo(p,r,cerrado=False,plano=1.0,n=20): # tubo por los puntos p con radio r[i], aplastado en z
    v=[];f=[];k=len(p)
    for i in range(k):
        a=p[i-1] if (i or cerrado) else p[i]; b=p[(i+1)%k] if (i<k-1 or cerrado) else p[i]
        t=(Vector(b)-Vector(a)).normalized(); l=Vector((-t.y,t.x,0))
        for j in range(n):
            g=2*math.pi*j/n; q=Vector(p[i])+l*(r[i]*math.cos(g))+Vector((0,0,r[i]*plano*math.sin(g))); v.append(q)
    for i in range(k if cerrado else k-1):
        for j in range(n): a=i*n+j; b=i*n+(j+1)%n; c=((i+1)%k)*n; f.append((a,b,c+(j+1)%n,c+j))
    if not cerrado: f+=[tuple(range(n))[::-1],tuple((k-1)*n+j for j in range(n))]
    return malla('tubo',v,f)
def curva(a,b,c,n): return [tuple((1-t)**2*a[i]+2*t*(1-t)*b[i]+t*t*c[i] for i in range(2))+(0,) for t in (k/n for k in range(n))]
def torno(perfil,n=64): # perfil: (y, radio)
    v=[(r*math.cos(2*math.pi*j/n),y,r*math.sin(2*math.pi*j/n)) for y,r in perfil for j in range(n)]; f=[]
    for i in range(len(perfil)-1):
        for j in range(n): a=i*n+j; b=i*n+(j+1)%n; f.append((a,b,b+n,a+n))
    return malla('torno',v,f+[tuple(range(n))[::-1],tuple((len(perfil)-1)*n+j for j in range(n))])

def prisma(p,z0,z1): # placa entre dos alturas; p en sentido contrario a las agujas
    k=len(p); return malla('placa',[(x,y,z) for z in (z0,z1) for x,y in p],[tuple(range(k))[::-1],tuple(range(k,2*k))]+[(i,(i+1)%k,k+(i+1)%k,k+i) for i in range(k)])
cortes=[]
def cortar(o,p): # agujero de lado a lado con la forma p
    h=prisma(p,-1,1); piezas.remove(h); h.hide_render=True; cortes.append(h); b=o.modifiers.new('hueco','BOOLEAN'); b.operation='DIFFERENCE'; b.object=h
def gota(a,b,r,n=28): # de punta en a y redonda en b
    a=Vector(a); b=Vector(b); d=b-a; l=d.length; g=math.atan2(d.y,d.x); q=math.acos(min(r/l,1)); return [tuple(a)]+[(b.x+r*math.cos(t),b.y+r*math.sin(t)) for t in (g+math.pi+q+(2*math.pi-2*q)*i/n for i in range(n+1))]

# ---------- cabeza: hoja de arce calada, un cerco y sus nervios
MEDIA=[(0,-.30),(.24,-.20),(.52,-.36),(.52,-.15),(.95,-.12),(.70,.12),(.82,.26),(1.20,.56),(.84,.56),(.80,.80),(.46,.55),(.36,.62),(.48,1.02),(.25,.98),(0,1.50)]
borde=MEDIA+[(-x,y) for x,y in MEDIA[-2:0:-1]]; cerco=[]
for i,a in enumerate(borde):
    b=borde[(i+1)%len(borde)]; m=((a[0]+b[0])/2,(a[1]+b[1])/2); d=Vector((-m[0],.42-m[1])); d=d.normalized()*.035 if d.length else d
    cerco+=curva(a,(m[0]+d.x,m[1]+d.y),b,10)
tubo(cerco,[.062]*len(cerco),True,1.15)
lamina=prisma([q[:2] for q in cerco],-.030,.030)
for a,b,r in [((.09,.06),(.27,.36),.105),((.075,.80),(.14,1.0),.058),((.09,.55),(.22,.66),.05),((.24,.0),(.56,.14),.075),((.52,.34),(.68,.49),.055),((.22,-.215),(.40,-.215),.042),((.56,-.085),(.70,-.03),.035)]:
    cortar(lamina,gota(a,b,r)); cortar(lamina,gota((-a[0],a[1]),(-b[0],b[1]),r))
def nervio(a,b,comba,r0,r1,n=16):
    m=((a[0]+b[0])/2+comba[0],(a[1]+b[1])/2+comba[1]); p=curva(a,m,b,n)+[(*b,0)]; tubo(p,[r0+(r1-r0)*i/n for i in range(n+1)],plano=1.1)
nervio((0,-.34),(0,1.44),(0,0),.075,.035)
for s in (-1,1):
    nervio((0,-.26),(s*1.12,.53),(s*.05,.10),.062,.032); nervio((0,-.28),(s*.88,-.12),(s*.02,.06),.052,.03)
    nervio((0,.62),(s*.44,.96),(s*.04,-.03),.04,.026); nervio((s*.50,.17),(s*.76,.74),(s*-.02,.06),.038,.026); nervio((s*.60,.24),(s*.76,.24),(0,-.02),.03,.026)
    nervio((s*.40,-.16),(s*.50,-.32),(0,0),.032,.024)

# ---------- tija torneada
def anillo(y,r,a): return [(y+a*math.cos(t),r+a*.9*math.sin(t)) for t in (math.pi*k/12 for k in range(13))]
perfil=[(-.24,.05)]+anillo(-.36,.10,.05)+anillo(-.52,.17,.075)+anillo(-.66,.11,.045)
perfil+=[(-.71-.51*u,.104+.074*math.sin(math.pi*u**.85)**1.4) for u in (k/24 for k in range(25))]+anillo(-1.27,.13,.045)+[(-1.34,.098),(-1.70,.092)]
perfil+=anillo(-1.76,.11,.035)+[(-1.82,.092),(-2.40,.092)]+anillo(-2.47,.125,.045)+[(-2.54,.10),(-3.30,.10)]+anillo(-3.37,.135,.05)+[(-3.44,.09)]
perfil+=[(-3.55+.12*math.cos(t),max(.12*math.sin(t),.004)) for t in (math.pi*(.18+.82*k/14) for k in range(15))]
torno(perfil)

# ---------- paleton: placa con muescas de laberinto
P=[(.05,-2.60),(.80,-2.60),(.80,-2.82),(.58,-2.82),(.58,-2.92),(.80,-2.92),(.80,-3.06),(.44,-3.06),(.44,-3.14),(.80,-3.14),(.80,-3.27),(.05,-3.27)]
paleton=prisma(P[::-1],-.085,.085); cortar(paleton,[(.27+.085*math.cos(t),-2.93+.085*math.sin(t)) for t in (2*math.pi*k/32 for k in range(32))])
for a,b in [((.13,-2.70),(.70,-2.70)),((.13,-3.17),(.36,-3.17))]: tubo([(*a,.085),(*b,.085)],[.022]*2); tubo([(*a,-.085),(*b,-.085)],[.022]*2) # filetes en relieve

# ---------- todo fundido en una sola pieza de metal, con los cantos suaves
vl=bpy.context.view_layer; vl.update(); dg=bpy.context.evaluated_depsgraph_get(); V=[];F=[]
for o in piezas:
    m=o.evaluated_get(dg).to_mesh(); n=len(V); V+=[o.matrix_world@v.co for v in m.vertices]; F+=[tuple(n+i for i in p.vertices) for p in m.polygons]
for o in piezas+cortes: bpy.data.objects.remove(o)
piezas=[]; llave=malla('llave',V,F)
r=llave.modifiers.new('r','REMESH'); r.mode='VOXEL'; r.voxel_size=.0095; s=llave.modifiers.new('s','SMOOTH'); s.iterations=7; s.factor=.5
vl.update(); dg=bpy.context.evaluated_depsgraph_get(); m=bpy.data.meshes.new_from_object(llave.evaluated_get(dg)); llave.modifiers.clear(); llave.data=m
m.polygons.foreach_set('use_smooth',[True]*len(m.polygons)); print('CARAS',len(m.polygons))

# ---------- laton envejecido: patina en los rincones, cantos gastados y brillantes
mat=bpy.data.materials.new('laton'); mat.use_nodes=True; nt=mat.node_tree; N=nt.nodes; L=nt.links; bs=next(n for n in N if n.type=='BSDF_PRINCIPLED')
def nodo(t,**k):
    n=N.new(t)
    for a,x in k.items(): setattr(n,a,x)
    return n
def rampa(ent,puntos):
    n=nodo('ShaderNodeValToRGB'); e=n.color_ramp.elements
    while len(e)<len(puntos): e.new(.5)
    for q,(p,c) in zip(e,puntos): q.position=p; q.color=(*c,1)
    L.new(ent,n.inputs[0]); return n.outputs[0]
def mezcla(f,a,b,modo='MIX'):
    n=nodo('ShaderNodeMixRGB',blend_type=modo)
    for i,x in enumerate((f,a,b)):
        if isinstance(x,(int,float)): n.inputs[i].default_value=x
        elif isinstance(x,(list,tuple)): n.inputs[i].default_value=(*x,1)
        else: L.new(x,n.inputs[i])
    return n.outputs[0]
co=nodo('ShaderNodeTexCoord').outputs['Object']
def ruido(e,d=5):
    n=nodo('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=e; n.inputs['Detail'].default_value=d; L.new(co,n.inputs['Vector']); return n.outputs[0]
W=(1,1,1); K=(0,0,0)
ao=nodo('ShaderNodeAmbientOcclusion',samples=6,only_local=True); ao.inputs['Distance'].default_value=.30
punta=nodo('ShaderNodeNewGeometry').outputs['Pointiness']
base=rampa(ruido(1.7),[(.32,hexc('B9762A')),(.52,hexc('DDA03C')),(.70,hexc('F0C160'))])
# la hoja se va volviendo cobriza hacia las puntas
sep=nodo('ShaderNodeSeparateXYZ'); L.new(co,sep.inputs[0]); lejos=nodo('ShaderNodeMapRange'); lejos.inputs[1].default_value=-.25; lejos.inputs[2].default_value=1.25; L.new(sep.outputs[1],lejos.inputs[0])
lado=nodo('ShaderNodeMath',operation='ABSOLUTE'); L.new(sep.outputs[0],lado.inputs[0]); suma=nodo('ShaderNodeMath',operation='MULTIPLY_ADD'); L.new(lado.outputs[0],suma.inputs[0]); suma.inputs[1].default_value=.55; L.new(lejos.outputs[0],suma.inputs[2])
base=mezcla(rampa(suma.outputs[0],[(.12,K),(.95,(.72,)*3)]),base,hexc('CC5A26'))
sucio=mezcla(1.0,rampa(ao.outputs['AO'],[(.58,W),(.97,K)]),rampa(ruido(5),[(.25,(.45,)*3),(.6,W)]),'MULTIPLY')
base=mezcla(sucio,base,hexc('2F1B12')); verdin=mezcla(1.0,rampa(ao.outputs['AO'],[(.66,W),(.995,K)]),rampa(ruido(3.6),[(.44,K),(.60,(.85,)*3)]),'MULTIPLY'); base=mezcla(verdin,base,hexc('5B8C74'))
gasto=rampa(punta,[(.515,K),(.57,W)]); base=mezcla(gasto,base,hexc('FFE3A0')); L.new(base,bs.inputs['Base Color'])
bs.inputs['Metallic'].default_value=.88
L.new(mezcla(sucio,rampa(ruido(7),[(.3,(.24,)*3),(.7,(.40,)*3)]),(.75,)*3),bs.inputs['Roughness'])
bu=nodo('ShaderNodeBump'); bu.inputs['Strength'].default_value=.16; bu.inputs['Distance'].default_value=.03; L.new(ruido(6,3),bu.inputs['Height']); L.new(bu.outputs[0],bs.inputs['Normal'])
llave.data.materials.clear(); llave.data.materials.append(mat)

# ---------- contorno: una funda del reves, algo mas gorda, que solo se ve por detras
GORDO=.028; f=m.copy(); 
for v,nn in zip(f.vertices,[x.normal.copy() for x in m.vertices]): v.co+=nn*GORDO
f.flip_normals(); funda=bpy.data.objects.new('contorno',f); col.objects.link(funda)
tm=bpy.data.materials.new('tinta'); tm.use_nodes=True; T=tm.node_tree; T.nodes.clear(); g=T.nodes.new('ShaderNodeNewGeometry'); e=T.nodes.new('ShaderNodeEmission'); e.inputs[0].default_value=(*hexc('2E1A10'),1)
tr=T.nodes.new('ShaderNodeBsdfTransparent'); mx=T.nodes.new('ShaderNodeMixShader'); o=T.nodes.new('ShaderNodeOutputMaterial'); T.links.new(g.outputs['Backfacing'],mx.inputs[0]); T.links.new(e.outputs[0],mx.inputs[1]); T.links.new(tr.outputs[0],mx.inputs[2]); T.links.new(mx.outputs[0],o.inputs[0])
f.materials.clear(); f.materials.append(tm)
for a in ('visible_diffuse','visible_glossy','visible_transmission','visible_shadow','visible_volume_scatter'): setattr(funda,a,False)

# ---------- posturas: giro en la pantalla, cabeceo (positivo acerca la hoja), vuelta sobre si misma y objetivo de la camara
VISTAS=dict(diagonal=(38,-14,24,110),espejo=(-38,-14,156,110),vertical=(0,-8,22,110),tumbada=(74,-12,204,110),hoja_delante=(32,50,20,42),paleton_delante=(40,-50,28,42))

# ---------- luces: una grande calida arriba a la izquierda, un filo frio a la derecha y rebote por debajo
sc=bpy.context.scene
def panel(p,t,e,c,x,y):
    l=bpy.data.lights.new('l','AREA'); l.shape='RECTANGLE'; l.size=x; l.size_y=y; l.energy=e; l.color=c; q=bpy.data.objects.new('l',l); q.location=p; q.rotation_euler=(Vector(t)-Vector(p)).to_track_quat('-Z','Y').to_euler(); col.objects.link(q)
panel((-3.5,4.2,5),(0,0,0),560,(1,.90,.74),3.2,3.2); panel((4.4,.6,.6),(0,0,0),420,(.45,.66,1),1,6); panel((-1.5,-4.8,2.5),(0,0,0),110,(1,.72,.45),4,1.2); panel((1.2,2.5,7),(0,0,0),120,(1,.96,.88),.6,5)
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; WN=w.node_tree; bg=next(n for n in WN.nodes if n.type=='BACKGROUND'); tc=WN.nodes.new('ShaderNodeTexCoord'); sp=WN.nodes.new('ShaderNodeSeparateXYZ'); cr=WN.nodes.new('ShaderNodeValToRGB'); mr=WN.nodes.new('ShaderNodeMapRange'); mr.inputs[1].default_value=-1
WN.links.new(tc.outputs['Generated'],sp.inputs[0]); WN.links.new(sp.outputs[1],mr.inputs[0]); WN.links.new(mr.outputs[0],cr.inputs[0]); WN.links.new(cr.outputs[0],bg.inputs[0])
E=cr.color_ramp.elements; E[0].position=.2; E[0].color=(*hexc('4A2F2A'),1); E[1].position=.85; E[1].color=(*hexc('F2DDB4'),1); q=E.new(.5); q.color=(*hexc('7A5C46'),1); bg.inputs[1].default_value=.38
cam=bpy.data.cameras.new('c'); c=bpy.data.objects.new('c',cam); col.objects.link(c); sc.camera=c
sc.render.engine='CYCLES'; sc.cycles.samples=MUESTRAS; sc.cycles.use_denoising=True; sc.render.film_transparent=True; sc.render.resolution_x=sc.render.resolution_y=LADO; sc.view_settings.view_transform='Standard'
sc.cycles.transparent_max_bounces=16
try:
    pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='METAL'; pr.get_devices(); [setattr(d,'use',d.type=='METAL') for d in pr.devices]; sc.cycles.device='GPU'
except Exception as x: print('CPU',x)
sc.render.image_settings.file_format='PNG'; sc.render.image_settings.color_mode='RGBA'
# material que en vez de luz pinta un dato de la superficie
def pinta(nombre,*canales):
    t=bpy.data.materials.new(nombre); t.use_nodes=True; T=t.node_tree; T.nodes.clear(); e=T.nodes.new('ShaderNodeEmission'); o=T.nodes.new('ShaderNodeOutputMaterial'); T.links.new(e.outputs[0],o.inputs[0]); return t,T,e
mn,T,e=pinta('normal'); g=T.nodes.new('ShaderNodeNewGeometry'); v=T.nodes.new('ShaderNodeVectorMath'); v.operation='MULTIPLY_ADD'; v.inputs[1].default_value=v.inputs[2].default_value=(.5,.5,.5); T.links.new(g.outputs['Normal'],v.inputs[0]); T.links.new(v.outputs[0],e.inputs[0])
md,T,e=pinta('datos'); g=T.nodes.new('ShaderNodeNewGeometry'); z=T.nodes.new('ShaderNodeSeparateXYZ'); z2=T.nodes.new('ShaderNodeMapRange'); z2.inputs[1].default_value=-3; z2.inputs[2].default_value=3; u=T.nodes.new('ShaderNodeCombineXYZ'); T.links.new(g.outputs['Position'],z.inputs[0]); T.links.new(z.outputs[2],z2.inputs[0]); T.links.new(z2.outputs[0],u.inputs[0])
q=T.nodes.new('ShaderNodeAmbientOcclusion'); q.samples=6; q.only_local=True; q.inputs['Distance'].default_value=.30; T.links.new(q.outputs['AO'],u.inputs[1])
tc=T.nodes.new('ShaderNodeTexCoord'); sx=T.nodes.new('ShaderNodeSeparateXYZ'); ab=T.nodes.new('ShaderNodeMath'); ab.operation='ABSOLUTE'; mr=T.nodes.new('ShaderNodeMapRange'); mr.inputs[1].default_value=-.25; mr.inputs[2].default_value=1.25; ma=T.nodes.new('ShaderNodeMath'); ma.operation='MULTIPLY_ADD'; ma.inputs[1].default_value=.55
for a,b in ((tc.outputs['Object'],sx.inputs[0]),(sx.outputs[0],ab.inputs[0]),(sx.outputs[1],mr.inputs[0]),(ab.outputs[0],ma.inputs[0]),(mr.outputs[0],ma.inputs[2]),(ma.outputs[0],u.inputs[2]),(u.outputs[0],e.inputs[0])): T.links.new(a,b)
vertices=[v.co.copy() for v in list(m.vertices)[::7]]
for vista in PEDIDAS:
    gz,gx,gy,lente=VISTAS[vista]; R=lambda a,e:Matrix.Rotation(math.radians(a),4,e); giro=R(gz,'Z')@R(gx,'X')@R(gy,'Y')@Matrix.Translation((0,1.02,0)); llave.matrix_world=giro; funda.matrix_world=giro
    # la camara se aleja y se centra hasta que la silueta ocupa casi todo el cuadro
    cam.lens=lente; pts=[giro@v for v in vertices]; f=lente/cam.sensor_width; x0=y0=0; z=12
    for _ in range(12):
        us=[(p.x-x0)*f/(z-p.z) for p in pts]; vs=[(p.y-y0)*f/(z-p.z) for p in pts]; x0+=(min(us)+max(us))/2*z/f; y0+=(min(vs)+max(vs))/2*z/f; z*=max(max(us)-min(us),max(vs)-min(vs))/.90
    c.location=(x0,y0,z)
    def foto(nombre,mat_,muestras,crudo):
        llave.data.materials[0]=mat_; funda.hide_render=crudo; sc.cycles.samples=muestras; sc.cycles.use_denoising=not crudo; sc.view_settings.view_transform='Raw' if crudo else 'Standard'; sc.render.image_settings.color_depth='16' if crudo else '8'
        sc.render.filepath=f'{OUT}/{vista}_{nombre}.png'; bpy.ops.render.render(write_still=True)
    foto('cruda',mat,MUESTRAS,False); foto('normal',mn,12,True); foto('datos',md,12,True); print('VISTA',vista,'camara a %.1f'%z)
llave.data.materials[0]=mat; funda.hide_render=False; bpy.ops.wm.save_as_mainfile(filepath=f'{OUT}/llave.blend')
