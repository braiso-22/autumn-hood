class_name BloqueDeHielo
extends Node3D
## El bloque en el que se queda metido quien recibe una bola de nieve. Se va rajando hasta que se rompe y lo suelta, y antes si aporrea la patada.

signal roto

const LADOS := 7
const TEMBLOR := 0.05
const GRIETA := &"grieta"
## Deslizándose más deprisa que esto, en metros por segundo, no se rompe aunque ya le toque, salvo que forcejee.
const AUN_RESBALA := 1.5

@export var malla: MeshInstance3D
@export var alto := 1.72
@export var radio := 0.55
@export_range(0.0, 5.0, 0.1, "suffix:s") var avisa := 0.8
@export_group("Forcejeo")
## Lo deprisa que se va el hielo mientras aporrea la patada: con 2, tarda la mitad.
@export_range(1.0, 5.0, 0.1) var forcejeando_va := 2.0
## Lo que cunde cada pulsación. Pulsando más a menudo que esto no va más rápido.
@export_range(0.05, 1.0, 0.01, "suffix:s") var dura_un_golpe := 0.3
@export_group("")
@export var se_hiela: AudioStreamPlayer3D
@export var se_raja: AudioStreamPlayer3D
@export var se_rompe: AudioStreamPlayer3D
@export var esquirlas: CPUParticles3D

## Lo que tarda en cerrarse alrededor de él, en segundos.
const SE_CIERRA := 0.12

var _jugador: Jugador
var _queda := 0.0
var _dura := 1.0
## Lo que le queda por cundir a la última pulsación.
var _forcejea := 0.0
var _sacudida := 0.0


func _ready() -> void:
	_jugador = get_parent()
	_jugador.forcejea.connect(_al_forcejear)
	var azar := RandomNumberGenerator.new()
	azar.randomize()
	malla.mesh = Prisma.malla(Prisma.irregular(LADOS, radio, 0.12, azar), alto, 0.1, 0.8)
	malla.position.y = alto
	malla.hide()


func encerrar(segundos: float) -> void:
	_queda = segundos
	_dura = segundos
	_forcejea = 0.0
	_jugador.congelar()
	malla.show()
	malla.scale = Vector3(1.3, 0.2, 1.3)
	create_tween().tween_property(malla, ^"scale", Vector3.ONE, SE_CIERRA).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	se_hiela.play()


## Le queda menos, pero no se rompe hasta el siguiente paso.
func resquebrajar(segundos: float) -> void:
	if _queda > 0.0:
		_queda = maxf(_queda - segundos, 0.001)
		esquirlas.restart()


## Se acabó, por lo que sea.
func romper() -> void:
	if _queda <= 0.0 and not malla.visible:
		return
	_queda = 0.0
	malla.hide()
	esquirlas.restart()
	se_rompe.play()
	_jugador.descongelar()
	roto.emit()


## Quien está dentro aporrea la patada.
func _al_forcejear() -> void:
	if _queda <= 0.0:
		return
	_forcejea = dura_un_golpe
	_sacudida = TEMBLOR
	se_raja.pitch_scale = lerpf(0.85, 1.3, _roto_ya()) * randf_range(0.95, 1.05)
	se_raja.play()


## De 0, recién helado, a 1, a punto de romperse.
func _roto_ya() -> float:
	return clampf(1.0 - _queda / _dura, 0.0, 1.0)


func _physics_process(delta: float) -> void:
	if _queda <= 0.0:
		return
	var forcejeando := _forcejea > 0.0
	_forcejea = maxf(_forcejea - delta, 0.0)
	_sacudida = move_toward(_sacudida, 0.0, delta * TEMBLOR / 0.12)
	_queda = maxf(_queda - delta * (forcejeando_va if forcejeando else 1.0), 0.001)
	if _queda <= 0.001 and (forcejeando or _jugador.velocity.length() < AUN_RESBALA):
		romper()
		return
	(malla.material_overlay as ShaderMaterial).set_shader_parameter(GRIETA, _roto_ya())
	var fuerza := maxf(_sacudida, TEMBLOR * (1.0 - _queda / avisa))
	malla.position = Vector3(randf_range(-fuerza, fuerza), alto, randf_range(-fuerza, fuerza))
