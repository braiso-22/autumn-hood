# Genera la mesa con sus dos taburetes, uno de cada hermano: blender -b --python fuentes/interior/mesa.py -- carpeta_de_salida
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carpintero import *
rnd=random.Random(11)
def pata(x,y,z0,z1,abre,r): tubo('madera',[(x+abre*x*.18,y+abre*y*.18,z0),(x,y,z1)],[r*.75,r],tono(OSCURA,rnd),10)
for k in range(4): caja('madera',(0,-.285+k*.19,.62),(1.12+rnd.uniform(-.02,.02),.183,.055),tono(MADERA,rnd,.14),.014)
for s in (-1,1): caja('madera',(s*.40,0,.575),(.07,.66,.05),OSCURA); caja('madera',(0,s*.27,.55),(.86,.04,.09),OSCURA)
for sx in (-1,1):
    for sy in (-1,1): pata(sx*.45,sy*.27,0,.59,.5,.045)
def taburete(x,y,a): # redondo, de tres patas
    torno('madera_x',x,y,[(.335,.15),(.342,.172),(.372,.176),(.382,.16),(.383,.02)],tono(CLARA,rnd))
    for k in range(3): t=math.radians(a+120*k); tubo('madera',[(x+.18*math.cos(t),y+.18*math.sin(t),0),(x+.10*math.cos(t),y+.10*math.sin(t),.345)],[.020,.026],OSCURA,9)
taburete(-.30,-.68,20); taburete(.34,-.62,70)
# lo que quedo encima: dos tazones, uno volcado, una vela gastada y un plato
torno('barro',-.32,-.12,[(.648,.045),(.655,.055),(.70,.085),(.725,.088),(.722,.078),(.67,.045)],lin('77736B')); torno('barro',.30,-.16,[(.648,.06),(.654,.10),(.668,.125),(.664,.105),(.656,.06)],CREMA)
torno('barro',.02,.12,[(.648,.055),(.656,.065),(.672,.068),(.668,.03)],BARRO); torno('cera',.02,.12,[(.664,.030),(.70,.027),(.715,.029),(.722,.020)],lin('B9B09C')); tubo('metal',[(.02,.12,.72),(.024,.12,.742)],.004,HIERRO*.4,6)
exporta('mesa')
