# utilidades comunes: piezas, tubos, esferas, exportacion
import bpy, math, random, sys
import numpy as np
from mathutils import Vector, Matrix, noise
random.seed(7); OUT=sys.argv[-1]
bpy.ops.wm.read_factory_settings(use_empty=True)
def srgb(h): return np.array([int(h[i:i+2],16)/255 for i in (0,2,4)])
def lin(h): c=srgb(h); return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
def ss(a,b,x): t=min(max((x-a)/(b-a),0),1); return t*t*(3-2*t)
PARTS={}
ACTUAL=['torso']
def grupo(n): ACTUAL[0]=n # a que prenda pertenece lo que se anade: decide que huesos lo mueven (esqueleto.py)
def add(name,v,f,col,uv=None,osc=None,grad=0.):
    """col: color o lista por vertice; uv: por vertice, en metros para las telas"""
    P=PARTS.setdefault(name,dict(v=[],f=[],c=[],uv=[],g=[])); o=len(P['v']); z=[p[2] for p in v]; a,b=min(z),max(z)
    for i,p in enumerate(v):
        c=col[i] if isinstance(col,list) else col
        P['v'].append(tuple(p)); P['c'].append(c*(1-grad+1.3*grad*(p[2]-a)/max(b-a,1e-6))*(osc[i] if osc else 1)); P['uv'].append(uv[i] if uv else (p[0]+p[1],p[2]))
    P['f']+=[[o+k for k in q] for q in f]; P['g']+=[ACTUAL[0]]*len(v)
def loft(pts,ra,rb,ref=(1,0,0),seg=28,cerrado=False,radio=None):
    v,f,uv=[],[],[]; n=len(pts); s=0; W=seg+1; m=n+1 if cerrado else n
    for q in range(m):
        i=q%n; p=pts[i]; A,B=(pts[i-1],pts[(i+1)%n]) if cerrado else (pts[max(i-1,0)],pts[min(i+1,n-1)])
        d=(Vector(B)-Vector(A)).normalized(); r=Vector(ref(i) if callable(ref) else ref); u=(r-d*d.dot(r)).normalized(); w=d.cross(u); s+=(Vector(p)-Vector(pts[i-1])).length if q else 0
        for k in range(W): t=2*math.pi*(k%seg)/seg; h=radio(i,t) if radio else 1; v.append(Vector(p)+u*(ra[i]*h*math.cos(t))+w*(rb[i]*h*math.sin(t))); uv.append((2*math.pi*k/seg*(ra[i]+rb[i])/2,s))
    for i in range(m-1):
        for k in range(seg): f.append((i*W+k,i*W+k+1,(i+1)*W+k+1,(i+1)*W+k))
    if not cerrado: f.append(tuple(range(seg))[::-1]); f.append(tuple(range((n-1)*W,(n-1)*W+seg)))
    return v,f,uv
def esfera(c,r,M=None,nu=48,nv=30,shape=None):
    v,f,uv=[],[],[]
    for j in range(nv+1):
        e=-math.pi/2+math.pi*j/nv
        for i in range(nu+1):
            a=-math.pi+2*math.pi*i/nu; d=Vector((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e)))
            q=Vector((d.x*r[0],d.y*r[1],d.z*r[2])); q=shape(q,d) if shape else q; v.append(Vector(c)+(M@q if M else q)); uv.append((i/nu,j/nv))
    for j in range(nv):
        for i in range(nu): a=j*(nu+1)+i; f.append((a,a+1,a+nu+2,a+nu+1))
    return v,f,uv
def dirh(az,el): return Vector((math.sin(az)*math.cos(el),-math.cos(az)*math.cos(el),math.sin(el)))
def exporta(nombre,TEX={},rig=None,peso=None):
    tris=0
    for name,P in PARTS.items():
        me=bpy.data.meshes.new(name); me.from_pydata(P['v'],[],P['f']); me.update(); n=len(P['v'])
        ca=me.color_attributes.new('Col','FLOAT_COLOR','POINT'); ca.data.foreach_set('color',np.c_[np.clip(np.array(P['c']),0,1),np.ones(n)].astype('f').ravel()); me.color_attributes.active_color=ca
        ul=me.uv_layers.new(name='UV'); vi=np.zeros(len(me.loops),int); me.loops.foreach_get('vertex_index',vi); ul.data.foreach_set('uv',np.array(P['uv'],'f')[vi].ravel())
        key=[tuple(round(c,5) for c in p) for p in P['v']]; acc={}
        for pl in me.polygons:
            a=pl.normal*pl.area
            for k in {key[i] for i in pl.vertices}: acc[k]=acc.get(k,Vector())+a
        me.polygons.foreach_set('use_smooth',[True]*len(me.polygons)); me.normals_split_custom_set_from_vertices([(acc.get(k,Vector((0,0,1))).normalized() or Vector((0,0,1)))[:] for k in key])
        ob=bpy.data.objects.new(name,me); bpy.context.collection.objects.link(ob); m=bpy.data.materials.new(name)
        if not m.node_tree: m.use_nodes=True
        if name in TEX:
            a=TEX[name]; h,w,_=a.shape; im=bpy.data.images.new(name,w,h); im.pixels.foreach_set(np.dstack([a,np.ones((h,w))]).astype('f').ravel()); im.pack()
            nt=m.node_tree; b=next(q for q in nt.nodes if q.type=='BSDF_PRINCIPLED'); t=nt.nodes.new('ShaderNodeTexImage'); t.image=im; nt.links.new(t.outputs[0],b.inputs['Base Color'])
        if rig:
            ob.parent=rig; G={b.name:ob.vertex_groups.new(name=b.name) for b in rig.data.bones}
            for i,(p,g) in enumerate(zip(P['v'],P['g'])):
                for b,x in peso(name,g,p).items():
                    if x>.001: G[b].add([i],x,'REPLACE')
            ob.modifiers.new('esqueleto','ARMATURE').object=rig
        me.materials.append(m); me.calc_loop_triangles(); tris+=len(me.loop_triangles); print('PIEZA',name,len(me.loop_triangles))
    print('TRIANGULOS',tris); bpy.ops.export_scene.gltf(filepath=OUT+'/'+nombre+'.glb',export_format='GLB',export_vertex_color='ACTIVE',export_yup=True,**({'export_animation_mode':'NLA_TRACKS'} if rig else {})); bpy.ops.wm.save_as_mainfile(filepath=OUT+'/'+nombre+'.blend')
