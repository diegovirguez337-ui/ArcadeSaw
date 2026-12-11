class_name LLEGADA_SOLDADO
extends Area2D

signal final

func _on_body_entered(body: Node2D) -> void:
	print("TOCÓ: ", body.name, " | clase: ", body.get_class())
	if body is CharacterBody2D:
		final.emit()
