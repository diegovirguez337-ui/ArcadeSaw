extends CharacterBody2D

const SPEED = 150.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var cam: Camera2D = $Camera2D

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * SPEED
	move_and_slide()

	# Usa los mismos límites que configuraste en la Camera2D
	global_position.x = clamp(global_position.x, cam.limit_left, cam.limit_right)
	global_position.y = clamp(global_position.y, cam.limit_top, cam.limit_bottom)

	if direction != Vector2.ZERO:
		if direction.y < 0:
			sprite.play("up")
		else:
			sprite.play("walk")

		if direction.x != 0:
			sprite.flip_h = direction.x < 0
	else:
		sprite.play("idle")
