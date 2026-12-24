# Dibuja la carta de la puerta, a tinta y acuarela como la llave: python3 fuentes/carta/carta.py salida.png [lado]
# La misma imagen se ve en grande al cogerla y en pequeno pegada a la puerta. Para cambiar el mensaje, cambiar TEXTO y FIRMA.
import sys, os
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','llave'))
from acabados import suave, paso, hexc, engorda
TEXTO=['He tenido que','marcharme. Las llaves','andarán por aquí.','Puedes jugar con la','pelota mientras no','vuelvo, pero no te','pases corriendo.']; PARRAFO=3; FIRMA='Norma' # PARRAFO: linea en la que empieza el segundo. Cada linea tiene mas abajo su sangria y su giro
LETRA='/System/Library/Fonts/Supplemental/Bradley Hand Bold.ttf'
N=2560; SALIDA=int(sys.argv[2]) if len(sys.argv)>2 else 1280; az=np.random.default_rng(11)
Y,X=np.mgrid[0:N,0:N].astype(np.float32); TINTA=hexc('33190F')
def ruido(s): r=suave(az.standard_normal((N,N)).astype(np.float32),s) if s<40 else cv2.resize(suave(az.standard_normal((N//16,N//16)).astype(np.float32),s/16),(N,N),interpolation=cv2.INTER_CUBIC); return (r-r.mean())/r.std()
def forma(p): m=np.zeros((N,N),np.uint8); cv2.fillPoly(m,[np.round(np.array(p)*16).astype(np.int32)],255,cv2.LINE_AA,4); return m.astype(np.float32)/255
def une(c,color,m): return c*(1-m[...,None])+(color if isinstance(color,np.ndarray) and color.ndim==3 else np.asarray(color,np.float32))*m[...,None]
def borde(a,b,pasos,tiembla): # lado de papel, con el pulso de una mano
    t=np.linspace(0,1,pasos,endpoint=False); a,b=np.array(a,float),np.array(b,float); n=np.array([-(b-a)[1],(b-a)[0]])/np.linalg.norm(b-a); d=np.convolve(az.normal(0,1,pasos+8),np.ones(9)/9,'valid')*tiembla*np.sin(np.pi*t); return [tuple(a+(b-a)*k+n*q) for k,q in zip(t,d)]

# ---------- papel: cuartilla con la esquina de abajo a la derecha levantada
x0,x1,y0,y1=430,2130,330,2330; E=330
C=[(x0,y0),(x1,y0+14),(x1+16,y1-E),(x1-E*.92,y1+6),(x0-14,y1-8)]
hoja=forma(sum([borde(C[i],C[(i+1)%5],60,9) for i in range(5)],[]))
u=(X-x0)/(x1-x0); v=(Y-y0)/(y1-y0); mancha=ruido(150)*.6+ruido(42)*.4
c=np.broadcast_to(hexc('F3E3BE'),(N,N,3)).copy(); c=une(c,hexc('E2BF86'),np.clip(paso(np.maximum(abs(u-.5),abs(v-.5))+.028*mancha,.36,.55)*.75,0,1)) # cantos tostados
c*=(1+.026*mancha+.014*ruido(2.2))[...,None]
for k,(donde,ancho) in enumerate([(1/3,.055),(2/3,.055)]): # doblada en tres: cada pliegue tiene un lado en luz y otro en sombra
    d=v-donde-.004*np.sin(u*5+k*2); c=une(c,hexc('B98A55'),np.clip(1-d/ancho,0,1)*(d>0)*.42); c=une(c,hexc('FFF8E2'),np.clip(1+d/ancho,0,1)*(d<=0)*.70); c=une(c,TINTA,np.exp(-(d*(y1-y0)/2.6)**2)*.38)
g=paso(u*.7+v*.5,.75,1.25); c=une(c,hexc('B7845A'),g*.30) # sombra general hacia abajo a la derecha

# ---------- mensaje manuscrito, con el pulso de la pluma y algun borron
im=Image.new('L',(N,N),0); d=ImageDraw.Draw(im); f=ImageFont.truetype(LETRA,146)
for i,l in enumerate(TEXTO):
    a=Image.new('L',(N,420),0); ImageDraw.Draw(a).text((x0+130+(0,26,14,8,34,20,12)[i],60),l,font=f,fill=255,stroke_width=2,stroke_fill=255); a=a.rotate((1.3,.7,1.5,.9,1.4,.8,1.2)[i],resample=Image.BICUBIC,center=(x0+130,170)); im.paste(255,(0,440+i*182+(60 if i>=PARRAFO else 0)),a)
# firma, un poco mas grande y cuesta arriba, con una hoja de arce como la de la llave de rubrica
a=Image.new('L',(N,N),0); ImageDraw.Draw(a).text((1090,1885),FIRMA,font=ImageFont.truetype(LETRA,215),fill=255,stroke_width=3,stroke_fill=255); im.paste(255,(0,0),a.rotate(4,resample=Image.BICUBIC,center=(1090,2035)))
sys_hoja=[(0,-.30),(.24,-.20),(.52,-.36),(.52,-.15),(.95,-.12),(.70,.12),(.82,.26),(1.20,.56),(.84,.56),(.80,.80),(.46,.55),(.36,.62),(.48,1.02),(.25,.98),(0,1.50)]; h=sys_hoja+[(-a,b) for a,b in sys_hoja[-2:0:-1]]
gx,gy,e,r=900,2070,112,.30; gira=lambda a,b:(gx+e*(a*np.cos(r)+b*np.sin(r)),gy-e*(b*np.cos(r)-a*np.sin(r))); ph=[gira(*q) for q in h]; d.line(ph+ph[:2],fill=255,width=11,joint='curve')
for a,b in [((0,-.75),(0,1.15)),((0,-.2),(.85,.42)),((0,-.2),(-.85,.42)),((0,-.22),(.62,-.1)),((0,-.22),(-.62,-.1))]: d.line([gira(*a),gira(*b)],fill=255,width=9)
t=np.asarray(im,np.float32)/255; dx=(3.2*ruido(26)).astype(np.float32); dy=(3.2*ruido(26)).astype(np.float32); t=cv2.remap(t,X+dx,Y+dy,cv2.INTER_LINEAR); t=paso(suave(t,2.2)+.05*ruido(9),.30,.62)
escrito=t*np.clip(.90+.07*ruido(30),.66,1); c=une(c,hexc('F0C9A0'),suave(t,9)*.22); c=une(c,hexc('2B1A3A'),escrito)
manos=ImageDraw.Draw(q:=Image.new('L',(N,N),0)); [manos.ellipse((x-s,y-s,x+s,y+s),fill=255) for x,y,s in ((1730,1690,13),(1767,1730,7),(690,1905,9))]; c=une(c,hexc('2B1A3A'),suave(np.asarray(q,np.float32)/255,1.5)*.85)

# ---------- esquina levantada: el reves del papel y la sombra que echa
P=[(x1+16,y1-E),(x1-E*.92,y1+6),(x1-E*.70,y1-E*.80)]; arco=lambda a,b,q:[tuple((1-t)**2*np.array(a)+2*t*(1-t)*np.array(q)+t*t*np.array(b)) for t in np.linspace(0,1,30,endpoint=False)]
vuelta=forma(borde(P[0],P[1],40,3)+arco(P[1],P[2],(P[1][0]+70,P[2][1]+90))+arco(P[2],P[0],(P[2][0]+90,P[0][1]+70))); echa=np.roll(suave(vuelta,26),(-20,-26),(0,1)); c=une(c,hexc('7A4B32'),np.clip(echa*.85,0,1)*(1-vuelta)*hoja)
k=((X-P[2][0])*(1)+(Y-P[2][1])*(1))/(E*1.1); rev=np.broadcast_to(hexc('E8CD98'),(N,N,3)).copy(); rev=une(rev,hexc('FFF6DC'),np.exp(-((k-.34)/.16)**2)*.9); rev=une(rev,hexc('A8764A'),paso(k,.52,1.0)*.75); c=une(c,rev*(1+.02*mancha)[...,None],vuelta)

# ---------- tinta: contorno, canto de la esquina y rayado de las sombras
cubre=np.maximum(hoja,vuelta); fuera=engorda(cubre,17)*(1-paso(cubre,.3,.7)); canto=engorda(1-cubre,5)*(cubre>.5); esq=engorda(vuelta,5)*(1-paso(vuelta,.3,.7)); esq=np.maximum(esq,engorda(1-vuelta,4)*(vuelta>.5))
raya=paso(abs(((X*.55+Y+ruido(32)*5)/19)%1-.5),.35,.43); somb=np.maximum(paso(g,.55,1.0)*.55*(1-vuelta),np.maximum(paso(echa,.25,.7)*(1-vuelta)*.7,vuelta*paso(k,.62,.95)*.7)); linea=np.maximum.reduce([fuera,canto,esq*(cubre>.5),raya*somb*.62])*np.clip(.97+.05*ruido(26),.8,1)
c=une(c,TINTA,np.clip(linea,0,1)); a=np.maximum(cubre,fuera)

# ---------- celo: tiras translucidas con los extremos en sierra
def celo(cx,cy,largo,ancho,ang):
    global c,a
    s,o=np.sin(ang),np.cos(ang); q=lambda p,w:(cx+p*o-w*s,cy+p*s+w*o); L,W=largo/2,ancho/2; D=9; ws=np.linspace(-W,W,2*D+1); ex=[q(L+(20 if i%2 else 0),w) for i,w in enumerate(ws)]+[q(-L-(20 if i%2 else 0),w) for i,w in enumerate(ws[::-1])]
    m=forma(ex); p=(X-cx)*o+(Y-cy)*s; w=-(X-cx)*s+(Y-cy)*o; col=np.broadcast_to(hexc('F2DFA6'),(N,N,3)).copy(); col=une(col,hexc('FFFCEB'),np.clip(paso(abs(((p+w*.5)/150)%1-.5),.36,.46)*.6+np.exp(-((w+W*.45)/(W*.16))**2)*.75,0,1)); col=une(col,hexc('C79F5C'),paso(abs(w)/W,.72,1)*.5)
    pinta=m*.72; A=pinta+a*(1-pinta); c=(col*pinta[...,None]+c*(a*(1-pinta))[...,None])/np.maximum(A,1e-4)[...,None]; a=A; b=np.maximum(engorda(m,7)*(1-paso(m,.3,.7)),engorda(1-m,3)*(m>.5))*.9; A=b+a*(1-b); c=(TINTA*b[...,None]+c*(a*(1-b))[...,None])/np.maximum(A,1e-4)[...,None]; a=A
celo(520,400,520,170,-.76); celo(2050,415,520,170,.80)

# ---------- la hoja queda un poco torcida y se reduce
M=cv2.getRotationMatrix2D((N/2,N/2),4.5,.97); s=np.dstack([np.clip(c,0,1)[...,::-1]*a[...,None],a]).astype(np.float32); s=cv2.warpAffine(s,M,(N,N),flags=cv2.INTER_CUBIC); s=np.clip(cv2.resize(s,(SALIDA,SALIDA),interpolation=cv2.INTER_AREA),0,1)
s[...,:3]=np.where(s[...,3:]>1e-3,s[...,:3]/np.maximum(s[...,3:],1e-3),0); cv2.imwrite(sys.argv[1],(np.clip(s,0,1)*255).round().astype(np.uint8))
