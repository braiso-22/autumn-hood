# Genera las rocas: blender -b --python fuentes/rocas/rocas.py -- carpeta_de_salida
# Cada roca son uno o varios bloques: una bola a la que se le cortan caras planas y se le redondean los cantos
import bpy, bmesh, math, random, sys
from mathutils import Vector, noise
OUT=sys.argv[sys.argv.index('--')+1]
def hexc(h): return Vector([((int(h[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4)])
CLARA,OSCURA,MUSGO=hexc('B3A27C'),hexc('5E5640'),hexc('6E8F3C') # calidas: la luna ya las enfria
def bloque(az,centro,tam,cortes=13):
    b=bmesh.new(); bmesh.ops.create_icosphere(b,subdivisions=5,radius=1); planos=[]
    for i in range(cortes): # direcciones repartidas, mas cortes de lado que por arriba
        z=1-2*(i+.5)/cortes; g=i*2.39996+az.uniform(-.5,.5); q=math.sqrt(1-z*z); planos.append((Vector((q*math.cos(g),q*math.sin(g),z+az.uniform(-.15,.15))).normalized(),az.uniform(.58,.84)))
    for v in b.verts:
        for n,d in planos:
            k=v.co.dot(n)-d
            if k>0: v.co-=n*k
    for _ in range(1): bmesh.ops.smooth_vert(b,verts=b.verts,factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True) # cantos romos
    o=Vector((az.uniform(0,50),az.uniform(0,50),0))
    for v in b.verts:
        v.co*=1+.045*noise.noise(v.co*1.6+o)+.018*noise.noise(v.co*5+o); v.co=Vector((v.co.x*tam[0],v.co.y*tam[1],v.co.z*tam[2]))+Vector(centro)
    me=bpy.data.meshes.new('b'); b.to_mesh(me); b.free(); return me
def roca(nombre,semilla,bloques,tris):
    bpy.ops.wm.read_factory_settings(use_empty=True); az=random.Random(semilla); obs=[]
    for c,t in bloques: ob=bpy.data.objects.new('roca',bloque(az,c,t)); bpy.context.collection.objects.link(ob); obs.append(ob)
    for o in obs: # cada bloque se aligera por separado
        m=o.modifiers.new('d','DECIMATE'); m.ratio=tris/len(obs)/(len(o.data.polygons)); bpy.context.view_layer.objects.active=o; o.select_set(True); bpy.ops.object.modifier_apply(modifier='d')
    if len(obs)>1: bpy.ops.object.join()
    ob=bpy.context.view_layer.objects.active; ob.name='roca'; me=ob.data; b=bmesh.new(); b.from_mesh(me)
    bmesh.ops.delete(b,geom=[f for f in b.faces if all(v.co.z<-.12 for v in f.verts)],context='FACES'); b.to_mesh(me); b.free() # lo enterrado sobra
    alto=max(v.co.z for v in me.vertices); me.polygons.foreach_set('use_smooth',[True]*len(me.polygons)); me.set_sharp_from_angle(angle=math.radians(38)) if hasattr(me,'set_sharp_from_angle') else None
    ca=me.color_attributes.new('Col','FLOAT_COLOR','POINT'); o=Vector((semilla,0,0))
    for v in me.vertices:
        k=max(0,min(1,.35+.45*v.co.z/alto+.35*noise.noise(v.co*1.3+o)+.2*v.normal.z)); c=OSCURA*(1-k)+CLARA*k; g=v.normal.z+.55*noise.noise(v.co*1.9+o*2)+.25*noise.noise(v.co*6); g=max(0,min(1,(g-.62)/.16)); c=c*(1-g)+MUSGO*(.75+.5*k)*g; ca.data[v.index].color=(c.x,c.y,c.z,1)
    me.color_attributes.active_color=ca; m=bpy.data.materials.new('piedra'); m.use_nodes=True; nt=m.node_tree; p=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED'); at=nt.nodes.new('ShaderNodeVertexColor'); at.layer_name='Col'; nt.links.new(at.outputs[0],p.inputs['Base Color']); me.materials.clear(); me.materials.append(m)
    b=bmesh.new(); b.from_mesh(me); h=bmesh.ops.convex_hull(b,input=b.verts); bmesh.ops.delete(b,geom=list({g for g in h['geom_interior']+h['geom_unused'] if isinstance(g,bmesh.types.BMVert)}),context='VERTS')
    cm=bpy.data.meshes.new('choque'); b.to_mesh(cm); b.free(); co=bpy.data.objects.new('choque-convcolonly',cm); bpy.context.collection.objects.link(co); m=co.modifiers.new('d','DECIMATE'); m.ratio=min(1,120/len(cm.polygons)); bpy.context.view_layer.objects.active=co; bpy.ops.object.select_all(action='DESELECT'); co.select_set(True); bpy.ops.object.modifier_apply(modifier='d')
    r=max(math.hypot(v.co.x,v.co.y) for v in me.vertices); bpy.ops.export_scene.gltf(filepath=f'{OUT}/{nombre}.glb',export_format='GLB',export_vertex_color='ACTIVE',export_normals=True,export_yup=True); print(f'ROCA {nombre} triangulos {sum(len(p.vertices)-2 for p in me.polygons)} alto {alto:.2f} radio {r:.2f}')
roca('roca_a',3,[((0,0,.52),(.95,.80,.92))],1100)
roca('roca_b',11,[((0,0,.38),(1.12,.78,.72)),((.72,.35,.12),(.48,.42,.42))],1300)
roca('roca_c',19,[((0,0,.62),(.72,.68,1.02)),((-.62,.2,.22),(.52,.5,.55))],1300)
roca('penasco_a',27,[((0,0,1.9),(1.75,1.5,3.1)),((1.35,.5,.9),(1.15,1.05,1.75)),((-1.2,-.5,.5),(1.0,.9,1.15))],4200)
roca('penasco_b',35,[((0,0,1.5),(2.1,1.6,2.5)),((-1.0,.25,2.2),(1.05,1.0,2.5)),((1.5,-.6,.45),(1.0,.85,1.0))],4200)
# riscos anchos para la muralla que cierra el bosque: la cara buena mira hacia -Y (en Godot, +Z)
roca('risco_a',43,[((0,0,2.3),(3.1,2.3,4.7)),((2.7,.2,1.6),(2.2,2.0,3.3)),((-2.7,.1,1.3),(2.2,2.0,2.7)),((.9,-1.7,.6),(1.6,1.3,1.6))],5000)
roca('risco_b',52,[((-1.2,.1,2.2),(2.5,2.2,4.2)),((1.7,0,2.7),(2.3,2.2,5.0)),((3.6,-.2,1.0),(1.7,1.6,2.2)),((-3.3,-.5,.8),(1.7,1.5,2.0))],5000)
