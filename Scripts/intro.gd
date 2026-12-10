extends CanvasLayer

signal jugar_presionado

func _ready() -> void:
	$Ok_Button.pressed.connect(_on_play_pressed)
	
	
func _on_play_pressed() -> void:
	jugar_presionado.emit()

func _on_option_pressed() -> void:
	print("Opciones (pendiente)")

	


func _on_ok_button_pressed() -> void:
	$TextureRect.hide()
	$TextLabel.hide()
	$Ok_Button.hide()
