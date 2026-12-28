class_name PanelFinal
extends PanelContainer
## Quién ha ganado, cómo han quedado todos y qué se hace ahora.

signal revancha
signal cambiar
signal al_menu

## Lo que tarda en hacer caso, para que no lo elija quien aún estaba corriendo o pateando.
const SIN_QUERER := 1.1

@onready var _emblema: Emblema = %Emblema
@onready var _titulo: Label = %Titulo
@onready var _filas: VBoxContainer = %Filas
@onready var _molde: HBoxContainer = %FilaMolde
@onready var _revancha: Button = %Revancha
@onready var _cambiar: Button = %Cambiar
@onready var _al_menu: Button = %AlMenu


func _ready() -> void:
	hide()
	_molde.hide()
	_revancha.pressed.connect(revancha.emit)
	_cambiar.pressed.connect(cambiar.emit)
	_al_menu.pressed.connect(al_menu.emit)


func abrir(marcador: Marcador, bandos: Array[Distintivo], quienes: Array[Participante], por_equipos: bool) -> void:
	var gana := marcador.gana()
	_emblema.distintivo = bandos[gana]
	_titulo.text = "¡Gana el equipo %s!" % bandos[gana].nombre if por_equipos else "¡Gana %s!" % _nombres(quienes, gana)
	for bando in marcador.clasificacion():
		_nueva_fila(bandos[bando], _nombres(quienes, bando), str(marcador.puntos(bando)))
	_aparecer()


## Lo que ha aguantado uno solo, y el récord de antes de empezar: cero si no había.
func abrir_en_solitario(quien: Participante, tiempo: float, antes: float, es_record: bool) -> void:
	_emblema.distintivo = quien.distintivo
	_titulo.text = "¡Nuevo récord!" if es_record else "¡Buen intento, %s!" % quien.nombre
	_nueva_fila(null, "Has aguantado", RecordDeLluvia.en_texto(tiempo))
	if antes > 0.0:
		_nueva_fila(null, "El récord de antes" if es_record else "Tu récord", RecordDeLluvia.en_texto(antes))
	_aparecer()


## Sin distintivo si no es de ningún bando.
func _nueva_fila(distintivo: Distintivo, nombre: String, cuanto: String) -> void:
	var fila: HBoxContainer = _molde.duplicate()
	fila.show()
	var emblema: Emblema = fila.get_node(^"Emblema")
	emblema.distintivo = distintivo
	emblema.visible = distintivo != null
	(fila.get_node(^"Nombres") as Label).text = nombre
	(fila.get_node(^"Puntos") as Label).text = cuanto
	_filas.add_child(fila)


func _aparecer() -> void:
	var botones: Array[Button] = [_revancha, _cambiar, _al_menu]
	for boton in botones:
		boton.disabled = true
	modulate.a = 0.0
	show()
	var paso := create_tween()
	paso.tween_property(self, ^"modulate:a", 1.0, 0.4)
	paso.tween_interval(SIN_QUERER - 0.4)
	await paso.finished
	for boton in botones:
		boton.disabled = false
	_revancha.grab_focus()


func _nombres(quienes: Array[Participante], bando: int) -> String:
	return ", ".join(quienes.filter(func(p: Participante) -> bool: return p.bando == bando).map(func(p: Participante) -> String: return p.nombre))
