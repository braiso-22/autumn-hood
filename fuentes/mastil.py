# Los huesos de lo que se dobla al patearlo, como el buzon y los farolillos: una fila de abajo arriba. Lo de encima del todo va entero con el ultimo
import bpy
def huesos(alturas):
    """alturas: donde empieza cada tramo que se dobla. Debajo del primero no se mueve nada."""
    a=bpy.data.armatures.new('mastil'); rig=bpy.data.objects.new('mastil',a); bpy.context.collection.objects.link(rig); bpy.context.view_layer.objects.active=rig; bpy.ops.object.mode_set(mode='EDIT'); antes=None
    for n,z in [('pie',0.)]+[(f'tramo_{i+1}',z) for i,z in enumerate(alturas)]:
        b=a.edit_bones.new(n); b.head=(0,0,z); b.tail=(0,0,z+.1); b.parent=antes; antes=b
    bpy.ops.object.mode_set(mode='OBJECT'); return rig
def peso(alturas,z,ancho=.10):
    """Cuanto mueve cada hueso a un punto a esa altura. En cada articulacion se pasa poco a poco de uno a otro."""
    f=[max(0.,min(1.,(z-h)/ancho+.5)) for h in alturas]; f=[1.]+[t*t*(3-2*t) for t in f]+[0.]; n=['pie']+[f'tramo_{i+1}' for i in range(len(alturas))]
    return {n[i]:f[i]-f[i+1] for i in range(len(n)) if f[i]-f[i+1]>.001}
