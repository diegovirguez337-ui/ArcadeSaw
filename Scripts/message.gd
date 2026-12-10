extends CanvasLayer

func _ready() -> void:
	$TextureRect2.hide()
	$Timer.one_shot = true
	$Timer.timeout.connect($TextureRect2.hide)

func mostrar_texto(texto: String, segundos := 2.0) -> void:
	$TextureRect2/Label.text = texto
	$TextureRect2.show()
	$Timer.start(segundos)
