extends StaticBody2D

signal hablar(lineas: Array[String])

@export var lineas: Array[String] = ["Gracias por la poción :)"]
@export var animacion_inicial := "idle"
@export var animacion_curado := "curado"
@export var escala_inicial := Vector2(1, 1)
@export var escala_curado := Vector2(0.4, 0.4)

@onready var globito := $GlobitoDialogo
@onready var texto_globito := $GlobitoDialogo/Label

var jugador_cerca := false
var ya_interactuo := false

func _ready() -> void:
	$Label.hide()
	globito.hide()
	$AnimatedSprite2D.scale = escala_inicial
	$AnimatedSprite2D.play(animacion_inicial)
	# Asegura que cada instancia de NPC tenga su propio material independiente
	if $AnimatedSprite2D.material:
		$AnimatedSprite2D.material = $AnimatedSprite2D.material.duplicate()
	$Area2D.body_entered.connect(_on_entra)
	$Area2D.body_exited.connect(_on_sale)

func _on_entra(body: Node2D) -> void:
	if ya_interactuo:
		return
	if body.name == "Player" or body.name == "Soldado":
		jugador_cerca = true
		$Label.show()

func _on_sale(body: Node2D) -> void:
	if body.name == "Player" or body.name == "Soldado":
		jugador_cerca = false
		$Label.hide()

func _unhandled_input(event: InputEvent) -> void:
	if jugador_cerca and not ya_interactuo and event.is_action_pressed("interactuar"):
		ya_interactuo = true
		$Label.hide()
		$Area2D.set_deferred("monitoring", false)
		
		animar_shader_curacion()
		$AnimatedSprite2D.scale = escala_curado
		$AnimatedSprite2D.play(animacion_curado)
		
		if lineas.size() > 0:
			mostrar_dialogo_cercano(lineas[0], 2.5)
		
		hablar.emit(lineas)

func animar_shader_curacion() -> void:
	var mat := $AnimatedSprite2D.material as ShaderMaterial
	if not mat:
		return
	
	var tween := create_tween()
	# Sube el brillo verde rápido (0.35s) y lo desvanece suavemente (0.9s)
	tween.tween_property(mat, "shader_parameter/intensidad", 0.9, 0.35).set_trans(Tween.TRANS_SINE)
	tween.tween_property(mat, "shader_parameter/intensidad", 0.0, 0.9).set_trans(Tween.TRANS_SINE)

func mostrar_dialogo_cercano(mensaje: String, duracion := 2.5) -> void:
	texto_globito.text = mensaje
	globito.modulate.a = 0.0
	globito.show()
	
	var tween := create_tween()
	tween.tween_property(globito, "modulate:a", 1.0, 0.2)
	
	await get_tree().create_timer(duracion).timeout
	
	var tween_salida := create_tween()
	tween_salida.tween_property(globito, "modulate:a", 0.0, 0.2)
	await tween_salida.finished
	globito.hide()
