extends Camera2D

@export var paso := 0.1
@export var zoom_min := 1.0
@export var zoom_max := 3.0

func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cambiar_zoom(paso)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cambiar_zoom(-paso)

func _cambiar_zoom(delta_zoom: float):
	var zoom_viejo := zoom.x
	var zoom_nuevo := clampf(zoom_viejo + delta_zoom, zoom_min, zoom_max)
	if zoom_nuevo == zoom_viejo:
		return

	# Distancia entre el cursor y el centro de la cámara, antes del zoom
	var offset_viejo := get_global_mouse_position() - global_position
	zoom = Vector2(zoom_nuevo, zoom_nuevo)

	# Esa distancia se encoge o se agranda según el zoom; compensamos moviendo la cámara
	var offset_nuevo := offset_viejo * (zoom_viejo / zoom_nuevo)
	global_position += offset_viejo - offset_nuevo
