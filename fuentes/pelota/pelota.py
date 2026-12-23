# Genera la pelota de tela: blender -b --python fuentes/pelota/pelota.py -- carpeta_de_salida
# Retales cosidos a mano: la esfera se reparte entre unas semillas y cada una es un trozo de tela, abombado y hundido en las costuras
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','encapuchado'))
from nucleo import *
import bmesh
R=.20 # radio en metros; el de la forma de choque en escenas/pelota.tscn
TELAS=['8C3B2E','D08A2E','6E7338','C9B184','A8552B','4E332E','D9A441','7C4A5A','B96A35'] # granate, calabaza, oliva, crudo, teja, castano, mostaza, ciruela, naranja
HILO='E9DDBE'; rnd=random.Random(5)
# semillas repartidas y luego movidas, para que los retales salgan desiguales
SEM=[]
for i in range(len(TELAS)):
    z=1-2*(i+.5)/len(TELAS); a=i*2.39996; q=math.sqrt(1-z*z); SEM.append((Vector((q*math.cos(a),q*math.sin(a),z))+Vector([rnd.uniform(-.24,.24) for _ in range(3)])).normalized())
def al_borde(d,i): return min((SEM[i]-s).normalized().dot(d) for j,s in enumerate(SEM) if j!=i) # seno del angulo hasta la costura mas cercana
def bulto(d,hondo): # la rellenaron a mano: no es redonda del todo
    return d*R*(1+.030*noise.noise(d*1.7+Vector((3,1,7)))+.012*noise.noise(d*5)-hondo)
for i,s in enumerate(SEM):
    b=bmesh.new(); bmesh.ops.create_icosphere(b,subdivisions=5,radius=1)
    for j,o in enumerate(SEM):
        if j!=i: bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],dist=1e-5,plane_co=(0,0,0),plane_no=(o-s).normalized(),clear_outer=True)
    b.verts.ensure_lookup_table(); b.verts.index_update(); D=[v.co.normalized() for v in b.verts]; e1=s.orthogonal().normalized(); e1=Matrix.Rotation(rnd.uniform(0,6.28),3,s)@e1; e2=s.cross(e1)
    v,osc,uv=[],[],[]
    for d in D:
        h=max(al_borde(d,i),0); frunce=.012*math.exp(-h/.10)*noise.noise(d*22) # la tela se arruga junto al hilo
        v.append(bulto(d,.075*math.exp(-(h/.075)**2)+frunce)); osc.append(1-.50*math.exp(-(h/.045)**2)+.16*noise.noise(d*3+Vector((i,0,0)))); ang=d.angle(s); t=Vector((d.dot(e1),d.dot(e2))); t=t.normalized()*ang if t.length>1e-6 else t; uv.append((t.x*R+i*.37,t.y*R+i*.21))
    add('tela',v,[[q.index for q in f.verts] for f in b.faces],lin(TELAS[i]),uv,osc); b.free()
def puntada(d,cruza,sigue,largo,gordo,color): # un hilo que sale de una tela, salta la costura y entra en la otra
    P=[]
    for k in range(7): u=k/6*2-1; q=(d+cruza*(u*largo/2/R)).normalized(); P.append(bulto(q,.035)+q*(.0085*(1-u*u)-.006*abs(u)**3))
    v,f,uv=loft(P,[gordo*(.75+.25*math.sin(math.pi*k/6)) for k in range(7)],[gordo]*7,ref=sigue,seg=8); add('hilo',v,f,color*rnd.uniform(.82,1.05),uv)
n=0
for i in range(len(SEM)):
    for j in range(i+1,len(SEM)):
        eje=(SEM[j]-SEM[i]).normalized(); a=eje.orthogonal().normalized(); c=eje.cross(a); M=720; ok=[]
        for k in range(M): d=a*math.cos(2*math.pi*k/M)+c*math.sin(2*math.pi*k/M); m=d.dot(SEM[i]); ok.append(all(d.dot(s)<m-1e-6 for q,s in enumerate(SEM) if q not in (i,j)) and m>0)
        if not any(ok): continue
        ini=next(k for k in range(M) if ok[k] and not ok[k-1]); tramo=[k for k in range(ini,ini+M) if ok[k%M]]; tramo=tramo[:next((q for q in range(1,len(tramo)) if tramo[q]!=tramo[q-1]+1),len(tramo))]
        largo=len(tramo)/M*2*math.pi*R; N=max(1,round((largo-.016)/.031))
        for q in range(N):
            k=(tramo[0]+(q+.5+rnd.uniform(-.17,.17))/N*len(tramo))/M*2*math.pi; d=a*math.cos(k)+c*math.sin(k); s=a*-math.sin(k)+c*math.cos(k); w=rnd.uniform(-.42,.42); cr=(eje*math.cos(w)+s*math.sin(w)).normalized()
            puntada(d,cr,s,rnd.uniform(.034,.050),rnd.uniform(.0036,.0046),lin(HILO)); n+=1
            if rnd.random()<.12: w+=1.2; puntada(d,(eje*math.cos(w)+s*math.sin(w)).normalized(),s,.040,.0038,lin(HILO)) # alguna doble, de repaso
print('PUNTADAS',n); exporta('pelota')
