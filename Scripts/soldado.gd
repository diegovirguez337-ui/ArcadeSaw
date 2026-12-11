class_name SOLDADO
extends CharacterBody2D

@export var destino: Node2D
@export var velocidad := 45.0

func _ready() -> void:
	$AnimatedSprite2D.play("walk")

func _physics_process(delta: float) -> void:
	if destino:
		var direccion := global_position.direction_to(destino.global_position)
		velocity = direccion * velocidad
		move_and_slide()
