class_name LLEGADA_SOLDADO
extends Area2D

signal final

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Soldado":
		print("fin del juego")
		final.emit()
