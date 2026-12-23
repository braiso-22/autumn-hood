import bpy,sys,math
from mathutils import Vector
OUT=sys.argv[-2]; VIEWS=sys.argv[-1].split(',')
def hexc(h): return [x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in (int(h[i:i+2],16)/255 for i in (0,2,4))]
# ---------- render de revision
sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=32; sc.cycles.use_denoising=True
try:
    pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='METAL'; pr.get_devices(); [setattr(d,'use',d.type=='METAL') for d in pr.devices]; sc.cycles.device='GPU'
except Exception as e: print('CPU',e)
sc.view_settings.view_transform='Standard'
g=bpy.data.meshes.new('g'); g.from_pydata([(-60,-60,0),(60,-60,0),(60,60,0),(-60,60,0)],[],[(0,1,2,3)]); go=bpy.data.objects.new('g',g); bpy.context.collection.objects.link(go)
gm=bpy.data.materials.new('g'); gm.diffuse_color=(1,1,1,1); 
if not gm.node_tree: gm.use_nodes=True
next(n for n in gm.node_tree.nodes if n.type=='BSDF_PRINCIPLED').inputs['Base Color'].default_value=(*hexc('9CCB6B'),1); g.materials.append(gm)
w=bpy.data.worlds.new('w'); sc.world=w
if not w.node_tree: w.use_nodes=True
next(n for n in w.node_tree.nodes if n.type=='BACKGROUND').inputs[0].default_value=(*hexc('BFE3F5'),1); next(n for n in w.node_tree.nodes if n.type=='BACKGROUND').inputs[1].default_value=.75
su=bpy.data.lights.new('s','SUN'); su.energy=3.2; su.angle=.06; su.color=(1,.93,.82); so=bpy.data.objects.new('s',su); so.rotation_euler=(math.radians(48),0,math.radians(-38)); bpy.context.collection.objects.link(so)
cam=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',cam); bpy.context.collection.objects.link(co); sc.camera=co; sc.render.resolution_x,sc.render.resolution_y=960,720
CAMS=dict(frente=((4.6,-9.6,4.6),(-.55,0,1.75),45),cerca=((1.3,-5.2,1.9),(.1,-1.6,1.45),40),atras=((7.5,6.5,5.2),(-.2,0,1.6),45))
for v in VIEWS:
    p,t,l=CAMS[v]; co.location=p; co.rotation_euler=(Vector(t)-Vector(p)).to_track_quat('-Z','Y').to_euler(); cam.lens=l; sc.render.filepath=f'{OUT}/{v}.png'; bpy.ops.render.render(write_still=True)
