# trama.png: arpillera de 16x16 hebras irregulares (RG normal, B altura)
import bpy, sys, numpy as np
OUT=sys.argv[-1]; N=1024; n=16; rng=np.random.default_rng(4); a=(np.arange(N)+.5)/N*n; U,V=np.meshgrid(a,a); h=np.zeros((N,N))
def hebras(U,V,fase):
    g=rng.uniform(.36,.50,n); off=rng.uniform(-.07,.07,n); alt=rng.uniform(-.12,.08,n); k1=rng.integers(1,5,n); p1=rng.uniform(0,6.28,n); out=np.zeros_like(U)
    for q in (-1,0,1):
        i=np.floor(U).astype(int)+q; j=i%n; w=g[j]*(1+.14*np.sin(2*np.pi*V/n*k1[j]*3+p1[j])); c=i+.5+off[j]+.05*np.sin(2*np.pi*V/n*k1[j]+p1[j]); d=(U-c)/w
        out=np.maximum(out,np.sqrt(np.clip(1-d*d,0,1))*(.62+alt[j]+.38*np.cos(np.pi*(V-.5+(i+fase)))*1.0+.05*np.sin(14*d+V*9)))
    return out
h=np.clip(np.maximum(hebras(U,V,0),hebras(V,U,1)),0,1)
gx=(np.roll(h,-1,1)-np.roll(h,1,1))*N/n/2; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*N/n/2; k=.30; l=np.sqrt(1+(k*gx)**2+(k*gy)**2)
im=bpy.data.images.new('trama',N,N); im.colorspace_settings.name='Non-Color'; im.pixels.foreach_set(np.dstack([.5-.5*k*gx/l,.5-.5*k*gy/l,h,np.ones_like(h)]).astype('f').ravel()); im.filepath_raw=OUT+'/trama.png'; im.file_format='PNG'; im.save()
