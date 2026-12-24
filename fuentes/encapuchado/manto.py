# Anade a encapuchado.glb la forma 'manto_abierto': el lado derecho de la capa se retira por encima del brazo, para llevar el farolillo.
# python3 fuentes/encapuchado/manto.py assets/encapuchado/encapuchado.glb  (hay que repetirlo cada vez que se genere con ropa.py)
# Es una deformacion del espacio, no de cada vertice: asi los hilos, parches y costuras van con la tela. No toca nada mas del modelo
import json,struct,sys
import numpy as np
NOMBRE='manto_abierto'
MALLAS=('capa','hilo','piel') # la tela, sus costuras y el brazo: en las tres hay tambien otras cosas
BORDE,ABIERTO=.44,1.62 # angulo del borde delantero, desde el frente: como esta y como queda
ARRIBA,ABAJO=.570,.512 # a que altura empieza a abrirse y desde cual esta abierto del todo: por debajo pasa el brazo
VUELO=.012 # lo que se ahueca la tela recogida
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def abre(p): # en ejes de glTF: x<0 es su derecha, y arriba, z delante
    x,y,z=p.T; z=(z+.012)/.86; r=np.hypot(x,z); a=np.arctan2(-x,z); s=np.clip((np.pi-a)/(np.pi-BORDE),0,1.1)*(a>0)
    k=1-ss(ABAJO,ARRIBA,y); a2=a+(ABIERTO-BORDE)*s**1.6*k; r2=r+VUELO*k*ss(.15,.6,s)
    return np.where((a>0)[:,None],np.stack([-r2*np.sin(a2),y,r2*np.cos(a2)*.86-.012],1),p)
HOMBRO,CODO=np.array([-.070,.562,-.004]),np.array([-.130,.426,.013]) # eje del brazo en reposo, de cuerpo.py
def encoge(p): # lo alto del brazo, dentro de la manga: al levantarlo asomaba la piel por el hombro
    d=CODO-HOMBRO; t=((p-HOMBRO)@d)/(d@d); return p+(HOMBRO+np.clip(t,.18,1)[:,None]*d-p)*(.75*(1-ss(.45,.95,t)))[:,None]
def lee(ruta):
    b=open(ruta,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; return json.loads(b[20:20+n]),bytearray(b[28+n:])
def lista(J,B,i):
    a=J['accessors'][i]; v=J['bufferViews'][a['bufferView']]; c={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]; t={5121:'u1',5123:'<u2',5125:'<u4',5126:'<f4'}[a['componentType']]
    return np.frombuffer(bytes(B),t,a['count']*c,v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,c)
def formas(J,B,malla):
    m=next(m for m in J['meshes'] if m['name']==malla); pr=m['primitives'][0]; a=pr['attributes']; p=lista(J,B,a['POSITION']).astype(float); n=lista(J,B,a['NORMAL']).astype(float)
    hu=[J['nodes'][i]['name'] for i in J['skins'][0]['joints']]; f,hueso=(encoge,'brazo.D') if malla=='piel' else (abre,'capa'); capa=np.array([h.startswith(hueso) for h in hu]); tela=(lista(J,B,a['WEIGHTS_0'])*capa[lista(J,B,a['JOINTS_0'])]).sum(1)>0 # lo que llevan esos huesos
    q=np.where(tela[:,None],f(p),p); e=1e-4; M=np.stack([(f(p+e*u)-f(p-e*u))/(2*e) for u in np.eye(3)],2) # la normal gira con la inversa traspuesta
    m2=np.einsum('nji,nj->ni',np.linalg.inv(M+1e-9*np.eye(3)),n); m2/=np.linalg.norm(m2,axis=1,keepdims=True); return m,pr,q-p,np.where(tela[:,None],m2-n,0)
if __name__=='__main__':
    J,B=lee(sys.argv[1])
    for malla in MALLAS:
        m,pr,dp,dn=formas(J,B,malla); t={}
        if 'targets' in pr: sys.exit('Ya tiene la forma: hay que partir del que genera ropa.py')
        for k,d in (('POSITION',dp),('NORMAL',dn)):
            d=d.astype('<f4'); B+=b'\0'*(-len(B)%4); J['bufferViews'].append(dict(buffer=0,byteOffset=len(B),byteLength=d.nbytes,target=34962)); B+=d.tobytes()
            J['accessors'].append(dict(bufferView=len(J['bufferViews'])-1,componentType=5126,count=len(d),type='VEC3',min=d.min(0).tolist(),max=d.max(0).tolist())); t[k]=len(J['accessors'])-1
        pr['targets']=[t]; m['weights']=[0.0]; m.setdefault('extras',{})['targetNames']=[NOMBRE]
        print(NOMBRE,'en',malla,(np.linalg.norm(dp,axis=1)>1e-6).sum(),'de',len(dp),'vertices, como mucho',np.linalg.norm(dp,axis=1).max().round(3),'m')
    J['buffers'][0]['byteLength']=len(B)
    j=json.dumps(J,separators=(',',':')).encode(); j+=b' '*(-len(j)%4); B+=b'\0'*(-len(B)%4)
    open(sys.argv[1],'wb').write(struct.pack('<4sII',b'glTF',2,28+len(j)+len(B))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(B),b'BIN\0')+bytes(B))
