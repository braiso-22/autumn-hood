extends Node
## Cuida de que la gráfica no trabaje de más. Está siempre cargado, con el nombre «Grafica».
## En pantallas con muchísimos píxeles dibuja el 3D a menos resolución y lo estira; la interfaz va siempre a la de la pantalla.
## Y cuando el juego no es la ventana de delante, que está en pausa, dibuja muy de vez en cuando.

## Las filas de píxeles que se dibujan como mucho. Con menos pantalla que esto no hace nada.
const FILAS := 1440.0
## Los fotogramas por segundo cuando el juego no es la ventana de delante.
const DE_FONDO := 10

@onready var _delante := Engine.max_fps


func _ready() -> void:
	get_window().size_changed.connect(_ajustar)
	_ajustar()


func _notification(que: int) -> void:
	if que == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		Engine.max_fps = DE_FONDO
	elif que == NOTIFICATION_WM_WINDOW_FOCUS_IN and is_node_ready():
		Engine.max_fps = _delante


func _ajustar() -> void:
	var ventana := get_window()
	ventana.scaling_3d_scale = minf(FILAS / maxf(ventana.size.y, 1.0), 1.0)
