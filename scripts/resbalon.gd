class_name Resbalon
extends RefCounted
## Lo que hace el personaje al chocar andando: sigue por el costado sin perder rapidez.
## De frente se para, salvo contra un borde del escenario: ahí busca por dónde salir.
## Las velocidades son por el suelo: la «y» es la Z del mundo.

## Por debajo de esta velocidad no hay nada que desviar.
const QUIETO := 0.1
## Lo que se mira por delante de donde se va a llegar en este paso, en metros. Así se desvía antes de tocar.
const ANTES_DE_TOCAR := 0.03
## Con más inclinación que esta, la normal es de un suelo y no de una pared.
const SUELO := 0.7
## Buscando la salida de un borde no baja de esta parte de la rapidez.
const RAPIDEZ_AL_SALIR := 0.8
## Más de lado que esto ya no va de frente contra el borde. De 0, de frente, a 1, rozando.
const DE_LADO := 0.75
## Si por el lado elegido hay que volver atrás más que esto, no había salida: era un hueco.
const VUELTA_ATRAS := 0.6
## Cada cuánto se mira si se pasa, y lo que tiene que haber libre por delante, en metros.
const SALTO := 0.3
const LIBRE := 0.8
const PASO_ATRAS := 0.4
## Lo que tarda en olvidar el lado elegido desde que no toca nada, en segundos.
const OLVIDO := 0.25

var _cuerpo: CharacterBody3D
var _ajustes: AjustesJugador
## La velocidad que quería llevar en el último paso, sin contar el choque.
var _querida := Vector2.ZERO
var _resbala := false
## Ha dado al menos un paso desde la última vez que se olvidó de todo.
var _vale := false
var _rumbo := Vector2.ZERO
## Por dónde sale del borde: 1 o -1, o 0 si no lo ha elegido.
var _lado := 0.0
var _sin_salida := false
var _sin_tocar := 0.0


func _init(cuerpo: CharacterBody3D, ajustes: AjustesJugador) -> void:
	_cuerpo = cuerpo
	_ajustes = ajustes


## La velocidad de la que parte este paso. Si algo lo ha frenado, la que quería llevar, para que el choque no se vaya acumulando.
func de_partida() -> Vector2:
	if _vale and (_resbala or _cuerpo.is_on_wall()):
		return _querida
	return Vector2(_cuerpo.velocity.x, _cuerpo.velocity.z)


func resbalando() -> bool:
	return _resbala


## Se para, lo empujan o aparece en otro sitio: lo que quería llevar ya no cuenta.
func olvidar() -> void:
	_vale = false
	_resbala = false
	_soltar_lado()


## Hacia dónde ir para seguir la velocidad que quiere llevar, con lo que tiene por delante.
func desviar(querida: Vector2, delta: float) -> Vector2:
	var desviada := _desviada(querida, delta)
	_querida = querida
	_vale = true
	_resbala = desviada != querida
	return desviada


func _desviada(querida: Vector2, delta: float) -> Vector2:
	if querida.length() < QUIETO:
		return querida
	var rumbo := querida.normalized()
	if _rumbo.dot(rumbo) < 0.95:
		_soltar_lado()
		_rumbo = rumbo
	var normal := Vector2.ZERO
	var es_borde := false
	var choque := _chocaria(querida, delta)
	for i in choque.get_collision_count() if choque else 0:
		# De todo lo que toca, lo que tiene más de frente.
		var pared := _pared(choque, i)
		if pared.dot(rumbo) < normal.dot(rumbo):
			normal = pared
			es_borde = choque.get_collider(i).is_in_group(Borde.GRUPO)
	if normal.is_zero_approx():
		_sin_tocar += delta
		if _sin_tocar > OLVIDO:
			_soltar_lado()
		return querida
	_sin_tocar = 0.0
	var costado := -normal.orthogonal()
	# 0 de frente; 1 o -1 rozando, según por qué lado.
	var de_lado := rumbo.dot(costado)
	var parte := smoothstep(sin(_ajustes.resbalon_de_frente), sin(_ajustes.resbalon_del_todo), absf(de_lado))
	var hacia := signf(de_lado)
	if es_borde:
		_elegir_lado(rumbo, de_lado)
		if _lado != 0.0 and absf(de_lado) < DE_LADO:
			hacia = _lado
			parte = maxf(parte, RAPIDEZ_AL_SALIR)
	return _sin_rincon(costado * hacia * querida.length() * parte, rumbo, delta)


func _elegir_lado(rumbo: Vector2, de_lado: float) -> void:
	if _lado == 0.0 and not _sin_salida and absf(de_lado) < DE_LADO:
		_lado = _lado_libre(rumbo, 1.0 if de_lado >= 0.0 else -1.0)
		_sin_salida = _lado == 0.0
	if de_lado * _lado < -VUELTA_ATRAS:
		_lado = 0.0
		_sin_salida = true


## El lado por el que antes se deja atrás lo que hay delante, o 0 si no se pasa por ninguno. Se mira como si diera un paso
## atrás, luego uno al lado y otro adelante: sin poder ir al lado no vale, aunque detrás de la pared haya sitio.
func _lado_libre(rumbo: Vector2, prefiere: float) -> float:
	# Un poco por encima del suelo, para no contarlo como algo que estorba.
	var atras := _cuerpo.global_transform.translated(_en_el_mundo(-rumbo * PASO_ATRAS) + Vector3.UP * 0.05)
	var al_lado := _en_el_mundo(rumbo.orthogonal())
	for i in floori(_ajustes.resbalon_busca_salida / SALTO + 0.01):
		for lado: float in [prefiere, -prefiere]:
			var aparte := al_lado * lado * SALTO * (i + 1)
			if _cuerpo.test_move(atras, aparte):
				continue
			if not _cuerpo.test_move(atras.translated(aparte), _en_el_mundo(rumbo * (PASO_ATRAS + LIBRE))):
				return lado
	return 0.0


## Si yendo de lado hay otra pared, sigue por ella. Si le hace volver, está en un rincón y se para, sin ir de una a otra.
func _sin_rincon(velocidad: Vector2, rumbo: Vector2, delta: float) -> Vector2:
	if velocidad.length() < QUIETO:
		return Vector2.ZERO
	var ida := velocidad.normalized()
	var choque := _chocaria(velocidad, delta)
	for i in choque.get_collision_count() if choque else 0:
		var pared := _pared(choque, i)
		if pared.dot(ida) > -0.1:
			continue
		var costado := pared.orthogonal()
		costado *= signf(costado.dot(ida))
		if costado.dot(ida) < 0.5 or costado.dot(rumbo) < -0.05:
			return Vector2.ZERO
		return costado * velocidad.length()
	return velocidad


func _soltar_lado() -> void:
	_lado = 0.0
	_sin_salida = false


func _chocaria(velocidad: Vector2, delta: float) -> KinematicCollision3D:
	var paso := velocidad * delta + velocidad.normalized() * ANTES_DE_TOCAR
	return _cuerpo.move_and_collide(_en_el_mundo(paso), true, _cuerpo.safe_margin, false, 6)


## Hacia dónde empuja lo que toca, por el suelo. Cero si no es una pared.
func _pared(choque: KinematicCollision3D, cual: int) -> Vector2:
	var normal := choque.get_normal(cual)
	return Vector2.ZERO if absf(normal.y) >= SUELO else Vector2(normal.x, normal.z).normalized()


func _en_el_mundo(plano: Vector2) -> Vector3:
	return Vector3(plano.x, 0.0, plano.y)
