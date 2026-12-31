# Modela el trozo de ambar y saca sus tomas: blender -b --factory-startup -P fuentes/resina/ambar.py -- carpeta_de_salida lado muestras forma:vista:textura:dentro ...
# Por cada toma deja nombre_cruda, _normal y _datos, como fuentes/llave/llave.py, y _dentro, la silueta de lo atrapado vista a traves de la resina.
# Despues, acabado.py las convierte en dibujo. La del juego es redonda:colgada:pringosa:mascara a 1800 con 64 muestras, reducida a 1280.
import bpy, bmesh, sys, math, os
import numpy as np
from mathutils import Vector, Matrix
arg=sys.argv[sys.argv.index('--')+1:]; OUT,LADO,MUESTRAS=arg[0],int(arg[1]),int(arg[2]); TOMAS=[a.split(':') for a in arg[3:]]
RAIZ=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..')
def hexc(h): return [x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in (int(h[i:i+2],16)/255 for i in (0,2,4))]
def uni(v): v=np.asarray(v,float); return v/np.linalg.norm(v,axis=-1,keepdims=True)
def paso(x,a,b): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)

# ---------- formas: distancia desde el centro hasta la superficie en cada direccion. x a la derecha, y arriba, z hacia quien mira
def bultos(D,semilla,escala,n=7): # ondulacion suave
    az=np.random.default_rng(semilla); q=0
    for _ in range(n): q=q+np.sin(D@(uni(az.normal(size=3))*escala*az.uniform(.7,1.3))+az.uniform(0,6.28))
    return q/n**.5
def elipse(D,a,b,c): return 1/np.sqrt((D[:,0]/a)**2+(D[:,1]/b)**2+(D[:,2]/c)**2)
def junta(r,s,k): return -k*np.logaddexp(-r/k,-s/k) # el menor de los dos, con el canto redondeado
def corte(r,D,n,d,k=.03): # se rompe por un plano
    c=D@uni(n); return junta(r,np.where(c>.02,d/np.maximum(c,.02),50),k)
def concha(r,D,n,d,R,k=.018): # se le salta una lasca en forma de concha, con sus ondas
    C=uni(n)*(d+R); b=D@C; h=R*R-C@C+b*b; e=np.where((h>0)&(b>0),b-np.sqrt(np.maximum(h,0)),50); q=np.linalg.norm(D*e[:,None]-uni(n)*d,axis=1); return junta(r,e+.005*np.sin(q*26)*(e<49),k)
def bola(D,c,R): c=np.asarray(c,float); b=D@c; h=R*R-c@c+b*b; return np.where(h>0,b+np.sqrt(np.maximum(h,0)),0)
def canto(D): return elipse(D,1.0,1.18,.62)*(1+.035*bultos(D,3,2.2))
def gota(D):
    a=np.linspace(0,np.pi,4000); y=1.45*np.cos(a)-.05; x=.98*np.sin(a)*np.sin(a/2)**1.6/.72; ang=np.arctan2(x,y); i=np.argsort(ang); D2=D/[1,1,.72]; f=1/np.linalg.norm(D2,axis=1); D2=D2*f[:,None]
    t=np.arctan2(np.hypot(D2[:,0],D2[:,2]),D2[:,1]); return np.interp(t,ang[i],np.hypot(x,y)[i])*f*(1+.018*bultos(D,8,2.4))
def pepita(D):
    r=elipse(D,1.16,1.08,.76)*(1+.10*bultos(D,21,2.4)+.022*bultos(D,5,6))
    for n,d,R in (((.80,.50,.62),.80,1.0),((-.85,-.42,.60),.78,.9),((.30,-.95,.42),.84,1.1),((-.62,.80,.45),.86,.8),((.95,-.35,.30),.95,.7)): r=concha(r,D,n,d,R)
    return r
def fractura(D):
    r=elipse(D,1.2,1.25,.86)*(1+.03*bultos(D,4,2)); az=np.random.default_rng(12)
    for n,d in (((0,.05,1),.60),((.8,.35,.55),.80),((-.75,.5,.5),.82),((-.6,-.65,.5),.86),((.45,-.85,.45),.88),((.1,1,.25),1.0),((1,-.25,.05),.93),((-1,-.05,.05),.92),((.1,-1,-.1),1.02),((0,0,-1),.62),((.6,.7,-.4),.95),((-.6,.7,-.5),.95)): r=corte(r,D,n,d,.014)
    return r
def racimo(D):
    r=0
    for c,R in (((0,.10,0),.72),((.42,.42,.05),.50),((-.45,.36,.0),.46),((-.36,-.42,.08),.50),((.40,-.38,.05),.47),((.02,-.72,.0),.36),((.0,.72,-.05),.34)): b=bola(D,c,R); r=b if r is 0 else .045*np.logaddexp(r/.045,b/.045)
    return r*(1+.012*bultos(D,9,3))
def ventana(D): # rugoso por fuera y con la cara de delante pulida, por la que se mira
    r=elipse(D,1.10,1.22,.88)*(1+.07*bultos(D,33,2.4)+.028*bultos(D,34,7)+.014*bultos(D,35,17,9)); return corte(r,D,(.04,.06,1),.50,.022)
FORMAS=dict(canto=canto,gota=gota,pepita=pepita,fractura=fractura,racimo=racimo,ventana=ventana)

def costra(forma,P): # donde queda corteza: 1 si es todo costra. La ventana solo esta pulida en su corte; en las demas quedan parches hacia los bordes
    if forma=='ventana': return paso(-(P@uni((.04,.06,1))),-.485,-.455)
    return np.clip(.5+(np.hypot(P[:,0],P[:,1]*.95)-.98)*2.2+.38*bultos(P,15,2.6)+.12*bultos(P,16,9),0,1)

# ---------- la mezcla: un trozo roto a caras que por abajo se derrite en bultos, chorreones y goterones. Aqui cada pieza es una distancia (negativa dentro)
def une(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def esfera(P,c,R,aplasta=1): q=(P-np.asarray(c,float))*[1,1,1/aplasta]; return (np.linalg.norm(q,axis=1)-R)*min(aplasta,1)
def hilo(P,puntos,radios): # chorreon por una linea de puntos, con el grosor que toque en cada uno
    d=50
    for a,b,ra,rb in zip(puntos,puntos[1:],radios,radios[1:]): a=np.asarray(a,float); b=np.asarray(b,float); t=np.clip((P-a)@(b-a)/((b-a)@(b-a)),0,1); d=np.minimum(d,np.linalg.norm(P-a-t[:,None]*(b-a),axis=1)-(ra+(rb-ra)*(t*t*(3-2*t))))
    return d
CARAS_ROTAS=[((.30,.42,1),.56),((-.42,.16,1),.57),((.16,-.42,1),.58),((.95,.25,.55),.80),((-.85,.55,.50),.82),((-.60,-.60,.55),.88),((.55,-.75,.45),.88),((.10,1,.42),.84),((-.60,.95,-.05),.94),((.85,.75,-.05),.94),((1,-.20,-.05),.92),((-1,-.10,-.10),.90),((.1,-1,0),.86),((0,0,-1),.50)]
def nucleo(P,k): # suavemente el mayor de los planos
    Q=np.stack([P@uni(n)-d for n,d in CARAS_ROTAS]); m=Q.max(0); return m+k*np.log(np.exp((Q-m)/k).sum(0))
def goteron(x,y,z,largo,R,cuello): return [(x,y,z),(x+.01,y-largo*.45,z),(x+.015,y-largo*.85,z),(x+.015,y-largo,z)],[cuello*2.1,cuello,R*.80,R]
def derretida(P,cuanto): # cuanto: 0 casi todo cristal roto, 1 casi todo liquido
    r=nucleo(P,.008+.030*cuanto); g=cuanto; k=.07+.07*g
    for c,R in (((.74,-.46,.14),.40),((-.76,-.40,.14),.42),((.02,-.76,.18),.42),((-.92,.18,.04),.27),((.94,.06,.04),.23)): r=une(r,esfera(P,c,R*(.80+.32*g)),k)
    if g>.7: r=une(r,esfera(P,(-.50,.78,.10),.36),k); r=une(r,esfera(P,(.46,.80,.06),.38),k)
    z=.52+.02*g # los chorreones resbalan por la cara de delante
    r=une(r,hilo(P,[(-.52,.62,.30),(-.55,.25,z-.10),(-.56,-.20,z-.08),(-.55,-.44,z-.10)],[.10,.075,.085,.135+.03*g]),.09)
    r=une(r,hilo(P,[(.58,.50,.26),(.56,.10,z-.12),(.57,-.05,z-.12)],[.09,.07,.12+.03*g]),.08)
    if g>.4: r=une(r,hilo(P,[(.20,.82,.12),(.26,.62,z-.12),(.27,.44,z-.03)],[.12,.075,.115]),.08)
    for x,z0,l,R,cu in ((.10,.16,.62,.155,.055),(-.42,.12,.34,.125,.060),(.52,.08,.22,.115,.060))+(((-.68,.02,.16,.09,.05),(.33,.20,.44,.10,.040)) if g>.7 else ()): r=une(r,hilo(P,*goteron(x,-.86+.10*abs(x),z0,l*(.75+.35*g),R,cu)),.13)
    r=np.minimum(r,gotita(P,(.125,-1.98-.16*g,.16),.10)) if g>.25 else r # la que ya se ha soltado
    return r
def redonda(P): # la elegida: un canto achatado por los polos, con unas caras rotas por arriba y tres bultos suaves a los lados
    e=np.array([1.10,.90,.70]); q=np.linalg.norm(P/e,axis=1); r=(q-1)*q/np.maximum(np.linalg.norm(P/e**2,axis=1),1e-6)
    for n,d in (((.06,.72,.72),.685),((-.70,.40,.62),.735),((.72,.34,.62),.735),((.60,.80,.12),.90),((-.55,.85,.10),.91),((0,-.06,1),.60)): r=-une(-r,-(P@uni(n)-d),.022)
    for c,R_ in (((.70,-.34,.18),.37),((-.74,-.30,.18),.36),((-.80,.20,.10),.27)): r=une(r,esfera(P,c,R_),.13)
    return r
def gotita(P,c,R): Q=P-np.asarray(c,float); Q[:,1]*=np.where(Q[:,1]>0,.55,1); return np.linalg.norm(Q,axis=1)-R*(1-.45*np.clip(Q[:,1]/R,0,1))
def malla_de(f,paso_=.021): # una rejilla de cubitos dentro, su piel, y cada vertice llevado hasta la superficie exacta
    lo,hi=np.array([-1.3,-2.45,-.9]),np.array([1.3,1.25,.95]); n=np.ceil((hi-lo)/paso_).astype(int); G=np.stack(np.meshgrid(*[lo[i]+(np.arange(n[i])+.5)*paso_ for i in range(3)],indexing='ij'),-1).reshape(-1,3); D=(f(G)<0).reshape(n); D=np.pad(D,1); V=[];I=[]
    esq=np.array([[0,0],[1,0],[1,1],[0,1]]); base=0
    for e in range(3):
        u,v=(e+1)%3,(e+2)%3
        for s in (1,-1):
            c=np.argwhere(D&~np.roll(D,-s,e)); q=np.repeat(c[:,None,:],4,1); q[:,:,e]+=(s>0); q[:,:,u]+=esq[:,0]; q[:,:,v]+=esq[:,1]; q=q if s>0 else q[:,::-1]; V.append(q.reshape(-1,3))
    V=np.concatenate(V); U,inv=np.unique(V,axis=0,return_inverse=True); F=inv.reshape(-1,4); P=lo+(U-1)*paso_; ar=np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,3]],F[:,[3,0]]]); ar=np.concatenate([ar,ar[:,::-1]]); gr=np.bincount(ar[:,0],minlength=len(P))[:,None]
    def media(X): return np.stack([np.bincount(ar[:,0],X[ar[:,1],i],len(P)) for i in range(3)],1)/gr
    for vuelta in range(14):
        P=P+(media(P)-P)*(.6 if vuelta<10 else .25); d=f(P); g=np.stack([f(P+e)-f(P-e) for e in np.eye(3)*.004],1)/.008; P=P-g*(d/np.maximum((g*g).sum(1),.2))[:,None].clip(-.03,.03)
    return P,[tuple(q) for q in F]
def forma_de(nombre):
    if nombre=='redonda': return malla_de(redonda)
    if nombre in MEZCLAS: return malla_de(lambda P:derretida(P,MEZCLAS[nombre]))
    return DIR*FORMAS[nombre](DIR)[:,None],CARAS
MEZCLAS=dict(rota=.15,mezcla=.55,derretida=1.0)

# ---------- posturas: giro en la pantalla, cabeceo (positivo acerca lo de arriba), vuelta sobre si misma y objetivo
VISTAS=dict(colgada=(-3,5,-14,100),de_lado=(-3,8,-50,90),desde_abajo=(-4,-30,18,45),frente=(0,0,0,110),ladeada=(-24,-10,20,110),tres_cuartos=(-14,16,-46,85),picado=(10,52,14,70),tumbada=(78,-14,18,110),cerca=(-18,-34,26,30))
# ---------- texturas: color de la resina, cuanto tine, rugosidad, vetas opacas, costra, escamas de luz, y si es pringosa: ondas que chorrean y remolinos de color
TEXTURAS=dict(miel=('FFE600',2.3,.03,0,0,0,0),cereza=('FFA800',2.7,.03,0,0,0,0),lechosa=('FFE200',1.9,.10,.85,0,0,0),corteza=('FFDE00',2.3,.05,0,1,0,0),escamas=('FFE600',2.1,.03,0,0,1,0),mate=('FFE200',2.2,.42,0,0,0,0),pringosa=('FFE400',1.7,.02,0,0,0,1),jarabe=('FFC800',2.3,.02,0,0,0,1))

bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; col=sc.collection
class Mat: # atajo para montar nodos
    def __init__(s,nombre): s.m=bpy.data.materials.new(nombre); s.m.use_nodes=True; s.t=s.m.node_tree; s.t.nodes.clear(); s.sal=s.n('OutputMaterial'); s.co=s.n('TexCoord').outputs['Object']
    def n(s,tipo,ent={},**k):
        q=s.t.nodes.new('ShaderNode'+tipo)
        for a,x in k.items(): setattr(q,a,x)
        for a,x in ent.items():
            if hasattr(x,'links'): s.t.links.new(x,q.inputs[a])
            else: q.inputs[a].default_value=x
        return q
    def ruido(s,e,d=4,dist=0): return s.n('TexNoise',{'Vector':s.co,'Scale':e,'Detail':d,'Distortion':dist}).outputs[0]
    def rampa(s,x,a,b,ca=0,cb=1): return s.n('MapRange',{0:x,1:a,2:b,3:ca,4:cb},interpolation_type='SMOOTHSTEP').outputs[0]
    def mezcla(s,f,a,b): return s.n('MixShader',{0:f,1:a,2:b}).outputs[0]
    def fin(s,x,vol=None):
        s.t.links.new(x,s.sal.inputs[0])
        if vol: s.t.links.new(vol,s.sal.inputs[1])
        return s.m
def resina(nombre):
    c,tinte,rug,vetas,costra,_,pringue=TEXTURAS[nombre]; M=Mat(nombre); color=(*hexc(c),1)
    bulto=M.n('Bump',{'Strength':.10 if rug<.3 else .35,'Distance':.02,'Height':M.ruido(5 if rug<.3 else 26,3)}).outputs[0]
    tono=(1,1,1,1)
    if pringue: # se nota que ha chorreado: ondas largas de arriba abajo, y remolinos mas oscuros como en la miel
        cae=M.n('VectorMath',{0:M.co,1:(1,.32,1)},operation='MULTIPLY').outputs[0]; onda=M.n('TexNoise',{'Vector':cae,'Scale':4.2,'Detail':1.5,'Distortion':.9}).outputs[0]; bulto=M.n('Bump',{'Strength':.42,'Distance':.05,'Height':onda}).outputs[0]
        canto=M.rampa(M.n('LayerWeight',{0:.5,'Normal':bulto}).outputs['Facing'],.12,.85)
        giro=M.n('TexNoise',{'Vector':cae,'Scale':2.0,'Detail':3,'Distortion':2.6}).outputs[0]; q=M.n('ValToRGB',{0:giro}); e=q.color_ramp.elements; e[0].position=.40; e[0].color=(*hexc('FFE9A6'),1); e[1].position=.70; e[1].color=(*hexc('F6AE4A'),1); tono=M.n('MixRGB',{0:canto,1:q.outputs[0],2:(*hexc('D8641A'),1)}).outputs[0] # y mas oscuro donde la superficie se vuelve, que es lo que dibuja cada gota
    vidrio=M.n('BsdfPrincipled',{'Base Color':tono,'Roughness':rug,'IOR':1.22,'Transmission Weight':1,'Specular IOR Level':.75,'Normal':bulto}).outputs[0]
    sombra=M.n('LightPath').outputs['Is Shadow Ray']; x=M.mezcla(sombra,vidrio,M.n('BsdfTransparent').outputs[0]) # la luz entra sin cacusticas, que tardan mucho
    if vetas:
        opaco=M.n('BsdfPrincipled',{'Base Color':(*hexc('F7C56C'),1),'Roughness':.22,'Subsurface Weight':1,'Subsurface Radius':(.5,.25,.08),'Subsurface Scale':.35}).outputs[0]
        x=M.mezcla(M.rampa(M.ruido(1.25,5,2.2),.40,.60,.12,vetas),x,opaco)
    if costra:
        r1=M.ruido(9,8); tierra=M.n('ValToRGB',{0:r1}); e=tierra.color_ramp.elements; e[0].position=.35; e[0].color=(*hexc('3A2114'),1); e[1].position=.68; e[1].color=(*hexc('8A5A34'),1)
        b=M.n('Bump',{'Strength':.9,'Distance':.05,'Height':r1}).outputs[0]; seco=M.n('BsdfPrincipled',{'Base Color':tierra.outputs[0],'Roughness':.85,'Normal':b}).outputs[0]
        x=M.mezcla(M.rampa(M.n('Attribute',attribute_name='costra').outputs['Fac'],.42,.58),x,seco)
    return M.fin(x,M.n('VolumeAbsorption',{'Color':color,'Density':tinte}).outputs[0])
def liso(nombre,c,rug=.6,e=0): M=Mat(nombre); return M.fin(M.n('BsdfPrincipled',{'Base Color':(*hexc(c),1),'Roughness':rug,'Emission Color':(*hexc(c),1),'Emission Strength':e}).outputs[0])
def malla(nombre,v,f,mat,suave=True):
    m=bpy.data.meshes.new(nombre); m.from_pydata([tuple(q) for q in v],[],[tuple(q) for q in f]); m.update(); m.polygons.foreach_set('use_smooth',[suave]*len(m.polygons)); o=bpy.data.objects.new(nombre,m); col.objects.link(o)
    if mat: m.materials.append(mat)
    return o
bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=8,radius=1); ico=bpy.context.object; DIR=np.zeros(len(ico.data.vertices)*3); ico.data.vertices.foreach_get('co',DIR); DIR=uni(DIR.reshape(-1,3)); CARAS=[tuple(p.vertices) for p in ico.data.polygons]; bpy.data.objects.remove(ico)

# ---------- lo que hay dentro
MEDIA=[(0,-.30),(.24,-.20),(.52,-.36),(.52,-.15),(.95,-.12),(.70,.12),(.82,.26),(1.20,.56),(.84,.56),(.80,.80),(.46,.55),(.36,.62),(.48,1.02),(.25,.98),(0,1.50)] # la hoja de arce de la llave
def hoja():
    borde=MEDIA+[(-x,y) for x,y in MEDIA[-2:0:-1]]; F=.40; g=lambda x,y,z=0:(x*F,(y-.45)*F,(.10*math.sin(x*2.2)+.10*(y-.4)**2+z)*F); v=[];f=[]; n=len(borde); K=10
    for lado in (.02,-.02):
        for k in range(K+1):
            for x,y in borde: v.append(g(x*k/K,.30+(y-.30)*k/K,lado))
    for s in (0,1):
        for k in range(K):
            for i in range(n): a=s*(K+1)*n+k*n+i; b=s*(K+1)*n+k*n+(i+1)%n; q=(a,b,b+n,a+n); f.append(q if s else q[::-1])
    o=[malla('hoja',v,f,liso('hoja','B8401A',.6,.10))]; V=liso('nervio','5E1D10',.6)
    for a,b,r in [((0,-.75),(0,1.30),.035)]+[q for s in (-1,1) for q in (((0,-.20),(s*1.0,.47),.028),((0,-.24),(s*.78,-.10),.024),((0,.50),(s*.38,.85),.02))]:
        v=[];f=[]
        for k in range(13):
            t=k/12; x,y=a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t; c=np.array(g(x,y,.02)); w=np.array([b[1]-a[1],a[0]-b[0],0]); w=w/np.linalg.norm(w); rr=r*(1-.6*t)*F
            for j in range(8): h=j*math.pi/4; v.append(c+w*rr*math.cos(h)+np.array([0,0,rr*math.sin(h)]))
        for k in range(12):
            for j in range(8): p=k*8+j; q=k*8+(j+1)%8; f.append((p,q,q+8,p+8))
        o.append(malla('nervio',v,f,V))
    return o
def importa(ruta,giro,escala,colores,hueso=None): # hueso: solo lo que se mueve con el
    antes=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(RAIZ,ruta)); res=[]
    bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get(); nuevos=[q for q in bpy.data.objects if q not in antes]; piezas=[]
    for q in nuevos:
        if q.type=='MESH' and q.name.split('.')[0] in colores:
            m=bpy.data.meshes.new_from_object(q.evaluated_get(dg)); m.transform(q.matrix_world)
            if hueso:
                k=q.vertex_groups[hueso].index; b=bmesh.new(); b.from_mesh(m); w=b.verts.layers.deform.verify(); bmesh.ops.delete(b,geom=[v for v in b.verts if v[w].get(k,0)<.5],context='VERTS'); b.to_mesh(m); b.free()
            piezas.append((q.name.split('.')[0],m))
    for q in nuevos: bpy.data.objects.remove(q)
    P=np.array([v.co for _,m in piezas for v in m.vertices]); c=Vector((P.min(0)+P.max(0))/2); T=giro@Matrix.Scale(escala/(P.max(0)-P.min(0)).max(),4)@Matrix.Translation(-c)
    for n,m in piezas: m.transform(T); m.materials.clear(); m.materials.append(liso(n,*colores[n])); m.polygons.foreach_set('material_index',[0]*len(m.polygons)); o=bpy.data.objects.new(n,m); col.objects.link(o); res.append(o)
    return res
def R(a,e): return Matrix.Rotation(math.radians(a),4,e)
def bicho(): return importa('assets/escarabajo/escarabajo.glb',R(12,'Z')@R(28,'X')@R(-28,'Y')@R(-90,'X'),.95,dict(caparazon=('6A2C14',.35),mascara=('6A2C14',.35),cuerpo=('2A120C',.5),ojos=('FFD98A',.4,1.5)))
def cuerno(): return importa('assets/escarabajo/trozos.glb',R(0,'Z')@R(10,'X')@R(70,'Y')@R(-90,'X'),1.0,dict(cuerno=('5A2412',.35)))
def hojita():
    o=hoja(); [q.data.transform(Matrix.Translation((.02,-.02,.22))@R(-16,'Z')@Matrix.Scale(.60,4)) for q in o]; return o
def mascara(): # la del castanito, con su cuerno y sus ojos
    o=importa('assets/escarabajo/escarabajo.glb',Matrix.Translation((.02,-.13,.06))@R(-7,'Z')@R(-4,'X')@R(-4,'Y')@R(-90,'X'),.52,dict(caparazon=('6E3418',.45,.05),mascara=('6E3418',.45,.05),ojos=('FFC23A',.4,1.1)),'cabeza')
    for q in o:
        if q.name.startswith('caparazon'): # sus colores de siempre, algo mas oscuros para que se lean a traves de la resina
            M=Mat('mascara'); v=M.n('VertexColor',layer_name=q.data.color_attributes[0].name).outputs[0]; v=M.n('MixRGB',{0:1,1:v,2:(.80,.52,.42,1)},blend_type='MULTIPLY').outputs[0]; q.data.materials[0]=M.fin(M.n('BsdfPrincipled',{'Base Color':v,'Roughness':.45}).outputs[0])
    return o
DENTRO=dict(mascara=mascara,hojita=hojita,hoja=hoja,bicho=bicho,cuerno=cuerno,burbujas=lambda:[])
def burbujas(P,n,semilla=5):
    az=np.random.default_rng(semilla); M=Mat('burbuja'); fr=M.n('LayerWeight',{0:.35}).outputs['Facing']; m=M.fin(M.mezcla(M.rampa(fr,.35,.95),M.n('BsdfTransparent').outputs[0],M.n('Emission',{0:(*hexc('FFE6A0'),1),1:1.1}).outputs[0])); o=[]
    for _ in range(n):
        c=P[az.integers(len(P))]*az.uniform(.45,.86); bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=16,radius=az.choice([.018,.025,.035,.05]),location=c); q=bpy.context.object; q.data.materials.append(m); q.data.polygons.foreach_set('use_smooth',[True]*len(q.data.polygons)); o.append(q)
    return o
def escamas(P,n=26): # las grietas redondas y brillantes que salen dentro del ambar al calentarse
    az=np.random.default_rng(9); m=liso('escama','FFDC7A',.12,.45); o=[]
    for _ in range(n):
        R0=az.uniform(.07,.20); c=P[az.integers(len(P))]*az.uniform(.35,.78); n_=uni(az.normal(size=3)+[0,0,1.2]); u=uni(np.cross(n_,[0,1,.1])); w=np.cross(n_,u); k=28
        v=[c]+[c+(u*math.cos(6.2832*j/k)+w*math.sin(6.2832*j/k))*R0*(1+.10*math.sin(3*6.2832*j/k)) for j in range(k)]; o.append(malla('escama',v,[(0,1+j,1+(j+1)%k) for j in range(k)],m))
    return o

# ---------- luces: las de la llave, y una por detras que atraviesa la resina
def panel(p,t,e,c,x,y):
    l=bpy.data.lights.new('l','AREA'); l.shape='RECTANGLE'; l.size=x; l.size_y=y; l.energy=e; l.color=c; q=bpy.data.objects.new('l',l); q.location=p; q.rotation_euler=(Vector(t)-Vector(p)).to_track_quat('-Z','Y').to_euler(); col.objects.link(q)
panel((-3.0,3.8,4.5),(0,0,0),330,(1,.93,.80),1.6,2.2); panel((4.2,.4,.8),(0,0,0),90,(1,.90,.74),.5,4); panel((0,1.0,6),(0,0,0),110,(1,.96,.88),3,3); panel((1.4,-2.2,-3.6),(0,0,0),260,(1,.86,.60),3,3); col.objects[-1].visible_transmission=False
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; WN=w.node_tree; bg=next(n for n in WN.nodes if n.type=='BACKGROUND'); tc=WN.nodes.new('ShaderNodeTexCoord'); sp=WN.nodes.new('ShaderNodeSeparateXYZ'); mr=WN.nodes.new('ShaderNodeMapRange'); mr.inputs[1].default_value=-1; cr=WN.nodes.new('ShaderNodeValToRGB')
WN.links.new(tc.outputs['Generated'],sp.inputs[0]); WN.links.new(sp.outputs[1],mr.inputs[0]); WN.links.new(mr.outputs[0],cr.inputs[0]); WN.links.new(cr.outputs[0],bg.inputs[0])
E=cr.color_ramp.elements; E[0].position=.15; E[0].color=(*hexc('FFF6DC'),1); E[1].position=.80; E[1].color=(*hexc('D9A468'),1); bg.inputs[1].default_value=1.05 # lo claro abajo: la resina brilla por el lado contrario a la luz
cam=bpy.data.cameras.new('c'); ca=bpy.data.objects.new('c',cam); col.objects.link(ca); sc.camera=ca
sc.render.engine='CYCLES'; sc.cycles.use_denoising=True; sc.render.film_transparent=True; sc.render.resolution_x=sc.render.resolution_y=LADO; sc.cycles.max_bounces=14; sc.cycles.transmission_bounces=10; sc.cycles.transparent_max_bounces=16; sc.cycles.sample_clamp_indirect=6
try:
    pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='METAL'; pr.get_devices(); [setattr(d,'use',d.type=='METAL') for d in pr.devices]; sc.cycles.device='GPU'
except Exception as x: print('CPU',x)
sc.render.image_settings.file_format='PNG'; sc.render.image_settings.color_mode='RGBA'

# ---------- materiales que pintan un dato en vez de luz
M=Mat('normal'); mn=M.fin(M.n('Emission',{0:M.n('VectorMath',{0:M.n('NewGeometry').outputs['Normal'],1:(.5,.5,.5),2:(.5,.5,.5)},operation='MULTIPLY_ADD').outputs[0]}).outputs[0])
M=Mat('datos'); z=M.rampa(M.n('SeparateXYZ',{0:M.n('NewGeometry').outputs['Position']}).outputs[2],-3,3); z.node.interpolation_type='LINEAR'; ao=M.n('AmbientOcclusion',{'Distance':.25},samples=6,only_local=True).outputs['AO']; md=M.fin(M.n('Emission',{0:M.n('CombineXYZ',{0:z,1:ao,2:0}).outputs[0]}).outputs[0])
M=Mat('cristal'); mc=M.fin(M.n('BsdfRefraction',{'IOR':1.22,'Roughness':0}).outputs[0]); M=Mat('blanco'); mb=M.fin(M.n('Emission',{0:(1,1,1,1)}).outputs[0])

if TOMAS[0][0]=='suelo': # la misma forma, ligera y a su tamano, para verla en el suelo: ... -- carpeta 0 0 suelo
    P,C=malla_de(redonda,.075); P[:,1]-=P[:,1].min(); P*=.25/np.ptp(P[:,0]); [bpy.data.objects.remove(o) for o in list(bpy.data.objects)]; malla('resina',P,C,None)
    bpy.ops.export_scene.gltf(filepath=f'{OUT}/resina.glb',export_format='GLB',export_materials='NONE',export_yup=False); print('SUELO',len(C),'caras, mide',np.ptp(P,0)); TOMAS=[]
for forma,vista,textura,dentro in TOMAS:
    nombre=f'{forma}-{vista}-{textura}-{dentro}'; P,C=forma_de(forma); cuerpo=malla('ambar',P,C,resina(textura)); cuerpo.data.attributes.new('costra','FLOAT','POINT').data.foreach_set('value',costra(forma,P)); cosas=DENTRO[dentro](); extra=burbujas(P,34 if dentro=='burbujas' or TEXTURAS[textura][6] else 11)+(escamas(P) if textura=='escamas' else [])
    gz,gx,gy,lente=VISTAS[vista]; giro=R(gz,'Z')@R(gx,'X')@R(gy,'Y')
    for o in [cuerpo]+cosas+extra: o.matrix_world=giro@o.matrix_basis
    cam.lens=lente; pts=[giro@Vector(p) for p in P[::9]]; f=lente/cam.sensor_width; x0=y0=0; dist=12
    for _ in range(12):
        us=[(p.x-x0)*f/(dist-p.z) for p in pts]; vs=[(p.y-y0)*f/(dist-p.z) for p in pts]; x0+=(min(us)+max(us))/2*dist/f; y0+=(min(vs)+max(vs))/2*dist/f; dist*=max(max(us)-min(us),max(vs)-min(vs))/.88
    ca.location=(x0,y0,dist)
    def foto(cual,muestras,crudo):
        sc.cycles.samples=muestras; sc.cycles.use_denoising=not crudo; sc.view_settings.view_transform='Raw' if crudo else 'Standard'; sc.render.image_settings.color_depth='16' if crudo else '8'; sc.render.filepath=f'{OUT}/{nombre}_{cual}.png'; bpy.ops.render.render(write_still=True)
    foto('cruda',MUESTRAS,False); suyo=cuerpo.data.materials[0]
    for o in extra: o.hide_render=True
    cuerpo.data.materials[0]=mc; fuerza=bg.inputs[1].default_value; bg.inputs[1].default_value=0; luces=[o for o in bpy.data.objects if o.type=='LIGHT']
    for o in luces: o.hide_render=True
    for o in cosas: o.data.materials[0]=mb
    foto('dentro',12,True)
    for o in cosas: o.hide_render=True
    for cual,m in (('normal',mn),('datos',md)): cuerpo.data.materials[0]=m; foto(cual,10,True)
    bg.inputs[1].default_value=fuerza
    for o in luces: o.hide_render=False
    for o in [cuerpo]+cosas+extra: bpy.data.objects.remove(o)
    print('TOMA',nombre,flush=True)
