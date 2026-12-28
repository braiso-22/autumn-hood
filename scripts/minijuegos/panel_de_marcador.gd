class_name PanelDeMarcador
extends PanelContainer
## El tiempo que queda y los puntos de cada bando, con su distintivo.

const APRETANDO := Color(0.76, 0.2, 0.12)

@onready var _fila: HBoxContainer = %Fila
@onready var _reloj: Label = %Reloj
@onready var _molde: HBoxContainer = %Molde
@onready var _record: Label = %Record

var _marcador: Marcador
var _cifras: Array[Label] = []


func preparar(marcador: Marcador, bandos: Array[Distintivo]) -> void:
	_marcador = marcador
	_molde.hide()
	_record.hide()
	for bando in bandos.size():
		var ficha: HBoxContainer = _molde.duplicate()
		ficha.show()
		(ficha.get_node(^"Emblema") as Emblema).distintivo = bandos[bando]
		_cifras.append(ficha.get_node(^"Puntos"))
		_fila.add_child(ficha)
	# Con dos, el reloj queda en medio.
	if bandos.size() == 2:
		_fila.move_child(_reloj, _fila.get_child_count() - 2)
		var ultima := _fila.get_child(-1)
		ultima.move_child(ultima.get_node(^"Puntos"), 0)
	marcador.cambiado.connect(_contar)
	_contar()


## Con el tiempo cumplido y empate, lo que se diga.
func poner_tiempo(segundos: float, prorroga := "") -> void:
	var quedan := ceili(segundos)
	@warning_ignore("integer_division")
	_reloj.text = prorroga if quedan <= 0 and prorroga else "%d:%02d" % [quedan / 60, quedan % 60]
	_reloj.modulate = Color.WHITE
	if quedan <= 10:
		_reloj.add_theme_color_override(&"font_color", APRETANDO)


## Lo que se lleva jugado, cuando no hay tope.
func poner_lo_que_va(segundos: float) -> void:
	var van := floori(segundos)
	@warning_ignore("integer_division")
	_reloj.text = "%d:%02d" % [van / 60, van % 60]


## El tiempo que hay que batir, detrás de todo.
func poner_record(texto: String) -> void:
	_record.text = "Récord %s" % texto
	_record.show()
	_fila.move_child(_record, -1)


func _contar() -> void:
	for bando in _cifras.size():
		var antes := _cifras[bando].text
		_cifras[bando].text = str(_marcador.puntos(bando))
		if antes != _cifras[bando].text and not antes.is_empty():
			_saltar(_cifras[bando])


func _saltar(cifra: Label) -> void:
	cifra.pivot_offset = cifra.size / 2.0
	cifra.scale = Vector2.ONE * 1.9
	create_tween().tween_property(cifra, ^"scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
