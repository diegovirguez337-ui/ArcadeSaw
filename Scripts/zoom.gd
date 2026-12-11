extends Camera2D

@export var paso := 0.1
@export var zoom_min := 1.0
@export var zoom_max := 3.0

var posicion_inicial: Vector2

func _ready() -> void:
	posicion_inicial = global_position

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cambiar_zoom(paso)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cambiar_zoom(-paso)

func _cambiar_zoom(delta_zoom: float) -> void:
	var zoom_viejo := zoom.x
	var zoom_nuevo := clampf(zoom_viejo + delta_zoom, zoom_min, zoom_max)
	if zoom_nuevo == zoom_viejo:
		return

	# Distancia entre el cursor y el centro de la cámara antes del zoom
	var offset_viejo := get_global_mouse_position() - global_position
	zoom = Vector2(zoom_nuevo, zoom_nuevo)

	# Compensación hacia el cursor
	var offset_nuevo := offset_viejo * (zoom_viejo / zoom_nuevo)
	global_position += offset_viejo - offset_nuevo

	# Limita la cámara para que nunca se salga del área visible inicial
	_limitar_a_mapa()

func _limitar_a_mapa() -> void:
	# Si ya volvió al zoom mínimo, regresa exactamente al centro original
	if is_equal_approx(zoom.x, zoom_min):
		global_position = posicion_inicial
		return

	var tam_vista := get_viewport_rect().size
	# Tamaño del mundo visible en zoom_min vs zoom actual
	var mitad_mundo := (tam_vista / zoom_min) * 0.5
	var mitad_actual := (tam_vista / zoom.x) * 0.5
	var margen := (mitad_mundo - mitad_actual).max(Vector2.ZERO)

	global_position.x = clampf(global_position.x, posicion_inicial.x - margen.x, posicion_inicial.x + margen.x)
	global_position.y = clampf(global_position.y, posicion_inicial.y - margen.y, posicion_inicial.y + margen.y)
