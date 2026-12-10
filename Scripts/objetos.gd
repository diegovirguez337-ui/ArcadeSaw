extends Area2D

@export var id := ""
@export var textura: Texture2D

func _ready():
	$Sprite2D.texture = textura



func _on_input_event(_viewport, event, _shape_idx) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print("seleccionado")
