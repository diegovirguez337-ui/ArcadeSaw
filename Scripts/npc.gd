extends StaticBody2D

signal hablar(lineas: Array[String])

@export var lineas: Array[String] = ["Hola, viajero."]

var jugador_cerca := false

func _ready() -> void:
	$Label.hide()
	$Area2D.body_entered.connect(_on_entra)
	$Area2D.body_exited.connect(_on_sale)

func _on_entra(body: Node2D) -> void:
	if body.name == "Soldado":
		jugador_cerca = true
		$Label.show()

func _on_sale(body: Node2D) -> void:
	if body.name == "Soldado":
		jugador_cerca = false
		$Label.hide()

func _unhandled_input(event: InputEvent) -> void:
	if jugador_cerca and event.is_action_pressed("interactuar"):
		hablar.emit(lineas)
