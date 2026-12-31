class_name Portero
extends AnimatableBody3D
## Castañito que va de lado a lado de la portería. Si le dan con la bellota se enfada: se para a protestar y luego sigue.
## No se le puede patear, así que no muere ni cuenta como maldad.

## Lo que se aparta del centro hacia cada lado.
@export_range(0.0, 10.0, 0.05, "suffix:m") var recorrido := 1.9
## Lo más rápido que va, por el centro. En los lados se da la vuelta despacio.
@export_range(0.1, 10.0, 0.05, "suffix:m/s") var rapidez := 2.2
## Tiene que dar tiempo a que caiga otra bellota y a chutarla: tarda unos 1,2 s en estar en el suelo.
@export_range(0.1, 10.0, 0.1, "suffix:s") var enfado := 2.5
@export var animacion: AnimationPlayer
@export var sonajero: AudioStreamPlayer3D
@export var golpe: AudioStreamPlayer3D
@export var cara: Cara

var _vuelta := 0.0
var _le_queda := 0.0

@onready var _centro := position


func _physics_process(delta: float) -> void:
	if enfadado():
		_le_queda -= delta
		if not enfadado():
			_calmarse()
		return
	_vuelta = fposmod(_vuelta + delta * rapidez / recorrido, TAU)
	position = _centro + basis.x.normalized() * recorrido * sin(_vuelta)


func enfadado() -> bool:
	return _le_queda > 0.0


## Darle otra vez mientras protesta no lo alarga: si no, bastaría con no dejar de darle.
func enfadarse() -> void:
	golpe.play()
	if enfadado():
		return
	_le_queda = enfado
	cara.gesto = Cara.Gesto.FURIOSO
	animacion.play(&"aviso", 0.1)
	sonajero.play()


func _calmarse() -> void:
	cara.gesto = Cara.Gesto.CONTENTO
	animacion.play(&"andar", 0.15)
	sonajero.stop()
