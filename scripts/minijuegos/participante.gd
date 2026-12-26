class_name Participante
extends RefCounted
## Alguien que juega: una persona con su aparato, o un NPC. Solo son datos.

var nombre := ""
## Con lo que juega. Null si es un NPC.
var aparato: Aparato
## El equipo en el que quiere estar, 0 o 1, para cuando los haya.
var equipo := 0
## Con quién va: el equipo, o cada uno el suyo si van todos contra todos. Lo pone la partida.
var bando := 0
var distintivo: Distintivo


func es_persona() -> bool:
	return aparato != null
