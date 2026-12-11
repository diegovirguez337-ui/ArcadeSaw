extends CanvasLayer

@onready var panel := $PanelControles
@onready var label := $PanelControles/Label
var activo := false
var modo_zoom := false

func _ready() -> void:
	hide()
	panel.modulate.a = 0.0

func mostrar(texto := "Muévete con [ W A S D ]", cerrar_con_zoom := false) -> void:
	label.text = texto
	modo_zoom = cerrar_con_zoom
	activo = true
	panel.modulate.a = 0.0
	show()
	
	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.5)
	
	# Se oculta sola tras 6 segundos si el jugador no la cerró antes
	await get_tree().create_timer(6.0).timeout
	if activo:
		ocultar()

func _input(event: InputEvent) -> void:
	if not activo:
		return
	
	# En el primer escenario, se cierra al usar la rueda del ratón
	if modo_zoom and event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			ocultar()
	
	# En el segundo escenario, se cierra al moverse con WASD
	elif not modo_zoom and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_W, KEY_A, KEY_S, KEY_D]:
			ocultar()

func ocultar() -> void:
	if not activo:
		return
	activo = false
	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 0.0, 0.5)
	await tween.finished
	hide()
