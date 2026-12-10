extends CanvasLayer

signal jugar_presionado

func _ready() -> void:
	$Play.pressed.connect(_on_play_pressed)
	$Option.pressed.connect(_on_option_pressed)
	$Exit.pressed.connect(_on_exit_pressed)
	$Sound_menu.play()

func _on_play_pressed() -> void:
	jugar_presionado.emit()

func _on_option_pressed() -> void:
	print("Opciones (pendiente)")

func _on_exit_pressed() -> void:
	get_tree().quit()
