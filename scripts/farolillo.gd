class_name Farolillo
extends SkeletonModifier3D
## El farolillo que el personaje saca, prende con el colmillo y vuelve a guardar. Mientras lo lleva, levanta el brazo por encima de la animación
## que haya, y el farolillo cuelga derecho de la mano. Cuándo se hace cada cosa se decide conectando señales en la escena.

## Ya alumbra, y el personaje se puede volver a mover.
signal encendido

const BRAZO := &"brazo.D"
const TORSO := &"torso"
const MANTO_ABIERTO := &"manto_abierto"

## Quien lo lleva, para que no se mueva mientras lo saca. Vacío si es de otro.
@export var jugador: Jugador
## En esta zona se llega con él ya encendido en la mano, sin sacarlo ni prenderlo.
@export var ya_encendido := false
## Lo que cuelga de la mano, con el asa en su origen. Mira hacia donde el personaje.
@export var farol: Node3D
@export var llama: Node3D
@export var luz: OmniLight3D
@export var chasquido: AudioStreamPlayer3D
## Hacia dónde apunta el brazo con el farolillo, respecto al cuerpo: +Z es delante, y -X, su derecha.
@export var brazo_hacia := Vector3(-1.0, -0.32, 0.8)
## Lo que se mueve el hombro, en metros del modelo, para que el brazo salga de debajo de la bufanda y no del cuello.
@export var hombro := Vector3(-0.03, -0.075, 0.03)
## La tela del manto, sus costuras y la piel del brazo. Se abren para dejarlo salir con una forma que añade fuentes/encapuchado/manto.py.
@export var manto: Array[MeshInstance3D] = []
## Parte del gesto en la que se abre el manto, antes de que el brazo empiece a subir. Si van a la vez, la manga atraviesa la tela.
@export_range(0.05, 0.95, 0.05) var antes_el_manto := 0.35
## Lo que hay del hombro a la mano, en metros del modelo.
@export_range(0.05, 1.0, 0.005, "suffix:m") var largo_del_brazo := 0.25
@export_range(0.05, 3.0, 0.05, "suffix:s") var al_sacarlo := 0.6
## Desde que lo tiene en alto hasta que prende. Es lo que tarda la llama en el sonido, en fuentes/sonidos/chasquido.py.
@export_range(0.0, 3.0, 0.01, "suffix:s") var al_prender := 0.42
## Lo que tarda la luz en abrirse del todo.
@export_range(0.05, 5.0, 0.05, "suffix:s") var al_abrirse := 1.1
@export_range(0.05, 3.0, 0.05, "suffix:s") var al_guardarlo := 0.45
## Parte de la luz que va y viene, como una llama.
@export_range(0.0, 1.0, 0.01) var parpadeo := 0.08

## De 0, con el brazo y el manto como estén, a 1, con el brazo en alto.
var _en_alto := 0.0:
	set(valor):
		_en_alto = valor
		for malla in manto:
			malla.set_blend_shape_value(malla.find_blend_shape_by_name(MANTO_ABIERTO), smoothstep(0.0, antes_el_manto, valor))
## De 0, apagado, a 1.
var _alumbra := 0.0
var _tiempo := 0.0
var _paso: Tween

@onready var _energia := luz.light_energy
@onready var _alcance := luz.omni_range


func _ready() -> void:
	farol.visible = ya_encendido
	_en_alto = 1.0 if ya_encendido else 0.0
	_alumbrar(_en_alto)


func _process(delta: float) -> void:
	_tiempo += delta
	if _alumbra > 0.0:
		var vaiven := 0.6 * sin(_tiempo * 9.0) + 0.4 * sin(_tiempo * 23.7)
		luz.light_energy = _energia * _alumbra * (1.0 + parpadeo * vaiven)
		llama.scale = Vector3(1.0, 1.0 + parpadeo * 2.0 * vaiven, 1.0) * minf(_alumbra * 2.0, 1.0)


## Se queda quieto mientras lo saca y lo prende.
func encender() -> void:
	if jugador:
		jugador.ocupar()
	farol.show()
	_empezar_de_nuevo()
	_paso.tween_property(self, ^"_en_alto", 1.0, al_sacarlo).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_paso.tween_callback(chasquido.play)
	_paso.tween_interval(al_prender)
	_paso.tween_method(_alumbrar, 0.0, 1.0, al_abrirse).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_paso.parallel().tween_callback(_ya_alumbra).set_delay(al_abrirse * 0.5)


## Si no lo llevaba, no pasa nada.
func guardar() -> void:
	if not farol.visible:
		return
	_empezar_de_nuevo()
	_paso.tween_method(_alumbrar, _alumbra, 0.0, al_guardarlo)
	_paso.parallel().tween_property(self, ^"_en_alto", 0.0, al_guardarlo)
	_paso.tween_callback(farol.hide)


func _ya_alumbra() -> void:
	if jugador:
		jugador.liberar()
	encendido.emit()


func _empezar_de_nuevo() -> void:
	if _paso:
		_paso.kill()
	_paso = create_tween()


func _alumbrar(cuanto: float) -> void:
	_alumbra = cuanto
	luz.visible = cuanto > 0.0
	llama.visible = cuanto > 0.0
	luz.light_energy = _energia * cuanto
	luz.omni_range = _alcance * lerpf(0.35, 1.0, cuanto)


func _process_modification_with_delta(_delta: float) -> void:
	if is_zero_approx(_en_alto):
		return
	var esqueleto := get_skeleton()
	var cuanto := smoothstep(antes_el_manto, 1.0, _en_alto)
	var brazo := esqueleto.find_bone(BRAZO)
	var pose := esqueleto.get_bone_global_pose(brazo)
	# El hueso va a lo largo de su Y.
	var torso := esqueleto.find_bone(TORSO)
	var gira_el_torso := esqueleto.get_bone_global_pose(torso).basis * esqueleto.get_bone_global_rest(torso).basis.inverse()
	var gira := Quaternion(pose.basis.y.normalized(), (gira_el_torso * brazo_hacia).normalized())
	pose.basis = Basis(Quaternion.IDENTITY.slerp(gira, cuanto)) * pose.basis
	pose.origin += gira_el_torso * hombro * cuanto
	esqueleto.set_bone_global_pose(brazo, pose)
	farol.position = pose.origin + pose.basis.y.normalized() * largo_del_brazo
