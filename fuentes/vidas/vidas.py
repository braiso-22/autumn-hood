# Modela la hoja del personaje y la castaña del gigante, y saca sus tomas: blender -b --factory-startup -P fuentes/vidas/vidas.py -- lado muestras carpeta_de_salida
# Deja hoja_ y castana_ cruda, _normal y _datos, como fuentes/farolillo/imagen.py. Despues, acabado.py las convierte en dibujo. Las del juego salen a 1024 con 64 muestras
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','encapuchado'))
from nucleo import *
import nucleo, bmesh
V=Vector; LADO,MUESTRAS=int(sys.argv[-3]),int(sys.argv[-2])
def lin(h): return V(nucleo.lin(h))
def mezcla(a,b,t): return a*(1-t)+b*t

DORADA,NARANJA,TOSTADA,NERVIO=[lin(h) for h in ('F6C552','E27A22','B5401A','A6521C')]
# media hoja de arce, de la punta de arriba al rabillo; la otra media es igual, algo mas pequena
MEDIA=[(0,1.04),(.12,.74),(.25,.77),(.23,.46),(.46,.62),(.56,.51),(.93,.55),(.73,.29),(.83,.14),(.52,.02),(.70,-.18),(.45,-.27),(.42,-.44),(.15,-.37),(0,-.34)]
NERVIOS=[(0,1.04),(.93,.55),(-.88,.52),(.70,-.18),(-.66,-.17)]
def hoja(): # en abanico desde el centro: abombada, con los nervios hundidos y las puntas echadas hacia atras
    borde=[V((x,z)) for x,z in MEDIA]+[V((-x*.95,z*(.95 if z<.9 else 1))) for x,z in MEDIA[-2:0:-1]]; v,f,c=[],[],[]; paso=16; m=36; n=len(borde)*paso; base=V((0,-.30))
    for j in range(m+1):
        s=j/m
        for i in range(n):
            q=borde[i//paso].lerp(borde[(i//paso+1)%len(borde)],(i%paso)/paso); p=q*s; lejos=p.length
            hondo=min(((p-base)-(V(k)-base)*min(max((p-base).dot(V(k)-base)/(V(k)-base).length_squared,0),1)).length for k in NERVIOS); nervio=1-ss(.012,.045,hondo)
            v.append(V((p.x,-.10*(1-s**6)+.035*nervio+.16*lejos**2,p.y))); col=mezcla(mezcla(DORADA,NARANJA,ss(.38,.72,lejos)),TOSTADA,.8*ss(.68,1.05,lejos)); c.append(np.array(mezcla(col,NERVIO,.75*nervio)))
    for j in range(m):
        for i in range(n): f.append((j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i))
    def junta(w,g,k): o=len(v); v.extend(w); f.extend([tuple(o+a for a in q) for q in g]); c.extend(k)
    pts=[V((.10*(t/12)**2,.02+.05*t/12,-.30-.42*t/12)) for t in range(13)]; w,g,_=loft(pts,[.045+.012*(t/12)**3 for t in range(13)],[.045+.012*(t/12)**3 for t in range(13)],seg=16); junta(w,g,[np.array(NERVIO)]*len(w))
    PARTS['hoja']=dict(v=v,f=f,c=c); return Matrix.Rotation(math.radians(9),4,'Y')@Matrix.Rotation(math.radians(6),4,'X')

CASTANA,OSCURA,BASE,PELUSA=[lin(h) for h in ('8F3F1C','5B2412','E8C48F','D9B27C')]
def castana(): # ancha y panzuda, con la base clara y una puntita con pelusa. Las vetas van de la punta a la base
    n,m=200,120; v,f,c=[],[],[]
    for j in range(m+1):
        e=math.pi*j/m # 0 es la punta
        for i in range(n):
            a=2*math.pi*i/n; d=V((math.sin(a)*math.sin(e),-math.cos(a)*math.sin(e),math.cos(e)))
            punta=.13*math.exp(-(e/.15)**2)+.05*math.exp(-(e/.60)**2); q=V((d.x*.60,d.y*.44,d.z*(.44 if d.z>0 else .37)+punta)); q.x*=1+.05*d.x; v.append(q)
            veta=noise.noise(V((math.sin(a)*7,math.cos(a)*7,e*.5))); borde=2.10+.07*math.cos(a*2)+.035*noise.noise(V((math.sin(a)*4,math.cos(a)*4,2)))
            col=mezcla(CASTANA,OSCURA,min(max(.38+.75*veta,0),1)); col=mezcla(col,BASE*(1+.10*noise.noise(q*22)),ss(borde-.015,borde+.015,e)); c.append(np.array(mezcla(PELUSA,col,ss(.08,.18,e+.05*veta))))
    for j in range(m):
        for i in range(n): f.append((j*n+i,(j+1)*n+i,(j+1)*n+(i+1)%n,j*n+(i+1)%n))
    PARTS['castana']=dict(v=v,f=f,c=c); return Matrix.Rotation(math.radians(7),4,'Y')@Matrix.Rotation(math.radians(-20),4,'X')

sc=bpy.context.scene; col=sc.collection
def crudo():
    m=bpy.data.materials.new('c'); m.use_nodes=True; N=m.node_tree; q=next(n for n in N.nodes if n.type=='BSDF_PRINCIPLED'); a=N.nodes.new('ShaderNodeVertexColor'); a.layer_name='Col'; N.links.new(a.outputs[0],q.inputs['Base Color']); q.inputs['Roughness'].default_value=.30; return m
def dato(cual):
    m=bpy.data.materials.new(cual); m.use_nodes=True; N=m.node_tree; N.nodes.clear(); e=N.nodes.new('ShaderNodeEmission'); s=N.nodes.new('ShaderNodeOutputMaterial'); g=N.nodes.new('ShaderNodeNewGeometry')
    if cual=='normal': v=N.nodes.new('ShaderNodeVectorMath'); v.operation='MULTIPLY_ADD'; v.inputs[1].default_value=v.inputs[2].default_value=(.5,)*3; N.links.new(g.outputs['Normal'],v.inputs[0]); N.links.new(v.outputs[0],e.inputs[0])
    else:
        z=N.nodes.new('ShaderNodeSeparateXYZ'); r=N.nodes.new('ShaderNodeMapRange'); r.inputs[1].default_value=.8; r.inputs[2].default_value=-.8; u=N.nodes.new('ShaderNodeCombineXYZ'); q=N.nodes.new('ShaderNodeAmbientOcclusion'); q.samples=6; q.inputs['Distance'].default_value=.05
        N.links.new(g.outputs['Position'],z.inputs[0]); N.links.new(z.outputs[1],r.inputs[0]); N.links.new(r.outputs[0],u.inputs[0]); N.links.new(q.outputs['AO'],u.inputs[1]); N.links.new(u.outputs[0],e.inputs[0])
    N.links.new(e.outputs[0],s.inputs[0]); return m
def panel(p,e,c,x,y): l=bpy.data.lights.new('l','AREA'); l.shape='RECTANGLE'; l.size=x; l.size_y=y; l.energy=e; l.color=c; q=bpy.data.objects.new('l',l); q.location=p; q.rotation_euler=(-V(p)).to_track_quat('-Z','Y').to_euler(); col.objects.link(q)
panel((-1.6,-2.2,2.2),95,(1,.92,.78),.9,.9); panel((2.1,-.2,.3),26,(.45,.66,1),.4,2.2); panel((-.6,-1.5,-2.1),12,(1,.72,.45),1.5,.5)
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; bg=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND'); bg.inputs[0].default_value=(*lin('B99E80'),1); bg.inputs[1].default_value=.55
cam=bpy.data.cameras.new('c'); cam.type='ORTHO'; c=bpy.data.objects.new('c',cam); col.objects.link(c); sc.camera=c; c.rotation_euler=(math.pi/2,0,0)
sc.render.engine='CYCLES'; sc.render.film_transparent=True; sc.render.resolution_x=sc.render.resolution_y=LADO; sc.render.image_settings.file_format='PNG'; sc.render.image_settings.color_mode='RGBA'
CRUDO,DATOS=crudo(),{k:dato(k) for k in ('normal','datos')}
for nombre,hace in (('hoja',hoja),('castana',castana)):
    giro=hace(); P=PARTS[nombre]; me=bpy.data.meshes.new(nombre); me.from_pydata(P['v'],[],P['f']); ca=me.color_attributes.new('Col','FLOAT_COLOR','POINT'); ca.data.foreach_set('color',np.c_[np.clip(np.array(P['c']),0,1),np.ones(len(P['v']))].astype('f').ravel())
    b=bmesh.new(); b.from_mesh(me); bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-5); bmesh.ops.recalc_face_normals(b,faces=b.faces[:]); b.to_mesh(me); b.free(); me.polygons.foreach_set('use_smooth',[True]*len(me.polygons)); o=bpy.data.objects.new(nombre,me); o.matrix_world=giro; col.objects.link(o)
    pts=[giro@q.co for q in me.vertices]; a,z=[(min(p[k] for p in pts),max(p[k] for p in pts)) for k in (0,2)]; c.location=((a[0]+a[1])/2,-4,(z[0]+z[1])/2); cam.ortho_scale=max(a[1]-a[0],z[1]-z[0])/.88
    for n,m,cuantas in (('cruda',CRUDO,MUESTRAS),('normal',DATOS['normal'],12),('datos',DATOS['datos'],12)):
        es=n!='cruda'; me.materials.clear(); me.materials.append(m); sc.cycles.samples=cuantas; sc.cycles.use_denoising=not es; sc.view_settings.view_transform='Raw' if es else 'Standard'; sc.render.image_settings.color_depth='16' if es else '8'; sc.render.filepath=f'{OUT}/{nombre}_{n}.png'; bpy.ops.render.render(write_still=True)
    col.objects.unlink(o)
