class_name LLEGADA_SOLDADO
extends Area2D

signal final


func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Soldado":
		print("fin del juego")
