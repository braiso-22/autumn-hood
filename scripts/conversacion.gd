class_name Conversacion
extends RefCounted
## Las reglas de hablar con un vecino: qué puede contestar ahora y qué se aprende. Se acuerda de lo que ya ha dicho.
## No sabe nada de nodos, de pantallas ni de cómo se entiende lo que se escribe.

var ficha: Ficha
var _memoria: Memoria
var _dadas: Array[Respuesta] = []
var _se_conocen := false


func _init(de_quien: Ficha, memoria: Memoria) -> void:
	ficha = de_quien
	_memoria = memoria


func saludar() -> Dialogo:
	var saludo := ficha.al_volver if _se_conocen else ficha.saludo
	_se_conocen = true
	return saludo


func posibles() -> Array[Respuesta]:
	return ficha.respuestas.filter(_vale)


func dar(respuesta: Respuesta) -> Dialogo:
	if not respuesta in _dadas:
		_dadas.append(respuesta)
	for hecho in respuesta.se_aprende:
		_memoria.apuntar(hecho)
	return respuesta.dialogo


func _vale(respuesta: Respuesta) -> bool:
	var pasada := not respuesta.ya_no_si.is_empty() and respuesta.ya_no_si.all(_memoria.sabe)
	return not pasada and respuesta.hace_falta.all(_memoria.sabe)


## Unas pocas para quien no escribe: primero las que aún no ha dado. Las de despedirse, no, que para eso siempre se puede ir.
func sugerencias(cuantas: int) -> Array[Respuesta]:
	var de_hablar := posibles().filter(func(r: Respuesta) -> bool: return not r.se_despide)
	var nuevas := de_hablar.filter(func(r: Respuesta) -> bool: return not r in _dadas)
	var repetidas := de_hablar.filter(func(r: Respuesta) -> bool: return r in _dadas)
	return (nuevas + repetidas).slice(0, cuantas)
