import bpy, bmesh, math, random, sys
import numpy as np
from mathutils import Vector, Matrix, noise
random.seed(7)
rv=random.Random(21) # azar propio del envejecido: no altera el resto de la escena
ra=random.Random(33) # y otro para lo que la hace parecer abandonada: musgo, farol roto y arbustos crecidos
import os; sys.dont_write_bytecode=True; sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')); import mastil
OUT = sys.argv[sys.argv.index('--')+1]
#VIEWS = sys.argv[sys.argv.index('--')+2].split(',')
bpy.ops.wm.read_factory_settings(use_empty=True)

def hexc(h):
    h=h.lstrip('#'); c=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return np.array([x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in c])
def vary(c, v=.08, h=.03):
    k=1+random.uniform(-v,v); return np.clip(c*k*np.array([1+random.uniform(-h,h) for _ in range(3)]),0,1)

PARTS={}; GRUPO='' # prefijo de las piezas que van aparte, como el arbol, que se vuelve de trama al tapar al personaje
def add(bm, mat, col, M=None, grad=.18, normals=None):
    """Acumula una pieza en su material, con degradado vertical suave en el color."""
    if M is not None: bm.transform(M)
    mat=GRUPO+mat; P=PARTS.setdefault(mat,dict(v=[],f=[],c=[],n=[]))
    o=len(P['v']); bm.verts.ensure_lookup_table(); bm.verts.index_update()
    zs=[v.co.z for v in bm.verts]; a,b=min(zs),max(zs)
    for i,v in enumerate(bm.verts):
        t=(v.co.z-a)/max(b-a,1e-6)
        P['v'].append(v.co[:]); P['c'].append(col*(1-grad+grad*1.35*t)); P['n'].append(normals[i] if normals else None)
    for f in bm.faces: P['f'].append([o+v.index for v in f.verts])
    bm.free()

def T(x,y,z): return Matrix.Translation((x,y,z))
def R(a,ax): return Matrix.Rotation(a,4,ax)
def rbox(sx,sy,sz,r=.05,seg=3,taper=0,wob=0):
    bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1)
    for v in bm.verts:
        k=1-taper*(v.co.z+.5)
        v.co=Vector((v.co.x*sx*k,v.co.y*sy*k,v.co.z*sz))
        if wob: v.co+=Vector([random.uniform(-wob,wob) for _ in range(3)])
    bmesh.ops.bevel(bm,geom=bm.edges[:],offset=min(r,min(sx,sy,sz)*.45),segments=seg,profile=.5,affect='EDGES')
    return bm
def prism(pts,depth,r=.03,seg=2):
    """Poligono en XZ extruido en Y (centrado) y biselado."""
    bm=bmesh.new(); vs=[bm.verts.new((x,-depth/2,z)) for x,z in pts]; f=bm.faces.new(vs)
    e=bmesh.ops.extrude_face_region(bm,geom=[f]); bmesh.ops.translate(bm,verts=[g for g in e['geom'] if isinstance(g,bmesh.types.BMVert)],vec=(0,depth,0))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    if r:
        ed=[e for e in bm.edges if len(e.link_faces)==2 and e.calc_face_angle()>.6]
        bmesh.ops.bevel(bm,geom=ed,offset=r,segments=seg,profile=.5,affect='EDGES',clamp_overlap=True)
    return bm
def ring(outer,inner,depth,r=.03):
    bm=bmesh.new(); n=len(outer); L=[]
    for y in (-depth/2,depth/2): L.append([[bm.verts.new((x,y,z)) for x,z in p] for p in (outer,inner)])
    for i in range(n):
        j=(i+1)%n
        (o0,i0),(o1,i1)=L
        for q in ((o0[i],o0[j],i0[j],i0[i]),(o1[i],i1[i],i1[j],o1[j]),(o0[i],o1[i],o1[j],o0[j]),(i0[i],i0[j],i1[j],i1[i])): bm.faces.new(q)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    ed=[e for e in bm.edges if e.calc_face_angle()>.6]
    bmesh.ops.bevel(bm,geom=ed,offset=r,segments=2,profile=.5,affect='EDGES',clamp_overlap=True)
    return bm
def arch(w,h,n=12,grow=0):
    """Contorno con techo en arco: base en z=0, ancho w, alto h."""
    a=w/2+grow; top=h-w/2; p=[(-a,-grow),(a,-grow)]
    return p+[(a*math.cos(t),top+a*math.sin(t)) for t in [math.pi*i/n for i in range(n+1)]]
def ball(r,sub=2,sq=(1,1,1),wob=0):
    bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=sub,radius=r)
    for v in bm.verts:
        k=1+wob*noise.noise(v.co*2.2/r*.5+Vector((random.random()*0,3,1)))
        v.co=Vector((v.co.x*sq[0],v.co.y*sq[1],v.co.z*sq[2]))*k
    return bm
def tube(pts,rad,seg=10):
    bm=bmesh.new(); rings=[]
    for i,p in enumerate(pts):
        p=Vector(p); d=(Vector(pts[min(i+1,len(pts)-1)])-Vector(pts[max(i-1,0)])).normalized()
        u=(Vector((1,0,0))-d*d.x).normalized(); w=d.cross(u); r=rad[i] if isinstance(rad,list) else rad
        rings.append([bm.verts.new(p+u*(r*math.cos(2*math.pi*k/seg))+w*(r*math.sin(2*math.pi*k/seg))) for k in range(seg)])
    for a,b in zip(rings,rings[1:]):
        for k in range(seg): bm.faces.new((a[k],a[(k+1)%seg],b[(k+1)%seg],b[k]))
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1]); return bm

CREAM=hexc('F6E6C8'); CORAL=hexc('C4604A'); WOOD=hexc('A8714A'); DARK=hexc('7A4B32'); NEGRO=hexc('08090D'); TRIM=hexc('E6D8BC')
STONE=hexc('B9B2A6'); LEAF=hexc('7DB653'); LEAF2=hexc('A4CC5C'); TEAL=hexc('5B918A'); GOLD=hexc('E8B84A')

# ---------- tejado y paredes
HX,ZR,H,LY=2.6,4.35,2.3,2.05
def rz(x): t=min(abs(x)/HX,1.0); return ZR-H*(.7*t+.3*(1-(1-t)**2))
def sag(y): return .20*(y/LY)**2
W,DY=1.98,3.3
pts=[(-W,0),(W,0)]+[(x,rz(x)-.1) for x in np.linspace(W,-W,17)]
add(prism(pts,DY,r=.13,seg=4),'plaster',hexc('A8977E'),T(0,0,.12),grad=.10) # mortero
def slope(s,off,x0=0,x1=HX,n=12,th=.1,y0=-LY,y1=LY,ny=8):
    """Losa curva que sigue el tejado."""
    bm=bmesh.new(); g=[]
    for k in (0,1):
        g.append([[bm.verts.new((s*x,y,rz(x)+sag(y)+off-k*th)) for y in np.linspace(y0,y1,ny)] for x in np.linspace(x0,x1,n)])
    for i in range(n-1):
        for j in range(ny-1):
            bm.faces.new((g[0][i][j],g[0][i+1][j],g[0][i+1][j+1],g[0][i][j+1])); bm.faces.new((g[1][i][j],g[1][i][j+1],g[1][i+1][j+1],g[1][i+1][j]))
    for i in range(n-1):
        for j in (0,ny-1): bm.faces.new((g[0][i][j],g[1][i][j],g[1][i+1][j],g[0][i+1][j]))
    for j in range(ny-1):
        for i in (0,n-1): bm.faces.new((g[0][i][j],g[0][i][j+1],g[1][i][j+1],g[1][i][j]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]); return bm
for s in (1,-1): add(slope(s,.06),'wood',DARK,grad=.1)
# tejas sueltas en hileras
ROWS=9; TW=.42; TL=.56
def teja():
    w,l=TW*.94,TL; p=[(-w/2,0),(w/2,0)]+[(w/2*math.cos(t),-(l-w*.32)-w*.32*math.sin(t)) for t in [math.pi*i/6 for i in range(7)]]
    return prism(p,.085,r=.03,seg=1)
xs=[]; x=0.0
while len(xs)<ROWS: # avance uniforme sobre la pendiente
    xs.append(x); d=.375; sl=(rz(x+.01)-rz(x))/.01; x+=d/math.sqrt(1+sl*sl)
for s in (1,-1):
    for r,x in enumerate(xs):
        n=10; off=(TW/2 if r%2 else 0)
        for i in range(n+(r%2==0)):
            y=-LY+.02+off+i*(2*LY-.04)/n
            if abs(y)>LY+.03: continue
            sl=(rz(x+.12)-rz(x+.02))/.1; tdir=Vector((s,0,sl)).normalized(); nrm=Vector((-sl*s,0,1)).normalized()
            X=Vector((0,1,0)); Z=-tdir; Yv=Z.cross(X); 
            M=Matrix((X,Yv,Z)).transposed().to_4x4()
            pos=Vector((s*x,y,rz(x)+sag(y)))+nrm*.135
            tilt=R(random.uniform(-.035,.035),'Y')@R((-.10 if Yv.dot(nrm)>0 else .10)+random.uniform(-.02,.02),'X')
            c=vary(CORAL,.10,.02); 
            if random.random()<.12: c=vary(hexc('EE8A6E'),.05,.02)
            if random.random()<.08: c=vary(hexc('CE6250'),.05,.02)
            q=rv.random(); mus=noise.noise(Vector((s*x*.9,y*.9,3.3)))+.25*(r/ROWS)
            if q<.022 and 1<r<ROWS-1: continue                                   # teja perdida
            if q>.90: tilt=R(rv.uniform(-.17,.17),'Y')@tilt; pos=pos+tdir*rv.uniform(.02,.09)  # teja corrida
            if q>.45 and q<.60: c=c*.68                                          # quemada por el sol o sucia
            if q>.60 and q<.68: c=hexc('B79A7C')*rv.uniform(.8,1.05)             # liquen
            k_=min(max((mus+.10)*2.2,0),.80); c=c*(1-k_)+hexc('6F8A3E')*k_
            add(teja(),'tile',c,T(*pos)@M@tilt,grad=.12)
# cumbrera
n=11
for i in range(n):
    y=-LY+.02+(i+.5)*(2*LY-.04)/n
    bm=bmesh.new(); bmesh.ops.create_cone(bm,cap_ends=True,segments=14,radius1=.215,radius2=.185,depth=.44)
    bmesh.ops.bevel(bm,geom=[e for e in bm.edges if e.calc_face_angle()>1],offset=.03,segments=2,affect='EDGES')
    add(bm,'tile',vary(CORAL*.93,.08),T(0,y,ZR+sag(y)+.08)@R(math.pi/2+.05,'X'),grad=.2)
# remates de madera del frontal, siguiendo la curva
for yy in (-LY-.02,LY+.02):
    for s in (1,-1):
        xx=np.linspace(0,HX+.02,12); bm=prism([(s*x,rz(min(x,HX))+.10) for x in xx]+[(s*x,rz(min(x,HX))-.20) for x in xx[::-1]],.13,r=.035)
        add(bm,'wood',TRIM,T(0,yy,sag(yy)),grad=.1)
    add(ball(.17,3,(1,.6,1)),'wood',GOLD,T(0,yy-.05*np.sign(-yy)*-1,ZR+sag(yy)+.02),grad=.2)

FY=-DY/2
# ---------- zocalo de piedras
def stones(p0,p1,out):
    L=(Vector(p1)-Vector(p0)).length; d=(Vector(p1)-Vector(p0))/L; a=0
    while a<L-.05:
        w=min(random.uniform(.34,.58),L-a); 
        if L-a-w<.2: w=L-a
        h=random.uniform(.30,.44); c=Vector(p0)+d*(a+w/2)
        if out and abs(c.x-(-.72))<.72+w*.3: a+=w; continue
        add(rbox(w*.95,.26,h,r=.10,seg=3,wob=.022),'stone',vary(STONE,.12,.03),T(c.x,c.y,h/2)@R(math.atan2(d.y,d.x),'Z'),grad=.3); a+=w
stones((-W-.02,FY,0),(W+.02,FY,0),1); stones((-W,-FY,0),(W,-FY,0),0); stones((W,FY,0),(W,-FY,0),0); stones((-W,FY,0),(-W,-FY,0),0)

# ---------- puerta
DX=-.72; Dw,Dh=1.02,1.86; z0=.2
add(prism(arch(Dw,Dh,14),.1,r=0),'wood',DARK*.06,T(DX,FY+.10,z0),grad=0) # lo oscuro de dentro, que se ve al abrirla
GRUPO='puerta_'; BISAGRA=np.array([DX-Dw/2,FY-.11,0]) # la hoja se exporta aparte, con el origen en su bisagra
add(prism(arch(Dw-.02,Dh-.01,14),.05,r=0),'wood',DARK*.6,T(DX,FY-.03,z0),grad=0)
add(prism(arch(Dw-.03,Dh-.015,14),.02,r=0),'wood',WOOD*.9,T(DX,FY+.0,z0),grad=.2); [add(rbox(.86,.04,.13,r=.015),'wood',WOOD*.62,T(DX,FY+.025,z0+zz)) for zz in (.38,1.12)] # por dentro, madera sin pintar y dos travesanos
np_=5; pw=Dw/np_
for i in range(np_):
    a,b=-Dw/2+i*pw+.012,-Dw/2+(i+1)*pw-.012; ar=lambda x: Dh-Dw/2+math.sqrt(max((Dw/2)**2-x*x,0))
    p=[(a,.02),(b,.02)]+[(x,ar(x)-.01) for x in np.linspace(b,a,5)]
    add(prism(p,.1,r=.022),'wood',vary(TEAL,.07,.03),T(DX,FY-.06,z0),grad=.22)
GRUPO=''
add(ring(arch(Dw,Dh,14,grow=.17),arch(Dw,Dh,14),.24,r=.045),'wood',WOOD,T(DX,FY-.06,z0),grad=.2)
GRUPO='puerta_'
for zz in (.42,1.12): add(rbox(.62,.05,.10,r=.03),'metal',hexc('55504E'),T(DX-.18,FY-.12,z0+zz))
add(ball(.062,2),'metal',GOLD,T(DX+.34,FY-.17,z0+.86))
c=[(.135*math.cos(t),.135*math.sin(t)) for t in [2*math.pi*i/20 for i in range(20)]]
add(prism(c,.03,r=0),'glass',NEGRO,T(DX,FY-.12,z0+1.42),grad=0)
add(ring([(x*1.42,z*1.42) for x,z in c],c,.07,r=.018),'wood',WOOD,T(DX,FY-.125,z0+1.42))
GRUPO=''
# escalones
add(rbox(1.62,.62,.2,r=.08,seg=4,wob=.01),'stone',vary(STONE*1.08,.03),T(DX,FY-.42,.10),grad=.2)
add(rbox(2.0,.52,.1,r=.05,seg=4,wob=.01),'stone',vary(STONE,.03),T(DX,FY-.86,.04),grad=.2)

# ---------- ventanas
def flower(M,col):
    for k in range(5): add(ball(.042,1,(1,.45,.8)),'petal',vary(col,.05),M@R(k*2*math.pi/5,'Y')@T(0,0,.045),grad=.1)
    add(ball(.03,1),'petal',GOLD,M@T(0,-.015,0))
def window(M,w=.82,h=1.0,box=True,shut=True,caida=0):
    add(prism(arch(w,h,12),.04,r=0),'glass',NEGRO,M,grad=0)
    add(ring(arch(w,h,12,grow=.12),arch(w,h,12),.17,r=.04),'wood',TRIM,M@T(0,-.03,0),grad=.12)
    add(rbox(.055,.07,h-.02,r=.018),'wood',TRIM,M@T(0,-.04,h/2)); add(rbox(w-.02,.07,.055,r=.018),'wood',TRIM,M@T(0,-.04,h*.48))
    add(rbox(w+.42,.22,.10,r=.035),'wood',TRIM*.96,M@T(0,-.07,-.14))
    if shut:
        for s in (1,-1):
            M_=M; M=M@T(w/2+.15,0,h*.93)@R(caida,'Y')@T(-w/2-.15,-.01,-h*.93) if s==1 and caida else M
            for k in range(3):
                x=s*(w/2+.14+.075+k*.135); hh=h*(.93-.05*abs(k-1))
                add(rbox(.125,.055,hh,r=.022),'wood',vary(TEAL,.06,.03),M@T(x,-.05,h*.47),grad=.2)
            for zz in (.25,.72): add(rbox(.40,.035,.08,r=.015),'wood',TEAL*.8,M@T(s*(w/2+.35),-.085,h*zz))
            M=M_
    if box:
        add(rbox(w+.26,.27,.23,r=.05),'wood',WOOD,M@T(0,-.21,-.30),grad=.25)
        for k in range(15):
            p=T(random.uniform(-w/2-.05,w/2+.05),-.21+random.uniform(-.1,.08),-.17+random.uniform(0,.09)); add(ball(random.uniform(.07,.11),1,(1,1,.8)),'leafblob',vary(LEAF,.12,.05),M@p,grad=.35)
        for k in range(9):
            x=-w/2-.04+k*(w+.08)/8; flower(M@T(x,-.32+random.uniform(-.03,.03),-.09+random.uniform(-.06,.08))@R(random.uniform(-.4,.4),'Z')@R(random.uniform(-.5,.1),'X'),random.choice([hexc('FF8FA3'),hexc('FFF3EC'),hexc('FFC75F')]))
window(T(.98,FY-.03,1.10),caida=.085)
for s in (1,-1): window(T(s*(W+.03),.15,1.10)@R(s*math.pi/2,'Z'),w=.8,h=.95)
# ventana redonda del desvan
q=[(.27*math.cos(t),.27*math.sin(t)) for t in [2*math.pi*i/24 for i in range(24)]]; M=T(0,FY-.03,3.02)
add(prism(q,.04,r=0),'glass',NEGRO,M,grad=0); add(ring([(x*1.36,z*1.36) for x,z in q],q,.17,r=.04),'wood',TRIM,M@T(0,-.03,0),grad=.12)
add(rbox(.05,.07,.52,r=.016),'wood',TRIM,M@T(0,-.04,0)); add(rbox(.52,.07,.05,r=.016),'wood',TRIM,M@T(0,-.04,0))


# ---------- muros de ladrillo
PR,CH,LL,JT=.050,.165,.37,.020 # saliente, alto de hilada, largo y junta
TONOS=[hexc(h) for h in ('A94F38','B85A3E','9C4633','C06A48','8B4334','AE5B45','7A3F36','C98463')]
def ss(a,b,x): t=min(max((x-a)/(b-a),0),1); return t*t*(3-2*t)
def ladrillo(F,q,n=PR,fondo=-.03):
    """Ladrillo ligero: solo la cara vista, el chaflan y los cantos. q: 4 esquinas (u,z) antihorarias."""
    c=Vector((sum(p[0] for p in q)/4,sum(p[1] for p in q)/4)); n=n+rv.uniform(-.016,.014); inc=(rv.uniform(-.05,.05),rv.uniform(-.06,.06)); bm=bmesh.new(); A=[]
    for k,(esc,prof) in enumerate(((.020,0),(0,.020),(0,None))):
        fila=[]
        for i,p in enumerate(q):
            p=Vector(p); d=c-p; w=Vector((rv.uniform(-.006,.006),rv.uniform(-.006,.006))) if k==0 else Vector((0,0)); p2=p+Vector((math.copysign(min(esc,abs(d.x)*.6),d.x),math.copysign(min(esc,abs(d.y)*.6),d.y)))+w
            y=(n-prof+inc[0]*(p.x-c.x)+inc[1]*(p.y-c.y)) if prof is not None else fondo; fila.append(bm.verts.new((p2.x,-y,p2.y)))
        A.append(fila)
    bm.faces.new(A[0])
    for a,b in zip(A,A[1:]):
        for i in range(4): j=(i+1)%4; bm.faces.new((a[i],b[i],b[j],a[j]))
    t=rv.random(); col=TONOS[min(int(t*8),7)]*rv.uniform(.82,1.15)
    col=col*.76+hexc('8C7566')*.24; P=F@Vector((c.x,0,c.y)); col=col*(1-.30*ss(.9,.2,P.z)) # suciedad que sube del suelo
    add(bm,'brick',np.clip(col,0,1),F,grad=.10)
def xlim(z): # hasta donde llega el muro bajo el tejado
    x=0
    while x<W and rz(x)-.03>z: x+=.01
    return x
def hueco(o,z0,z1): # intervalo que ocupa un hueco en una hilada
    u,base,spring,r,marco=o
    if base is not None and z1<base-.02: return None
    if z0>=spring or base is None:
        R=r+marco+.165; dz=0 if z0<=spring<=z1 else min(abs(z0-spring),abs(z1-spring)); return None if dz>=R else (u-math.sqrt(R*R-dz*dz),u+math.sqrt(R*R-dz*dz))
    R=r+marco+(.165 if z1>spring else -.05); return (u-R,u+R)
def muro(F,half,huecos,hastial,par):
    fila=0; z=.15
    while True:
        z0,z1=z,z+CH-JT; zm=(z0+z1)/2; lim=xlim(zm) if hastial else half
        if (hastial and lim<.12) or (not hastial and z0>rz(W)-.02): break
        esquina=(not hastial or lim>=W-.011); ext=(half+PR if fila%2==par else half+PR-.20-JT) if esquina else lim
        tr=[(-ext,ext)]
        for o in huecos:
            I=hueco(o,z0,z1)
            if I: tr=[t for a,b in tr for t in ((a,min(b,I[0]-JT*.5)),(max(a,I[1]+JT*.5),b)) if t[1]-t[0]>.05]
        for a,b in tr:
            cort=[a]; u=math.floor(a/LL)*LL+(LL/2 if fila%2 else 0)
            while u<b-.10:
                if u>a+.10: cort.append(u+rv.uniform(-.03,.03))
                u+=LL
            cort.append(b)
            for a_,b_ in zip(cort,cort[1:]):
                if rv.random()<.016 and abs(a_)<half-.4: continue # ladrillo caido
                borde=esquina and fila%2==par and (b_>half or a_<-half)
                ladrillo(F,[(a_+JT/2,z0),(b_-JT/2,z0),(b_-JT/2,z1),(a_+JT/2,z1)],fondo=-.15 if borde else -.03)
        z+=CH; fila+=1
    for u,base,spring,r,marco in huecos: # dovelas
        R0=r+marco-.03; R1=r+marco+.155; tot=2*math.pi if base is None else math.pi; n=round(tot*R1/.155)
        for i in range(n):
            a,b=tot*i/n+.012,tot*(i+1)/n-.012; ladrillo(F,[(u+R0*math.cos(a),spring+R0*math.sin(a)),(u+R1*math.cos(a),spring+R1*math.sin(a)),(u+R1*math.cos(b),spring+R1*math.sin(b)),(u+R0*math.cos(b),spring+R0*math.sin(b))],n=PR+.018)
    # restos de revoco: lamina que solo asoma donde el ruido lo dice
    nx,nz=int(half*2/.055),62; S=F.translation.x*3.1+F.translation.y*1.7; g={}; sel={}
    for i in range(nx+1):
        u=-half+.10+(2*half-.20)*i/nx; top=(rz(u)-.02) if hastial else rz(W)-.02
        for j in range(nz+1):
            zz=.3+(top-.3)*j/nz; m=noise.noise(Vector((u*.85+S,zz*.85,1.7)))+.30*noise.noise(Vector((u*3.1,zz*3.1,S)))+.10*noise.noise(Vector((u*9,zz*9,S)))+.10*ss(1.5,3.2,zz)
            for (uu,base,spring,r,marco) in huecos:
                d=math.hypot(u-uu,zz-spring) if (zz>spring or base is None) else (abs(u-uu) if zz>base-.05 else 9)
                m-=.9*ss(r+marco+.20,r+marco+.05,d)
            h=ss(.315,.355,m); g[i,j]=(u,zz,h); sel[i,j]=h>.02
    bm=bmesh.new(); V={}
    for i in range(nx):
        for j in range(nz):
            e=[(i,j),(i+1,j),(i+1,j+1),(i,j+1)]
            if not any(sel[k] for k in e): continue
            for k in e:
                if k not in V: u,zz,h=g[k]; V[k]=bm.verts.new((u,-(-.02+h*(PR+.045)+.010*noise.noise(Vector((u*4,zz*4,S)))*h),zz))
            bm.faces.new([V[k] for k in e])
    if V: add(bm,'plaster',hexc('DCC8A0'),F,grad=.12)
    else: bm.free()
hs=lambda u:[(u,1.10,1.65,.40,.12)]
muro(T(0,FY,0),W,[(DX,0,z0+Dh-Dw/2,Dw/2,.17),(.98,1.10,1.69,.41,.12),(0,None,3.02,.27,.10)],True,0)
muro(T(W,0,0)@R(math.pi/2,'Z'),DY/2,hs(.15),False,1); muro(T(-W,0,0)@R(-math.pi/2,'Z'),DY/2,hs(-.15),False,1)

# ---------- hiedra en la esquina derecha
def hoja(p,d,size,col):
    tan=(Vector((0,0,-1))+Vector([rv.uniform(-.6,.6) for _ in range(3)])).normalized(); up=(d+tan*-.45).normalized(); side=tan.cross(up).normalized(); q=size*rv.uniform(.7,1.3)
    bm=bmesh.new(); v=[bm.verts.new(p+tan*q*b+side*q*w_+up*q*u) for b,w_,u in ((-.45,0,0),(-.18,-.46,.06),(-.18,.46,.06),(.18,-.30,.05),(.18,.30,.05),(.55,0,-.05))]
    for f in ((0,2,1),(1,2,4,3),(3,4,5)): bm.faces.new([v[k] for k in f])
    nn=(d+Vector((rv.uniform(-.35,.35),rv.uniform(-.35,.35),.45))).normalized(); add(bm,'leaf',col*rv.uniform(.8,1.2),grad=0,normals=[nn[:]]*6)
def hiedra(F,camino,n,ancho):
    P=[Vector((a,-PR-.02,b)) for a,b in camino]; add(tube([F@p for p in P],[.026*(1-.7*i/(len(P)-1)) for i in range(len(P))],6),'wood',hexc('6B4B34')); d=(F.to_3x3()@Vector((0,-1,0))).normalized()
    for i in range(n):
        t=rv.random()**.9*(len(P)-1); k=min(int(t),len(P)-2); f=t-k; an=ancho*(1-.45*t/(len(P)-1)); p=P[k].lerp(P[k+1],f)+Vector((rv.gauss(0,an),-rv.uniform(.01,.10),rv.gauss(0,an*.8)))
        if p.z<.1: continue
        m=rv.random(); hoja(F@p,d,.125,hexc('3F7A3A')*(1-m)+hexc('86AE4C')*m)
hiedra(T(0,FY,0),[(1.93,.1),(1.97,.8),(1.93,1.5),(1.95,2.12),(1.62,2.42),(1.22,2.72)],300,.085)
hiedra(T(W,0,0)@R(math.pi/2,'Z'),[(-1.45,.1),(-1.38,.8),(-1.28,1.4),(-1.05,1.95),(-.95,2.25)],330,.15)

# ---------- chimenea
CX,CY=1.18,.75; zb=rz(CX)-.25
add(rbox(.56,.56,7*.235+.1,r=.05),'chimenea',hexc('9A8B7A'),T(CX,CY,zb+3*.235))
for r in range(7):
    z=zb+r*.235; k=1-r*.018
    for i in range(4):
        a=i*math.pi/2+(math.pi/4 if False else 0); sh=(.06 if r%2 else -.06)
        add(rbox(.46,.24,.225,r=.06,wob=.01),'chimenea',vary(hexc('C9B8A4'),.1,.03),T(CX,CY,z)@R(a,'Z')@T(.10 if r%2 else -.10,-.24,0),grad=.2)
zt=zb+7*.235-.04
add(rbox(.86,.86,.17,r=.06,seg=4,wob=.01),'chimenea',vary(STONE,.02),T(CX,CY,zt),grad=.2)
bm=bmesh.new(); bmesh.ops.create_cone(bm,cap_ends=True,segments=16,radius1=.2,radius2=.16,depth=.3); bmesh.ops.bevel(bm,geom=[e for e in bm.edges if e.calc_face_angle()>1],offset=.03,segments=2,affect='EDGES')
add(bm,'tile',CORAL*.9,T(CX,CY,zt+.2),grad=.2)

# ---------- farol junto a la puerta
LX=DX-.93; LZ=1.62
add(tube([(LX,FY,LZ+.32),(LX,FY-.16,LZ+.38),(LX,FY-.27,LZ+.33),(LX,FY-.28,LZ+.22)],.022,8),'metal',hexc('55504E'))
for _ in range(42): random.random() # lo que gastaba la bombilla de antes: el follaje de debajo sale igual
P=Vector((LX,FY-.28,LZ+.22)); CAIDO=T(*P)@R(.34,'Y')@R(-.16,'X')@T(*-P) # cuelga torcido de su brazo
METAL=hexc('4E4845')
bm=bmesh.new(); bmesh.ops.create_cone(bm,cap_ends=True,segments=16,radius1=.165,radius2=.03,depth=.13)
for v in bm.verts: # pantalla abollada
    if v.co.z<0: a=math.atan2(v.co.y,v.co.x); v.co*=1-.20*max(0,math.cos(a+.9))**4; v.co.z+=.050*max(0,math.cos(a+.9))**4+.012*math.sin(3*a)
add(bm,'metal',METAL,CAIDO@T(LX,FY-.28,LZ+.18))
add(ball(.066,2,(1,1,1.25)),'glow',hexc('FFD27A'),CAIDO@T(LX,FY-.28,LZ+.055),grad=0) # la bombilla, que aun alumbra
bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=3,radius=.112); boquete=Vector((.42,-.85,.30)).normalized() # globo de cristal con un boquete de bordes picudos
bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().normalized().angle(boquete)<.80+.62*noise.noise(f.calc_center_median()*31)],context='FACES')
bmesh.ops.solidify(bm,geom=bm.faces[:],thickness=.010)
for v in bm.verts: v.co.z*=1.2
add(bm,'glow',hexc('8A5520'),CAIDO@T(LX,FY-.28,LZ+.03),grad=.1)
add(rbox(.17,.17,.04,r=.016),'metal',METAL,CAIDO@T(LX+.03,FY-.28,LZ-.135)@R(.30,'Y')) # la base, medio suelta
for x,y,z,a in ((-1.56,FY-.98,.10,.3),(-1.44,FY-.74,.20,1.9),(-1.60,FY-.80,.10,2.8),(-1.36,FY-1.02,.10,4.4)): # cristales en los escalones
    add(prism([(-.035,-.02),(.045,-.012),(.004,.045)],.008,r=0),'glass',hexc('C7DAD6'),T(x,y,z)@R(a,'Z')@R(math.pi/2-.12,'X'),grad=0)

# ---------- follaje: hojas sueltas con normales de esfera
def leaves(center,r,n,size,c1,c2,sq=(1,1,1)):
    C=Vector(center); add(ball(r*.86,2,sq,.12),'leafblob',c1*.55,T(*C),grad=.3)
    for i in range(n):
        z=1-2*(i+.5)/n; a=i*2.39996+random.uniform(-.2,.2); q=math.sqrt(1-z*z); d=Vector((q*math.cos(a),q*math.sin(a),z))
        if d.z<-.75: continue
        rr=r*random.uniform(.86,1.06); p=C+Vector((d.x*sq[0],d.y*sq[1],d.z*sq[2]))*rr
        tan=(Vector((0,0,-1))-d*-d.z); tan=tan.normalized() if tan.length>.1 else Vector((1,0,0))
        tan=(tan+Vector([random.uniform(-.7,.7) for _ in range(3)])).normalized(); up=(d*1.0+tan*-.55).normalized(); side=tan.cross(up).normalized(); s=size*random.uniform(.75,1.25)
        bm=bmesh.new(); v=[bm.verts.new(p+tan*s*b+side*s*w_+up*s*u) for b,w_,u in ((-.5,0,0),(-.15,-.36,.06),(-.15,.36,.06),(.25,-.34,.05),(.25,.34,.05),(.56,0,-.05))]
        for f in ((0,2,1),(1,2,4,3),(3,4,5)): bm.faces.new([v[k] for k in f])
        t=max(0,min(1,(d.z*.5+.5)+random.uniform(-.18,.18))); col=(c1*(1-t)+c2*t)*(.72+.36*t)
        nn=(d+Vector((0,0,.25))).normalized(); add(bm,'leaf',vary(col,.07,.03),grad=0,normals=[nn[:]]*6)
for c,r,n in [((1.72,FY-.42,.34),.46,210),((2.22,FY-.1,.26),.36,140),((-2.12,FY-.32,.32),.42,190),((-2.42,.3,.28),.38,150),((2.45,1.1,.36),.46,190)]:
    leaves(c,r,int(n*1.7),.115,LEAF*.85,LEAF2)
# flores entre arbustos
for k in range(12):
    x=random.choice([random.uniform(1.2,2.4),random.uniform(-2.5,-1.7)]); 
    y=FY-.62-random.uniform(0,.35); h=random.uniform(.16,.3); add(tube([(x,y,0),(x+.01,y,h)],.012,5),'leafblob',LEAF)
    flower(T(x,y,h)@R(random.uniform(-.5,.5),'Z')@R(-.6,'X')@Matrix.Scale(1.25,4),random.choice([hexc('FF8FA3'),hexc('FFF3EC'),hexc('B79CED')]))
# arbol
GRUPO='arbol_'
TX,TY=-3.75,1.1
tr=[(TX,TY,-.05),(TX+.03,TY,.35),(TX+.10,TY,.9),(TX+.04,TY-.02,1.5),(TX-.08,TY,2.1),(TX-.05,TY,2.7)]
add(tube(tr,[.42,.27,.21,.19,.17,.10],14),'wood',hexc('8E6243'),grad=.3)
add(tube([(TX+.05,TY,1.5),(TX+.45,TY-.12,1.95),(TX+.8,TY-.2,2.4)],[.12,.09,.05],10),'wood',hexc('8E6243')); add(tube([(TX,TY,1.75),(TX-.45,TY-.1,2.1),(TX-.75,TY-.1,2.5)],[.11,.08,.05],10),'wood',hexc('8E6243'))
for c,r,n in [((0,0,3.35),1.12,620),((.85,-.25,2.75),.78,360),((-.85,-.15,2.8),.80,360),((.1,-.75,2.65),.70,300),((.1,.7,2.8),.75,320),((.35,.1,4.05),.70,300)]:
    leaves((TX+c[0],TY+c[1],c[2]),r,n,.27,hexc('5E9F4A'),hexc('B5D65E'),(1,1,.88))
GRUPO=''
# camino
for i,(x,y) in enumerate([(-.70,-2.95),(-.52,-3.50),(-.72,-4.05),(-.45,-4.62),(-.62,-5.2)]):
    n=9; p=[((.36+random.uniform(-.05,.05))*math.cos(2*math.pi*k/n)*1.2,(.27+random.uniform(-.04,.04))*math.sin(2*math.pi*k/n)) for k in range(n)]
    add(prism(p,.12,r=.045,seg=3),'stone',vary(STONE*1.05,.07),T(x,y,.02)@R(math.pi/2,'X'),grad=.15)
# buzon: va en un modelo aparte, buzon.glb, con el pie en el origen y huesos para doblarse. En la casita esta en (2.15,-3.3)
GRUPO='buzon_'; BX,BY=0,0; TRAMOS=(.12,.31,.50,.69)
bm=rbox(.12,.12,.95,r=.03)
for k in range(1,16): bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,-.475+.95*k/16),plane_no=(0,0,1))
add(bm,'wood',WOOD,T(BX,BY,.45),grad=.3)
bm=prism(arch(.36,.40,10),.55,r=.03); add(bm,'metal',CORAL,T(BX,BY,.9),grad=.2)
add(ring(arch(.36,.40,10,grow=.025),arch(.36,.40,10,grow=-.03),.05,r=.01),'metal',TRIM,T(BX,BY-.27,.9)); add(ball(.03,1),'metal',GOLD,T(BX,BY-.30,1.10))
add(rbox(.03,.05,.26,r=.01),'metal',GOLD,T(BX+.20,BY+.05,1.22)); add(rbox(.03,.16,.11,r=.01),'metal',GOLD,T(BX+.20,BY-.02,1.31))
GRUPO=''

# ---------- abandonada: cojines de musgo en el tejado y la chimenea
MUSGO=[hexc('6F9440'),hexc('88A848'),hexc('5C7F3A')]
def cojin(p,n,r,alto=.42,sub=1):
    """Media bola irregular pegada a una superficie de normal n."""
    n=Vector(n).normalized(); o=Vector((ra.uniform(0,9),ra.uniform(0,9),0)); bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=sub,radius=1); M=n.to_track_quat('Z','Y').to_matrix().to_4x4()
    for v in bm.verts: k=1+.30*noise.noise(v.co*1.5+o); v.co=Vector((v.co.x*k*r,v.co.y*k*r,max(v.co.z,-.15)*k*r*alto))
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().z<-.10*r*alto and f.normal.z<-.5],context='FACES')
    add(bm,'musgo',MUSGO[ra.randrange(3)]*ra.uniform(.85,1.12),T(*p)@M@R(ra.uniform(0,6.28),'Z'),grad=.35)
def en_el_tejado(s,x,y,r,**k): sl=(rz(x+.02)-rz(max(x-.02,0)))/(.04 if x>.02 else .02+x); n=Vector((-sl*s,0,1)).normalized(); cojin(Vector((s*x,y,rz(x)+sag(y)))+n*.185,n,r,**k)
puestos=0
while puestos<120: # a manchas: donde hay, hay mucho
    s_,x,y=ra.choice((1,1,-1)),ra.uniform(.15,HX-.05),ra.uniform(-LY+.05,LY-.1)
    if noise.noise(Vector((s_*x*1.1+5,y*1.1,7.7)))+.22*(x/HX)<.08 or (s_>0 and abs(x-1.18)<.36 and abs(y-.75)<.36): continue
    en_el_tejado(s_,x,y,ra.uniform(.07,.21),sub=2 if puestos%4==0 else 1); puestos+=1
for i in range(20): y=ra.uniform(-LY,LY-.2); a=ra.uniform(-1.1,1.1); cojin((.205*math.sin(a),y,ZR+sag(y)+.08+.205*math.cos(a)),(math.sin(a),0,math.cos(a)),ra.uniform(.07,.17)) # cumbrera
for s_ in (1,-1): # por el borde de delante, y colgando del alero
    for i in range(13): x=ra.uniform(.15,HX); en_el_tejado(s_,x,-LY+ra.uniform(.0,.10),ra.uniform(.06,.13))
    for i in range(16): y=ra.uniform(-LY,LY-.4); l=ra.uniform(.06,.17); add(ball(1,1,(.035,.045,l)),'musgo',MUSGO[ra.randrange(3)]*ra.uniform(.8,1),T(s_*(HX+.13),y,rz(HX)+sag(y)+.03-l*.5),grad=.4)
for i in range(16): a=ra.uniform(0,6.28); d=.40*ra.uniform(.55,1); cojin((CX+max(min(d*1.3*math.cos(a),.38),-.38),CY+max(min(d*1.3*math.sin(a),.38),-.38),zt+.08),(0,0,1),ra.uniform(.07,.16)) # tapa de la chimenea
for i in range(15): x=ra.uniform(-.40,.40); l=ra.uniform(.05,.16); add(ball(1,1,(.04,.035,l)),'musgo',MUSGO[ra.randrange(3)]*ra.uniform(.8,1),T(*((CX+x,CY-.43,zt+.04-l*.6) if i%5<3 else (CX+(.43 if i%2 else -.43),CY+x,zt+.04-l*.6))),grad=.4)
for i in range(26): # repisas de los sillares, sobre todo abajo
    f=int(7*ra.random()**1.5); z=zb+f*.235+.10
    if ra.random()<.65: cojin((CX+ra.uniform(-.33,.33),CY-.35,z),(0,-1,.55),ra.uniform(.05,.11),alto=.6)
    else: cojin((CX+ra.choice((-.35,.35)),CY+ra.uniform(-.3,.3),z),(0,-.2,1),ra.uniform(.05,.10))
for i in range(12): a=ra.uniform(math.pi,2*math.pi); x,y=CX+.40*math.cos(a),CY+.40*math.sin(a); en_el_tejado(1,x,y,ra.uniform(.10,.18)) # al pie

# ---------- abandonada: arbustos crecidos contra las paredes
O1,O2=hexc('5C8A3E'),hexc('93B352')
def mata(p,d,size,c):
    tan=(d+Vector([ra.uniform(-.5,.5) for _ in range(3)])).normalized(); up=(Vector((ra.uniform(-.6,.6),-1,.6))).normalized(); lado=tan.cross(up).normalized(); up=lado.cross(tan); q=size*ra.uniform(.75,1.25)
    bm=bmesh.new(); v=[bm.verts.new(p+tan*q*b+lado*q*w_+up*q*u) for b,w_,u in ((0,0,0),(.30,-.34,.06),(.30,.34,.06),(.70,-.30,.05),(.70,.30,.05),(1.05,0,-.05))]
    for f in ((0,2,1),(1,2,4,3),(3,4,5)): bm.faces.new([v[k] for k in f])
    add(bm,'leaf',c*ra.uniform(.85,1.12),grad=0,normals=[Vector((ra.uniform(-.3,.3),-.55,.7)).normalized()[:]]*6)
def crecido(x,y,alto,ancho,fondo,varas):
    """Arbusto sin podar: bolas desiguales apiladas y varas que se escapan por arriba."""
    n=max(2,round(alto/.42))
    for i in range(n):
        t=i/(n-1); r=ancho*(1-.38*t)*ra.uniform(.88,1.1); leaves((x+ra.uniform(-.10,.10)*(1+t),y+ra.uniform(-.04,.04),r*.75+(alto-r*1.6)*t),r,int(230*r/.4),.150,O1,O2,(1,fondo/ancho,ra.uniform(.95,1.15)))
    for k in range(varas):
        a=ra.uniform(-.5,.5); l=ra.uniform(.28,.60); b=Vector((x+ra.uniform(-.6,.6)*ancho,y-ra.uniform(0,.12),alto*ra.uniform(.70,.92))); pt=[b+Vector((math.sin(a)*l*q+.10*a*q*q,-.06*q,math.cos(a)*l*q)) for q in (0,.35,.7,1)]
        add(tube(pt,[.012,.010,.008,.004],5),'leafblob',hexc('5A6B35'),grad=.1)
        for q in range(7): f=.15+.85*q/6; i=min(int(f*3),2); mata(pt[i].lerp(pt[i+1],f*3-i),Vector((.9 if q%2 else -.9,-.2,.55)),.115,O1*(1-f)+O2*f)
random.seed(41)
for q in ((-2.34,FY-.26,1.28,.36,.32,5),(1.92,FY-.22,1.78,.40,.34,6),(2.42,FY-.02,1.30,.36,.34,4),(1.02,FY-.42,.80,.34,.24,3),(.50,FY-.36,.62,.27,.22,2), # delante, sin tapar puerta, farol ni carta
          (-2.36,-.75,1.75,.38,.42,5),(-2.38,.15,1.35,.36,.44,4),(-2.36,1.05,1.90,.38,.42,5),(2.44,-.60,2.00,.42,.46,5),(2.42,.35,1.55,.40,.46,4),(2.44,1.25,2.05,.42,.44,5)): crecido(*q)

# ---------- a mallas de Blender
ROUGH=dict(musgo=1,chimenea=.9,brick=.95,plaster=.95,wood=.75,tile=.7,stone=.9,leaf=.85,leafblob=.9,petal=.7,glass=.25,metal=.45,glow=.6)
tris=0; arbol=bpy.data.objects.new('arbol',None); bpy.context.collection.objects.link(arbol); buzon=mastil.huesos(TRAMOS)
for name,P in PARTS.items():
    if name.startswith('puerta_'): P['v']=[tuple(np.array(v)-BISAGRA) for v in P['v']]
    me=bpy.data.meshes.new(name); me.from_pydata(P['v'],[],P['f']); me.update()
    N=np.zeros((len(P['v']),3))
    for pl in me.polygons: N[list(pl.vertices)]+=np.array(pl.normal)*pl.area   # normales ponderadas por area: planos limpios y bordes suaves
    if name in ('tile','brick','wood','stone','chimenea','metal','glass'): # fuera las caras de la casa que solo se verian desde atras o por debajo de las tejas
        casa=lambda c: abs(c.x)<2.95 and abs(c.y)<2.35
        F_=[list(pl.vertices) for pl in me.polygons if not (casa(pl.center) and (pl.normal.y>.55 or (name=='stone' and pl.center.y>1.5) or (name=='wood' and pl.center.y>1.92) or (name=='tile' and pl.normal.z<-.35 and pl.center.y>-1.45)))]
        us=sorted({i for f in F_ for i in f}); nu={k:i for i,k in enumerate(us)}
        P['v']=[P['v'][i] for i in us]; P['c']=[P['c'][i] for i in us]; P['n']=[P['n'][i] for i in us]; N=N[us]; me=bpy.data.meshes.new(name); me.from_pydata(P['v'],[],[[nu[i] for i in f] for f in F_]); me.update()
    ca=me.color_attributes.new('Col','FLOAT_COLOR','POINT'); ca.data.foreach_set('color',np.c_[np.clip(np.array(P['c']),0,1),np.ones(len(P['c']))].astype('f').ravel()); me.color_attributes.active_color=ca
    for i,q in enumerate(P['n']):
        if q is not None: N[i]=q
    N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
    me.polygons.foreach_set('use_smooth',[True]*len(me.polygons)); me.normals_split_custom_set_from_vertices(N.tolist())
    ob=bpy.data.objects.new(name,me); bpy.context.collection.objects.link(ob)
    if name.startswith('arbol_'): ob.parent=arbol
    if name.startswith('buzon_'):
        ob.parent=buzon; ob.modifiers.new('esqueleto','ARMATURE').object=buzon; grupos={b.name:ob.vertex_groups.new(name=b.name) for b in buzon.data.bones}
        for i,p in enumerate(P['v']):
            for b,x in mastil.peso(TRAMOS,p[2] if name=='buzon_wood' else 9).items(): grupos[b].add([i],x,'REPLACE')
    m=bpy.data.materials.new(name); 
    if not m.node_tree: m.use_nodes=True
    nt=m.node_tree; b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED'); at=nt.nodes.new('ShaderNodeVertexColor'); at.layer_name='Col'
    nt.links.new(at.outputs[0],b.inputs['Base Color']); b.inputs['Roughness'].default_value=ROUGH[name.removeprefix('arbol_').removeprefix('buzon_').removeprefix('puerta_')]
    if name in('glass','glow'): nt.links.new(at.outputs[0],b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=.55 if name=='glass' else 2.2
    me.materials.append(m); me.calc_loop_triangles(); k=len(me.loop_triangles); tris+=k; print('PIEZA',name,k)
print('TRIANGULOS',tris)
for nombre in ('casita','buzon','puerta'):
    for ob in bpy.data.objects: ob.select_set(nombre==('buzon' if ob==buzon else next((n for n in ('buzon','puerta') if ob.name.startswith(n+'_')),'casita')))
    bpy.ops.export_scene.gltf(filepath=OUT+f'/{nombre}.glb',use_selection=True,export_format='GLB',export_vertex_color='ACTIVE',export_normals=True,export_yup=True)
bpy.ops.wm.save_as_mainfile(filepath=OUT+'/casita.blend')

