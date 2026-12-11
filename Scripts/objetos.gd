extends Area2D
signal seleccionado(id: String)

@export var id := ""
@export var textura: Texture2D
@export var frames_animacion: SpriteFrames
@export var nombre_animacion := "default"

func _ready() -> void:
	add_to_group("objetos")
	if frames_animacion != null:
		$Sprite2D.hide()
		$AnimatedSprite2D.show()
		$AnimatedSprite2D.sprite_frames = frames_animacion
		$AnimatedSprite2D.play(nombre_animacion)
	else:
		$AnimatedSprite2D.hide()
		$Sprite2D.show()
		$Sprite2D.texture = textura

func _on_input_event(_viewport, event, _shape_idx) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		seleccionado.emit(id)
