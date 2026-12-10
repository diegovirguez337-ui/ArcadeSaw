extends Node

@onready var juego := [$Zoom, $roomMedieval, $Soldado, $Objects]
@export var objetivo := "posion_cura"

func _ready() -> void:
	for n in juego:
		n.hide()
		n.process_mode = Node.PROCESS_MODE_DISABLED
	$Intro.hide()
	$HUD.show()
	$roomMedieval.show()
	$HUD.jugar_presionado.connect(mostrar_intro)
	$Intro/Ok_Button.pressed.connect(comenzar_juego)
	$HUD/Sound_menu.play()
	for objeto in $Objects.get_children():
		objeto.seleccionado.connect(_on_objeto_seleccionado.bind(objeto))

func _on_objeto_seleccionado(id: String, objeto: Node) -> void:
	if id == objetivo:
		$Message.mostrar_texto("Felicidades has encontrado la posición de la 
		época,actualmente es la estreptomicina, está combate la 
		bacteria principal de la peste negra, si esta hubiera existido 
		hubiera salvado muchas vidas", 15.0)
		$Soldado/AnimationPlayer.stop()
		$Message/Medicina_sound.play()
		objeto.queue_free()
	else:
		$Message.mostrar_texto("Ese objeto no servira de nada", 1.0)

func mostrar_intro() -> void:
	$HUD.hide()
	$Intro.show()
	$Intro/Sound_intro.play()

func comenzar_juego() -> void:
	$Intro.hide()
	$Intro/Sound_intro.stop()
	for n in juego:
		n.show()
		n.process_mode = Node.PROCESS_MODE_INHERIT
