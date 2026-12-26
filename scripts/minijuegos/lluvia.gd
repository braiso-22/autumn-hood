class_name Lluvia
extends JuegoConBombas
## Lluvia de bombas: explotan al poco de caer y no se pueden patear. Cada uno tiene unas vidas, y gana el último bando que quede en pie. Cada vez
## caen más seguidas, para que no se haga eterno.

@export_range(1, 9) var vidas := 3
## Cada cuánto cae una al empezar y cuando ya no puede ir más deprisa, en segundos.
@export var cada_cuanto := Vector2(1.5, 0.3)
## Lo que tarda en llegar a ese ritmo.
@export_range(1.0, 300.0, 1.0, "suffix:s") var hasta_lo_peor := 75.0
## Las veces, de cada una, que cae cerca de alguien y no en cualquier parte.
@export_range(0.0, 1.0, 0.01) var punteria := 0.55
## Lo que se desvía cuando va a por alguien.
@export_range(0.0, 5.0, 0.1, "suffix:m") var desvio := 1.6

var _marcador: MarcadorDeVidas
var _lleva := 0.0
var _para_otra := 0.0


func nuevo_marcador(bandos: int) -> Marcador:
	var de_quien: Array[int] = []
	de_quien.assign(concursantes.map(func(c: Concursante) -> int: return c.datos.bando))
	_marcador = MarcadorDeVidas.new(bandos, de_quien, vidas)
	_ensenar_vidas()
	return _marcador


func apremia() -> bool:
	return _lleva > hasta_lo_peor * 0.6


func _physics_process(delta: float) -> void:
	super(delta)
	if not _en_marcha:
		return
	_lleva += delta
	_para_otra -= delta
	if _para_otra <= 0.0:
		_para_otra = lerpf(cada_cuanto.x, cada_cuanto.y, minf(_lleva / hasta_lo_peor, 1.0))
		_tirar(_donde())


func _nuevo_cerebro(quien: Concursante, nivel: AjustesNpc) -> Cerebro:
	return CerebroDeLluvia.new(quien, nivel, self)


## Dentro del claro siempre, aunque vaya a por alguien que esté en el borde.
func _donde() -> Vector3:
	if randf() > punteria:
		return _al_azar()
	var en_pie := concursantes.filter(func(c: Concursante) -> bool: return not c.fuera())
	var suyo: Vector3 = (en_pie.pick_random() as Concursante).sitio()
	var punto := Vector2(suyo.x, suyo.z) + Vector2.RIGHT.rotated(randf() * TAU) * randf() * desvio
	punto = (punto / claro).limit_length() * claro
	return Vector3(punto.x, 0.0, punto.y)


func _al_pillar(a_quienes: Array[Concursante]) -> void:
	var cuales: Array[int] = []
	cuales.assign(a_quienes.map(func(c: Concursante) -> int: return concursantes.find(c)))
	if _marcador.empatarian(cuales):
		novedad.emit("¡A la vez! Esa no cuenta")
		return
	var caen: Array[String] = []
	for cual in _marcador.quitar_vida(cuales):
		concursantes[cual].retirarse()
		caen.append(concursantes[cual].datos.nombre)
	_ensenar_vidas()
	var quienes := " y ".join([", ".join(caen.slice(0, -1)), caen[-1]]) if caen.size() > 1 else "".join(caen)
	novedad.emit("" if caen.is_empty() else "%s %s fuera" % [quienes, "se quedan" if caen.size() > 1 else "se queda"])


func _ensenar_vidas() -> void:
	for i in concursantes.size():
		concursantes[i].vidas = _marcador.vidas(i)
