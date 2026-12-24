# Convierte las tomas de imagen_colmillo.py en un dibujo a tinta y acuarela, igual que el farolillo: python3 fuentes/escarabajo/acabado_colmillo.py carpeta_de_tomas carpeta_de_salida lado
import importlib.util, os, sys; sys.dont_write_bytecode=True
import numpy as np, cv2
donde=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','farolillo','acabado.py'); ficha=importlib.util.spec_from_file_location('del_farolillo',donde); tinta=importlib.util.module_from_spec(ficha); ficha.loader.exec_module(tinta)
ent,sal,lado=sys.argv[1],sys.argv[2],int(sys.argv[3]); c,a=tinta.farolillo(tinta.Camara(ent,'colmillo')); s=np.dstack([np.clip(c,0,1)[...,::-1]*a[...,None],a]).astype(np.float32)
s=cv2.resize(s,(lado,lado),interpolation=cv2.INTER_AREA); s[...,:3]=np.where(s[...,3:]>1e-4,s[...,:3]/np.maximum(s[...,3:],1e-4),0); cv2.imwrite(f'{sal}/colmillo.png',(np.clip(s,0,1)*255).round().astype(np.uint8))
