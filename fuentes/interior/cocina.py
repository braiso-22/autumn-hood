# Genera la cocina vieja de lena, apagada: blender -b --python fuentes/interior/cocina.py -- carpeta_de_salida
# El tubo sale por arriba y se mete en la pared, que queda en Y=.36
import os, sys; sys.dont_write_bytecode=True; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carpintero import *
rnd=random.Random(3); W,D=.52,.30; H=.70; OXIDO=lin('54443C')
caja('hierro',(0,0,.40),(2*W,2*D,.52),HIERRO,.03); caja('hierro',(0,0,.685),(2*W+.10,2*D+.09,.05),HIERRO*1.25,.018); caja('hierro',(0,0,.145),(2*W+.05,2*D+.05,.05),HIERRO*.8,.016)
for sx in (-1,1):
    for sy in (-1,1): tubo('hierro',[(sx*(W-.06),sy*(D-.05),.15),(sx*(W-.01),sy*(D-.02),.08),(sx*(W-.04),sy*(D-.03),0)],[.045,.036,.030],HIERRO*.8,9)
for x,r in ((-.27,.13),(.16,.105)): aro('hierro',(x,0,.711),r,.010,HIERRO*.6); aro('hierro',(x,0,.711),r*.55,.007,HIERRO*.6) # fuegos
def puerta(x,z,w,h,rejas): # con su bisagra, su tirador y a veces rejillas
    caja('hierro',(x,-D-.012,z),(w,.035,h),HIERRO*1.35,.014); caja('hierro',(x,-D-.03,z),(w-.07,.02,h-.07),HIERRO*1.1,.010)
    for s in (-1,1): caja('laton',(x-w/2+.01,-D-.03,z+s*h*.28),(.035,.03,.045),LATON*.7,.008)
    tubo('laton',[(x+w/2-.05,-D-.02,z+.05),(x+w/2-.05,-D-.075,z+.04),(x+w/2-.05,-D-.075,z-.04),(x+w/2-.05,-D-.02,z-.05)],.011,LATON,8)
    for k in range(rejas): caja('negro',(x-.03+(k-(rejas-1)/2)*.045,-D-.042,z),(.018,.008,h*.45),lin('08070A'),.003)
puerta(-.27,.50,.40,.22,5); puerta(-.27,.27,.40,.16,0); puerta(.22,.39,.46,.40,0)
aro('laton',(.20,-D-.045,.41),.055,.006,LATON,'Y'); caja('hierro',(.20,-D-.043,.41),(.085,.006,.010),LATON,.002,giro(35,'Y')) # termometro del horno
tubo('laton',[(-W-.02,-D-.07,.665),(W+.02,-D-.07,.665)],.013,LATON) # barra para los trapos
for x in (-W+.03,W-.03): tubo('laton',[(x,-D-.02,.665),(x,-D-.07,.665)],.011,LATON,8)
caja('trapo',(.30,-D-.088,.54),(.19,.014,.25),lin('8F8676'),.006); caja('trapo',(.30,-D-.092,.45),(.19,.010,.025),lin('6A6258'),.004); caja('trapo',(.30,-D-.07,.668),(.19,.052,.026),lin('8F8676'),.010)
# tubo con un codo, y sus juntas; manchas de oxido
tubo('hierro',[(.36,.12,.70),(.36,.12,1.30),(.36,.13,1.40),(.36,.19,1.48),(.36,.28,1.51),(.36,.46,1.51)],.075,[HIERRO*1.1][0],16)
for z in (.73,1.02,1.31): torno('hierro',.36,.12,[(z-.02,.082),(z-.012,.090),(z+.012,.090),(z+.02,.082)],OXIDO)
tubo('hierro',[(.36,.33,1.51),(.36,.355,1.51)],.125,OXIDO,18)
# un cazo grande y una tetera, frios
torno('hierro',-.27,.0,[(.715,.115),(.722,.135),(.84,.142),(.862,.150),(.866,.138),(.875,.137),(.895,.07),(.900,.02)],lin('45464A')); torno('laton',-.27,0,[(.898,.016),(.915,.022),(.928,.016)],LATON)
for s in (-1,1): aro('hierro',(-.27+s*.155,0,.82),.028,.008,lin('45464A'),'Y',12)
torno('cobre',.10,-.02,[(.712,.075),(.725,.098),(.78,.100),(.83,.070),(.845,.045),(.85,.020),(.866,.016)],lin('4C4642')); tubo('cobre',[(.18,-.06,.755),(.235,-.09,.80),(.255,-.10,.845)],[.022,.016,.012],lin('4C4642'))
tubo('cobre',[(.04,.02,.83),(.05,.01,.90),(.10,-.02,.935),(.15,-.05,.90),(.16,-.06,.82)],.008,OXIDO*.8,8)
# lena apilada al lado, sin gastar
for k,(x,z) in enumerate(((.665,.06),(.785,.06),(.725,.165))):
    r=rnd.uniform(.052,.060); tubo('madera',[(x,-.24+rnd.uniform(-.03,.02),z),(x+.004,0,z),(x,.22+rnd.uniform(-.02,.03),z)],r,tono(OSCURA,rnd,.2),9); torno_y=-.245
    v,f,uv=loft([V((x,-.275,z)),V((x,-.262,z))],[r*.8]*2,[r*.8]*2,seg=9); add('madera',v,f,CLARA*1.15,uv)
exporta('cocina')
