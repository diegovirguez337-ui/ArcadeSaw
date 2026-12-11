extends Node

@onready var juego := [$Zoom, $roomMedieval, $Soldado, $Objects]
@export var objetivo := "posion_cura"
@export var salida := "salida"
var posion_encontrada := false
var npcs_curados := []
var juego_terminado := false

func _ready() -> void:
	for n in juego:
		n.hide()
		n.process_mode = Node.PROCESS_MODE_DISABLED
	$Intro.hide()
	$Message/TextureRect.hide()
	$roomMedieval/ExitLabel.hide()
	$CapaLluvia.hide() # Oculta la lluvia en el menú, intro y castillo
	
	# Prepara CapaVictoria oculta y transparente al inicio
	$CapaVictoria.hide()
	$CapaVictoria/LabelFin.modulate.a = 0.0
	$CapaVictoria/BotonMenu.modulate.a = 0.0
	$CapaVictoria/BotonMenu.hide()
	
	$HUD.show()
	$Player.hide()
	$roomMedieval.show()
	$node_2d.hide()
	$Npcs.hide()
	$Llegada_soldado/Derrota_sound.stop()
	$HUD.jugar_presionado.connect(mostrar_intro)
	$Intro/Ok_Button.pressed.connect(comenzar_juego)
	$HUD/Sound_menu.play()
	$Llegada_soldado.final.connect(ir_a_mapa2)
	
	# Cuando termine el video, hace la transición suave al texto final
	$CapaVictoria/VideoVictoria.finished.connect(_on_video_victoria_terminado)
	$CapaVictoria/BotonMenu.pressed.connect(_on_boton_menu_presionado)
	
	# Desbloquea acciones cuando se cierre cualquier mensaje (solo si no ha ganado ni perdido)
	$Message.mensaje_cerrado.connect(func():
		if not juego_terminado:
			bloquear_acciones(false)
	)
	
	for objeto in get_tree().get_nodes_in_group("objetos"):
		objeto.seleccionado.connect(_on_objeto_seleccionado.bind(objeto))
	for npc in $Npcs.get_children():
		npc.hablar.connect(_on_npc_hablar.bind(npc))

# Congela o reactiva al jugador, soldado, objetos y NPCs
func bloquear_acciones(bloquear: bool) -> void:
	var modo := Node.PROCESS_MODE_DISABLED if bloquear else Node.PROCESS_MODE_INHERIT
	$Player.process_mode = modo
	if $Soldado.visible:
		$Soldado.process_mode = modo
	$Npcs.process_mode = modo
	$Objects.process_mode = modo

func mostrar_mensaje_bloqueando(texto: String, duracion: float) -> void:
	bloquear_acciones(true)
	$Message/TextureRect.hide()
	$Message/TextureRect2.show()
	$Message.mostrar_texto(texto, duracion)

func ir_a_mapa2() -> void:
	if juego_terminado:
		return
	juego_terminado = true
	
	$CapaLluvia.hide()
	$Llegada_soldado.set_deferred("monitoring", false)
	bloquear_acciones(true)
	$HUD/Sound_menu.stop()
	
	# Prepara la pantalla de derrota transparente para entrar con fundido
	$Message/TextureRect2.hide()
	$roomMedieval/ExitLabel.hide()
	$Message/TextureRect/Label2.text = "perdiste"
	$Message/TextureRect.modulate = Color(1, 1, 1, 0)
	$Message.show()
	$Message/TextureRect.show()
	$Llegada_soldado/Derrota_sound.play()
	
	# 1. Fundido de entrada suave (0.8 segundos)
	var tween_entrada := create_tween()
	tween_entrada.tween_property($Message/TextureRect, "modulate:a", 1.0, 0.8)
	await tween_entrada.finished
	
	# 2. Espera a que termine el sonido de derrota (o mínimo 1.2s)
	if $Llegada_soldado/Derrota_sound.playing:
		await $Llegada_soldado/Derrota_sound.finished
	else:
		await get_tree().create_timer(1.2).timeout
		
	# 3. Fundido de salida suave antes de volver al menú
	var tween_salida := create_tween()
	tween_salida.tween_property($Message/TextureRect, "modulate:a", 0.0, 1.0)
	await tween_salida.finished
	
	get_tree().reload_current_scene()

func ganar_juego() -> void:
	if juego_terminado:
		return
	juego_terminado = true
	
	$CapaLluvia.hide()
	bloquear_acciones(true)
	$HUD/Sound_menu.stop()
	$Message.hide()
	
	# Prepara el video un poco más grande para hacer un retroceso de cámara suave
	var video := $CapaVictoria/VideoVictoria
	video.pivot_offset = video.size / 2.0
	video.scale = Vector2(0.78, 0.78)
	video.modulate = Color(1, 1, 1, 0)
	
	$CapaVictoria/FondoNegro.modulate.a = 1.0
	$CapaVictoria/LabelFin.modulate.a = 0.0
	$CapaVictoria/BotonMenu.modulate.a = 0.0
	$CapaVictoria/BotonMenu.hide()
	$CapaVictoria.show()
	video.play()
	
	# Animación cinematográfica: fundido de entrada + alejamiento lento hasta 0.70
	var tween := create_tween().set_parallel(true)
	tween.tween_property(video, "modulate:a", 1.0, 1.2).set_trans(Tween.TRANS_SINE)
	tween.tween_property(video, "scale", Vector2(0.70, 0.70), 6.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
func _on_video_victoria_terminado() -> void:
	$CapaVictoria/BotonMenu.show()
	var tween := create_tween().set_parallel(true)
	# Oscurece suavemente el último fotograma del video
	tween.tween_property($CapaVictoria/VideoVictoria, "modulate", Color(0.25, 0.25, 0.25, 1.0), 1.2)
	# Hace aparecer el texto "FIN DEL JUEGO" y el botón
	tween.tween_property($CapaVictoria/LabelFin, "modulate:a", 1.0, 1.5)
	tween.tween_property($CapaVictoria/BotonMenu, "modulate:a", 1.0, 1.5)

func _on_boton_menu_presionado() -> void:
	$CapaVictoria/BotonMenu.disabled = true
	var tween := create_tween().set_parallel(true)
	tween.tween_property($CapaVictoria/VideoVictoria, "modulate:a", 0.0, 1.0)
	tween.tween_property($CapaVictoria/LabelFin, "modulate:a", 0.0, 0.8)
	tween.tween_property($CapaVictoria/BotonMenu, "modulate:a", 0.0, 0.8)
	await tween.finished
	get_tree().reload_current_scene()

func ajustar_camara_a(mapa: Node2D) -> void:
	var a: Vector2 = mapa.get_node("EsquinaSup").global_position
	var b: Vector2 = mapa.get_node("EsquinaInf").global_position
	var tam := b - a
	var ventana := get_viewport().get_visible_rect().size
	var z: float = min(ventana.x / tam.x, ventana.y / tam.y)

	var t := create_tween().set_parallel(true)
	t.tween_property($Camera2D, "global_position", a + tam / 2.0, 0.8)
	t.tween_property($Camera2D, "zoom", Vector2(z, z), 0.8)

	if "zoom_min" in $Camera2D:
		$Camera2D.zoom_min = z
		
func _on_objeto_seleccionado(id: String, objeto: Node) -> void:
	if id == objetivo:
		posion_encontrada = true
		$Soldado.hide()
		$Soldado.process_mode = Node.PROCESS_MODE_DISABLED
		$Llegada_soldado.set_deferred("monitoring", false)
		
		# Muestra "salir" arriba de la puerta inmediatamente
		$roomMedieval/ExitLabel.text = "salir"
		$roomMedieval/ExitLabel.show()
		
		mostrar_mensaje_bloqueando("Felicidades, has encontrado la poción de la época: actualmente 
		es la estreptomicina. 
		Esta combate la bacteria principal de la peste negra , si 
		esta hubiera existido, habría salvado muchas vidas.", 15.26) #15.26
		$Message/Medicina_sound.play()
		objeto.queue_free()
		
	elif id == salida:
		if posion_encontrada:
			mostrar_mensaje_bloqueando("Has salido del castillo", 1.0)
			$roomMedieval/ExitLabel.hide()
			$roomMedieval.hide()
			$node_2d.show()
			$CapaLluvia.show() # Activa la lluvia al salir al exterior (mapa 2)
			$Controles_game.mostrar()
			$Objects.hide()
			$Soldado.hide()
			$Soldado.process_mode = Node.PROCESS_MODE_DISABLED
			$Llegada_soldado.set_deferred("monitoring", false)
			$Player.show()
			$Npcs.show()
			for npc in $Npcs.get_children():
				npc.show()
			$Player/Camera2D.make_current()
			objeto.queue_free()
		else:
			mostrar_mensaje_bloqueando("Primero debes buscar el objeto", 1.0)
	else:
		mostrar_mensaje_bloqueando("Ese objeto no servirá de nada", 1.0)

func _on_npc_hablar(_lineas: Array[String], npc: Node) -> void:
	# El globo de diálogo ya se muestra directamente sobre el NPC en su propio script.
	if posion_encontrada and not npcs_curados.has(npc):
		npcs_curados.append(npc)
		# Comprueba si ya curó a todos los hijos del nodo Npcs
		if npcs_curados.size() >= $Npcs.get_child_count():
			await get_tree().create_timer(2.6).timeout
			ganar_juego()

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
	$Controles_game.mostrar("Usa la rueda del ratón para hacer zoom\ny haz clic para inspeccionar", true)
