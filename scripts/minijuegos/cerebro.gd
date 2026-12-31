class_name Cerebro
extends RefCounted
## Lleva a un NPC. Cada poco mira lo que pasa y decide qué hace; en cada paso, lo intenta. Pulsa lo mismo que una persona: anda, corre y patea,
## con el mismo aguante. Lo que decide depende del juego.

## Desde donde el pie llega a algo, en metros.
const ALCANCE := 0.95
## Lo que se coloca por detrás de lo que va a patear.
const DETRAS := 0.6
## Lo que se aparta al rodear algo que tiene por el lado malo.
const RODEO := 1.1
## Más cerca que esto ya ha llegado.
const LLEGADA := 0.2
## Lo rápido que calcula que va, para adelantarse a lo que se mueve.
const RAPIDEZ := 5.0
## Lo que mira hacia delante para ver si algo le va a dar, en segundos.
const LO_VE_VENIR := 0.7
## Con menos sitio que este entre dos personajes, se separan.
const HOLGURA := 1.1

var _yo: Concursante
var _nivel: AjustesNpc
var _manejo: ManejoDeNpc
var _para_pensar := 0.0
var _para_patear := 0.0
## Lo que lleva junto a algo sin conseguir patearlo a gusto.
var _impaciente := 0.0
## Lo que se desvía la próxima patada.
var _desvio := 0.0
## De cada cosa que le viene, si le hace caso o no, por el número de cada una.
var _casos: Dictionary[int, bool] = {}

## Lo último que le venía y ya ha decidido si lo esquiva o no.
var _visto: ProyectilConDueno


func _init(yo: Concursante, nivel: AjustesNpc) -> void:
	_yo = yo
	_nivel = nivel
	_manejo = yo.jugador.manejo
	# Para que no piensen todos a la vez.
	_para_pensar = randf() * nivel.reaccion
	_apuntar_de_nuevo()


func avanzar(delta: float) -> void:
	_para_pensar -= delta
	_para_patear = maxf(_para_patear - delta, 0.0)
	if _para_pensar <= 0.0:
		_para_pensar = _nivel.reaccion * randf_range(0.8, 1.2)
		_pensar()
	_actuar(delta)


func parar() -> void:
	_manejo.hacia = Vector2.ZERO
	_manejo.corre = false


## Decide qué va a hacer.
func _pensar() -> void:
	pass


## Lo intenta. Se llama en cada paso.
func _actuar(_delta: float) -> void:
	pass


## Lo decide una sola vez por cada cosa: si no, a fuerza de mirar acabaría haciéndoles caso a todas.
func _hace_caso(cosa: Object, de_cada_una: float) -> bool:
	var cual := cosa.get_instance_id()
	if not _casos.has(cual):
		_casos[cual] = randf() < de_cada_una
	return _casos[cual]


func _aqui() -> Vector2:
	return _plano(_yo.sitio())


static func _plano(punto: Vector3) -> Vector2:
	return Vector2(punto.x, punto.z)


func _ir(donde: Vector2, corriendo: bool) -> void:
	var hacia := donde - _aqui()
	if hacia.length() < LLEGADA:
		parar()
		return
	# Al llegar frena un poco, para no pasarse.
	_manejo.hacia = hacia.normalized() * _nivel.ganas * clampf(hacia.length() / 0.5, 0.45, 1.0)
	_manejo.corre = corriendo and _con_fuelle()
	if _manejo.corre:
		_yo.jugador.pulsar_correr()


## Se aparta de quien tenga encima, sin dejar de ir a donde iba.
func _separarse(de_quienes: Array[Concursante]) -> void:
	for otro in de_quienes:
		if otro == _yo:
			continue
		var aparte := _aqui() - _plano(otro.sitio())
		if aparte.length() < HOLGURA and not aparte.is_zero_approx():
			_manejo.hacia = (_manejo.hacia + aparte.normalized() * (1.0 - aparte.length() / HOLGURA)).limit_length()


## Hacia dónde apartarse de lo que le va a dar, o cero si no le viene nada. De cada uno decide una sola vez si lo esquiva: si no, a fuerza de mirar
## acabaría esquivándolos todos.
func _esquivar(proyectiles: Array[ProyectilConDueno]) -> Vector2:
	for cada in proyectiles:
		if not cada.peligrosa_para(_yo):
			continue
		var hacia := _aqui() - _plano(cada.sitio())
		var velocidad := _plano(cada.velocidad())
		var rumbo := velocidad.normalized()
		var cerca := hacia.dot(rumbo)
		if cerca < 0.0 or cerca > velocidad.length() * LO_VE_VENIR or absf(hacia.dot(rumbo.orthogonal())) > 0.8:
			continue
		if cada == _visto:
			continue
		_visto = cada
		if randf() < _nivel.esquiva:
			var lado := rumbo.orthogonal()
			# Lo que tarda en pasar.
			_para_pensar = 0.35
			return lado if hacia.dot(lado) >= 0.0 else -lado
	return Vector2.ZERO


func _hasta_el(quien: Concursante) -> float:
	return _aqui().distance_to(_plano(quien.sitio()))


## Una vez que esprinta sigue hasta casi quedarse sin aguante.
func _con_fuelle() -> bool:
	var aguante := _yo.jugador.aguante
	return not aguante.cansado() and aguante.queda() > (0.12 if aguante.esprintando() else _nivel.guarda_aguante)


## Se pone detrás de algo y lo patea hacia un sitio. Devuelve si la ha dado.
func _patear_hacia(cosa: Vector2, velocidad: Vector2, meta: Vector2, fuerte: bool, delta: float) -> bool:
	var falta := _aqui().distance_to(cosa)
	var donde := cosa + velocidad * minf(falta / RAPIDEZ, 0.6)
	var apunta := (meta - donde).normalized().rotated(_desvio)
	var hacia := donde - _aqui()
	var alineado := hacia.normalized().dot(apunta)
	if falta < ALCANCE:
		_impaciente += delta
		if _para_patear <= 0.0 and (alineado > cos(_nivel.tolerancia) or _impaciente > _nivel.paciencia):
			return _patear(fuerte)
	else:
		_impaciente = maxf(_impaciente - delta * 0.5, 0.0)
	var detras := donde - apunta * DETRAS
	if alineado < 0.25 and falta < 2.5:
		var lado := apunta.orthogonal()
		detras = donde + lado * (RODEO if lado.dot(-hacia) >= 0.0 else -RODEO) - apunta * 0.4
	_ir(detras, falta > 2.2)
	return false


## La fuerte la da quieto y con la tecla de correr, así que primero se planta.
func _patear(fuerte: bool) -> bool:
	var jugador := _yo.jugador
	if fuerte and not jugador.aguante.cansado() and jugador.aguante.queda() > 0.15:
		_manejo.hacia = Vector2.ZERO
		_manejo.corre = true
		jugador.pulsar_correr()
		if not jugador.parado():
			return false
	jugador.patear()
	_para_patear = randf_range(_nivel.descanso.x, _nivel.descanso.y)
	_impaciente = 0.0
	_apuntar_de_nuevo()
	return true


func _apuntar_de_nuevo() -> void:
	_desvio = randf_range(-_nivel.desvio, _nivel.desvio)
