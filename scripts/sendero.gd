@tool
class_name Sendero
extends MeshInstance3D
## Cinta plana a lo largo de una curva, para los caminos que no van rectos. Su UV.x va de lado a lado, que es lo que mira el
## material de la tierra.

## Lo que se separan los cortes. En las curvas cerradas se nota si es mucho.
const PASO := 0.3

@export var recorrido: Path3D
## Con lo que se deshace por los bordes. La tierra ocupa bastante menos.
@export_range(0.5, 20.0, 0.1, "suffix:m") var ancho := 5.0


func _ready() -> void:
	_tender()
	if Engine.is_editor_hint():
		recorrido.curve_changed.connect(_tender)


func _tender() -> void:
	var curva := recorrido.curve
	var largo := curva.get_baked_length()
	var cortes := ceili(largo / PASO)
	var cinta := SurfaceTool.new()
	cinta.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in cortes + 1:
		var donde := largo * i / cortes
		var centro := curva.sample_baked(donde, true)
		var hacia := curva.sample_baked(minf(donde + 0.05, largo), true) - curva.sample_baked(maxf(donde - 0.05, 0.0), true)
		var lado := hacia.cross(Vector3.UP).normalized() * ancho / 2.0
		for hacia_la_derecha: float in [1.0, 0.0]: # en este orden mira hacia arriba
			cinta.set_normal(Vector3.UP)
			cinta.set_uv(Vector2(hacia_la_derecha, donde / ancho))
			cinta.add_vertex(centro + lado * (hacia_la_derecha * 2.0 - 1.0))
	mesh = cinta.commit()
