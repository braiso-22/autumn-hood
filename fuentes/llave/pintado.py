# Acabado ilustrado de la imagen de la llave: python3 fuentes/llave/pintado.py llave_cruda.png llave.png [lado]
# Pinceladas que respetan los bordes (filtro de Kuwahara), sombras hacia el morado, luces calidas y un poco de destello.
import sys
import numpy as np, cv2
a=cv2.imread(sys.argv[1],cv2.IMREAD_UNCHANGED).astype(np.float32)/255; lado=int(sys.argv[3]) if len(sys.argv)>3 else a.shape[0]
alfa=a[...,3]; c=a[...,2::-1]
def suave(x,s): return cv2.GaussianBlur(x,(0,0),s)
# el color se extiende un poco por fuera de la silueta, para que ni el filtro ni la reduccion dejen un borde oscuro
def extiende(c,m,s): return np.where(m[...,None]>.999,c,suave(c*m[...,None],s)/np.maximum(suave(m,s),1e-4)[...,None])
c=extiende(c,alfa,3)
def kuwahara(c,r): # cada pixel toma el color medio del cuadrante mas liso de su alrededor
    lum=c@np.array([.3,.59,.11],np.float32); k=(r+1,r+1); suma=0; peso=0
    for x in (0,r):
        for y in (0,r):
            f=lambda q:cv2.boxFilter(q,-1,k,anchor=(x,y),borderType=cv2.BORDER_REFLECT); m=f(c); v=np.maximum(f(lum*lum)-f(lum)**2,0); w=1/(1e-5+v)**2; suma=suma+m*w[...,None]; peso=peso+w
    return suma/peso[...,None]
r=max(round(a.shape[0]/320),2); p=kuwahara(c,r); c=p*.75+c*.25
lum=(c@np.array([.3,.59,.11],np.float32))[...,None]
c=c+(np.array([.16,.06,.20],np.float32)-c)*.30*np.clip(1-lum/.30,0,1)          # sombras moradas, como la noche del juego
c=c+(np.array([1,.95,.74],np.float32)-c)*.55*np.clip((lum-.66)/.34,0,1)         # luces cremosas
t=np.clip(c,0,1); c=t*t*(3-2*t)*.45+t*.55; g=c.mean(2,keepdims=True); c=np.clip(g+(c-g)*.97,0,1)
brillo=np.clip(c-.80,0,1)*alfa[...,None]; c=np.clip(c+suave(brillo,a.shape[0]/110)*1.3+suave(brillo,a.shape[0]/40)*.7,0,1)
s=np.dstack([c[...,::-1]*alfa[...,None],alfa]); s=cv2.resize(s,(lado,lado),interpolation=cv2.INTER_AREA) if lado!=a.shape[0] else s
s[...,:3]=np.where(s[...,3:]>1e-4,s[...,:3]/np.maximum(s[...,3:],1e-4),0); cv2.imwrite(sys.argv[2],(np.clip(s,0,1)*255).round().astype(np.uint8))
