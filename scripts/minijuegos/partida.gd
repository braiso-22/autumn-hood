class_name Partida
extends RefCounted
## Reglas de lo que se puede jugar y con quién: hasta cuatro personas, o ninguna, y NPC para completar. No sabe nada de nodos, de pantallas ni del disco.

enum Cual { FUTBOL, BOMBAS, LLUVIA, HIELO }

const PERSONAS := 4
const EN_TOTAL := 6
const EQUIPOS := 2
## Los que juegan, contando a los NPC, al abrir la pantalla y al dejar de jugar en solitario.
const DE_SERIE := 4

var cual := Cual.FUTBOL
## Vale para todos menos el fútbol. Ese va siempre por equipos.
var bombas_por_equipos := false
var minutos := 2
var nivel := 1
var personas: Array[Participante] = []

var _ajustes: AjustesMinijuegos
var _npcs: Array[Participante] = []
var _cuantos_npcs := 0


func _init(ajustes: AjustesMinijuegos) -> void:
	_ajustes = ajustes
	var nombres := ajustes.nombres.duplicate()
	nombres.shuffle()
	for i in EN_TOTAL:
		var npc := Participante.new()
		npc.nombre = nombres[i % nombres.size()]
		_npcs.append(npc)
	poner_npcs(DE_SERIE)


func npcs() -> int:
	return _cuantos_npcs


func poner_npcs(cuantos: int) -> void:
	_cuantos_npcs = clampi(cuantos, 0, caben())


## Los NPC que caben con las personas que hay.
func caben() -> int:
	return EN_TOTAL - personas.size()


func por_equipos() -> bool:
	return cual == Cual.FUTBOL or (bombas_por_equipos and not en_solitario())


## Una persona y nadie más: a ver cuánto aguanta. Solo en la lluvia, que se puede jugar sin rivales.
func en_solitario() -> bool:
	return cual == Cual.LLUVIA and personas.size() == 1 and _cuantos_npcs == 0


## Se puede elegir jugar en solitario.
func cabe_en_solitario() -> bool:
	return cual == Cual.LLUVIA and personas.size() == 1


## Quita a los NPC, o los devuelve si no quedaba ninguno.
func jugar_en_solitario(solo: bool) -> void:
	if solo:
		poner_npcs(0)
	elif en_solitario():
		poner_npcs(DE_SERIE - personas.size())


## Si no, se juega hasta que solo quede un bando.
func a_tiempo() -> bool:
	return cual != Cual.LLUVIA and cual != Cual.HIELO


## Ocupa el sitio de un NPC, si hay alguno, y va al equipo con menos personas. Null si no cabe o ese aparato ya está.
func entrar(aparato: Aparato, nombre: String) -> Participante:
	if personas.size() == PERSONAS or personas.any(func(p: Participante) -> bool: return p.aparato.es_el_mismo(aparato)):
		return null
	var nueva := Participante.new()
	nueva.nombre = nombre
	nueva.aparato = aparato
	var en_el_segundo := personas.filter(func(p: Participante) -> bool: return p.equipo == 1).size()
	nueva.equipo = 1 if en_el_segundo < personas.size() - en_el_segundo else 0
	personas.append(nueva)
	poner_npcs(_cuantos_npcs - 1)
	return nueva


## Deja su sitio a un NPC. Si no queda nadie, juegan ellos solos.
func salir(persona: Participante) -> void:
	personas.erase(persona)
	poner_npcs(_cuantos_npcs + 1)


## Las personas y luego los NPC, cada uno con su bando y su distintivo. Los NPC van al equipo que menos gente tenga.
func todos() -> Array[Participante]:
	var juntos: Array[Participante] = personas.duplicate()
	juntos.append_array(_npcs.slice(0, _cuantos_npcs))
	var por_equipo: Array[int] = [0, 0]
	for i in juntos.size():
		var cada := juntos[i]
		if not por_equipos():
			cada.bando = i
		elif cada.es_persona():
			cada.bando = cada.equipo
		else:
			cada.bando = 1 if por_equipo[1] < por_equipo[0] else 0
		if por_equipos():
			por_equipo[cada.bando] += 1
		cada.distintivo = _ajustes.distintivos[cada.bando]
	return juntos


## Un distintivo por bando, en orden.
func bandos() -> Array[Distintivo]:
	return _ajustes.distintivos.slice(0, EQUIPOS if por_equipos() else personas.size() + _cuantos_npcs)


## Por qué no se puede empezar todavía. Vacío si se puede.
func lo_que_falta() -> String:
	var juntos := todos()
	if juntos.size() < 2 and not en_solitario():
		return "Hacen falta al menos dos"
	if por_equipos():
		for equipo in EQUIPOS:
			if not juntos.any(func(p: Participante) -> bool: return p.bando == equipo):
				return "No hay nadie en el equipo %s" % _ajustes.distintivos[equipo].nombre
	return ""
