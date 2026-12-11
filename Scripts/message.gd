extends CanvasLayer

signal mensaje_cerrado

func _ready() -> void:
	$TextureRect.hide()
	$TextureRect2.hide()
	$Timer.one_shot = true
	$Timer.timeout.connect(cerrar_mensaje)

func mostrar_texto(texto: String, segundos := 2.0) -> void:
	$TextureRect.hide()
	$TextureRect2/Label.text = texto
	$TextureRect2.show()
	$Timer.start(segundos)

func cerrar_mensaje() -> void:
	if $TextureRect2.visible:
		$TextureRect2.hide()
		$Timer.stop()
		mensaje_cerrado.emit()
