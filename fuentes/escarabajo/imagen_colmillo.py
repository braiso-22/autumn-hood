# Saca las tomas del colmillo roto para su imagen: blender -b --factory-startup -P fuentes/escarabajo/imagen_colmillo.py -- lado muestras carpeta_de_salida
# Deja colmillo_cruda, _normal y _datos, como fuentes/farolillo/imagen.py. Despues, acabado_colmillo.py las convierte en dibujo.
# La del juego sale a 1800 con 64 muestras, reducida a 1280
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from colmillo import *
import bmesh
LADO,MUESTRAS=int(sys.argv[-3]),int(sys.argv[-2]); colmillo(True,4); D=PARTS['colmillo']; T=6 # a esta escala mide como el farolillo
giro=Matrix.Rotation(math.radians(-38),4,'Y')@Matrix.Rotation(math.radians(-38),4,'Z')@Matrix.Rotation(math.radians(-90),4,'Z')@Matrix.Scale(T,4)@Matrix.Translation((0,.06,.01)); sc=bpy.context.scene; col=sc.collection
me=bpy.data.meshes.new('colmillo'); me.from_pydata(D['v'],[],D['f']); ca=me.color_attributes.new('Col','FLOAT_COLOR','POINT'); ca.data.foreach_set('color',np.c_[np.clip(np.array(D['c']),0,1),np.ones(len(D['v']))].astype('f').ravel())
b=bmesh.new(); b.from_mesh(me); bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-6); bmesh.ops.recalc_face_normals(b,faces=b.faces[:]); b.to_mesh(me); b.free(); me.polygons.foreach_set('use_smooth',[True]*len(me.polygons)); o=bpy.data.objects.new('colmillo',me); o.matrix_world=giro; col.objects.link(o)
def crudo():
    m=bpy.data.materials.new('c'); m.use_nodes=True; N=m.node_tree; q=next(n for n in N.nodes if n.type=='BSDF_PRINCIPLED'); a=N.nodes.new('ShaderNodeVertexColor'); a.layer_name='Col'; N.links.new(a.outputs[0],q.inputs['Base Color']); q.inputs['Roughness'].default_value=.36; return m
def dato(cual):
    m=bpy.data.materials.new(cual); m.use_nodes=True; N=m.node_tree; N.nodes.clear(); e=N.nodes.new('ShaderNodeEmission'); s=N.nodes.new('ShaderNodeOutputMaterial'); g=N.nodes.new('ShaderNodeNewGeometry')
    if cual=='normal': v=N.nodes.new('ShaderNodeVectorMath'); v.operation='MULTIPLY_ADD'; v.inputs[1].default_value=v.inputs[2].default_value=(.5,)*3; N.links.new(g.outputs['Normal'],v.inputs[0]); N.links.new(v.outputs[0],e.inputs[0])
    else:
        z=N.nodes.new('ShaderNodeSeparateXYZ'); r=N.nodes.new('ShaderNodeMapRange'); r.inputs[1].default_value=.8; r.inputs[2].default_value=-.8; u=N.nodes.new('ShaderNodeCombineXYZ'); q=N.nodes.new('ShaderNodeAmbientOcclusion'); q.samples=6; q.inputs['Distance'].default_value=.05
        N.links.new(g.outputs['Position'],z.inputs[0]); N.links.new(z.outputs[1],r.inputs[0]); N.links.new(r.outputs[0],u.inputs[0]); N.links.new(q.outputs['AO'],u.inputs[1]); N.links.new(u.outputs[0],e.inputs[0])
    N.links.new(e.outputs[0],s.inputs[0]); return m
def panel(p,e,c,x,y): l=bpy.data.lights.new('l','AREA'); l.shape='RECTANGLE'; l.size=x; l.size_y=y; l.energy=e; l.color=c; q=bpy.data.objects.new('l',l); q.location=p; q.rotation_euler=(-V(p)).to_track_quat('-Z','Y').to_euler(); col.objects.link(q)
panel((-1.4,-1.9,1.8),46,(1,.90,.74),1.2,1.2); panel((1.9,-.2,.3),22,(.45,.66,1),.4,2.2); panel((-.6,-1.3,-1.9),8,(1,.72,.45),1.5,.5)
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; bg=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND'); bg.inputs[0].default_value=(*lin('B99E80'),1); bg.inputs[1].default_value=.5
cam=bpy.data.cameras.new('c'); cam.type='ORTHO'; c=bpy.data.objects.new('c',cam); col.objects.link(c); sc.camera=c; pts=[giro@v.co for v in o.data.vertices]; a,b=[(min(p[k] for p in pts),max(p[k] for p in pts)) for k in (0,2)]
c.location=((a[0]+a[1])/2,-4,(b[0]+b[1])/2); c.rotation_euler=(math.pi/2,0,0); cam.ortho_scale=max(a[1]-a[0],b[1]-b[0])/.88
sc.render.engine='CYCLES'; sc.render.film_transparent=True; sc.render.resolution_x=sc.render.resolution_y=LADO; sc.render.image_settings.file_format='PNG'; sc.render.image_settings.color_mode='RGBA'
for n,m,cuantas in (('cruda',crudo(),MUESTRAS),('normal',dato('normal'),12),('datos',dato('datos'),12)):
    es=n!='cruda'; o.data.materials.clear(); o.data.materials.append(m); sc.cycles.samples=cuantas; sc.cycles.use_denoising=not es; sc.view_settings.view_transform='Raw' if es else 'Standard'; sc.render.image_settings.color_depth='16' if es else '8'; sc.render.filepath=f'{OUT}/colmillo_{n}.png'; bpy.ops.render.render(write_still=True)
