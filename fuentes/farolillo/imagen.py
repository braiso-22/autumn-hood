# Saca las tomas del farolillo vacio para su imagen: blender -b --factory-startup -P fuentes/farolillo/imagen.py -- lado muestras carpeta_de_salida
# Deja farolillo_cruda, _normal y _datos, como fuentes/llave/llave.py. Despues, acabado.py las convierte en dibujo.
# La del juego sale a 1800 con 96 muestras, reducida a 1280. Del cristal se dibuja la cara de detras, para que se vea que dentro no hay nada
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forma import *
import bmesh
LADO,MUESTRAS=int(sys.argv[-3]),int(sys.argv[-2]); farolillo(3)
sc=bpy.context.scene; col=sc.collection; giro=Matrix.Rotation(math.radians(-9),4,'Y')@Matrix.Rotation(math.radians(17),4,'X')@Matrix.Rotation(math.radians(24),4,'Z')@Matrix.Translation((0,0,-.23)); OB={}
for n,P in PARTS.items():
    me=bpy.data.meshes.new(n); me.from_pydata(P['v'],[],P['f']); me.update(); b=bmesh.new(); b.from_mesh(me); bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-5); bmesh.ops.recalc_face_normals(b,faces=b.faces[:])
    if n=='vidrio': bmesh.ops.delete(b,geom=[f for f in b.faces if (giro.to_3x3()@f.normal).y<0],context='FACES'); bmesh.ops.reverse_faces(b,faces=b.faces[:])
    b.to_mesh(me); b.free()
    me.polygons.foreach_set('use_smooth',[True]*len(me.polygons)); o=bpy.data.objects.new(n,me); o.matrix_world=giro; col.objects.link(o); OB[n]=o
def material(n):
    m=bpy.data.materials.new(n); m.use_nodes=True; return m,m.node_tree,next(q for q in m.node_tree.nodes if q.type=='BSDF_PRINCIPLED')
CRUDO={}
for n,(c,met,rug) in dict(metal=('6E6662',.55,.42),laton=('D9A13F',.8,.30),vidrio=('A9C4C4',0,.35),mecha=('2A1C16',0,.9),madera=('9A6238',0,.6)).items():
    m,nt,b=material(n); b.inputs['Base Color'].default_value=(*lin(c),1); b.inputs['Metallic'].default_value=met; b.inputs['Roughness'].default_value=rug; CRUDO[n]=m
def dato(n,cual):
    m=bpy.data.materials.new(n); m.use_nodes=True; T=m.node_tree; T.nodes.clear(); e=T.nodes.new('ShaderNodeEmission'); T.nodes.new('ShaderNodeOutputMaterial'); g=T.nodes.new('ShaderNodeNewGeometry')
    if cual=='normal': v=T.nodes.new('ShaderNodeVectorMath'); v.operation='MULTIPLY_ADD'; v.inputs[1].default_value=v.inputs[2].default_value=(.5,)*3; T.links.new(g.outputs['Normal'],v.inputs[0]); T.links.new(v.outputs[0],e.inputs[0])
    else:
        z=T.nodes.new('ShaderNodeSeparateXYZ'); r=T.nodes.new('ShaderNodeMapRange'); r.inputs[1].default_value=.4; r.inputs[2].default_value=-.4; u=T.nodes.new('ShaderNodeCombineXYZ'); q=T.nodes.new('ShaderNodeAmbientOcclusion'); q.samples=6; q.inputs['Distance'].default_value=.035
        T.links.new(g.outputs['Position'],z.inputs[0]); T.links.new(z.outputs[1],r.inputs[0]); T.links.new(r.outputs[0],u.inputs[0]); T.links.new(q.outputs['AO'],u.inputs[1]); T.links.new(u.outputs[0],e.inputs[0])
    T.links.new(e.outputs[0],next(q for q in T.nodes if q.type=='OUTPUT_MATERIAL').inputs[0])
    return m
def panel(p,e,c,x,y): l=bpy.data.lights.new('l','AREA'); l.shape='RECTANGLE'; l.size=x; l.size_y=y; l.energy=e; l.color=c; q=bpy.data.objects.new('l',l); q.location=p; q.rotation_euler=(-V(p)).to_track_quat('-Z','Y').to_euler(); col.objects.link(q)
panel((-.9,-1.2,1.1),22,(1,.90,.74),.8,.8); panel((1.2,-.1,.2),14,(.45,.66,1),.25,1.5); panel((-.4,-.8,-1.2),5,(1,.72,.45),1,.3)
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; bg=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND'); bg.inputs[0].default_value=(*lin('B99E80'),1); bg.inputs[1].default_value=.55
cam=bpy.data.cameras.new('c'); cam.type='ORTHO'; c=bpy.data.objects.new('c',cam); col.objects.link(c); sc.camera=c; pts=[giro@v.co for o in OB.values() for v in o.data.vertices]; a,b=[(min(p[k] for p in pts),max(p[k] for p in pts)) for k in (0,2)]
c.location=((a[0]+a[1])/2,-3,(b[0]+b[1])/2); c.rotation_euler=(math.pi/2,0,0); cam.ortho_scale=max(a[1]-a[0],b[1]-b[0])/.88
sc.render.engine='CYCLES'; sc.cycles.transparent_max_bounces=16; sc.render.film_transparent=True; sc.render.resolution_x=sc.render.resolution_y=LADO; sc.render.image_settings.file_format='PNG'; sc.render.image_settings.color_mode='RGBA'
def foto(nombre,mats,muestras,crudo):
    for n,o in OB.items(): o.data.materials.clear(); o.data.materials.append(mats[n])
    sc.cycles.samples=muestras; sc.cycles.use_denoising=not crudo; sc.view_settings.view_transform='Raw' if crudo else 'Standard'; sc.render.image_settings.color_depth='16' if crudo else '8'; sc.render.filepath=f'{OUT}/farolillo_{nombre}.png'; bpy.ops.render.render(write_still=True)
foto('cruda',CRUDO,MUESTRAS,False)
for q in ('normal','datos'): A=dato(q,q); foto(q,{n:A for n in OB},12,True)
