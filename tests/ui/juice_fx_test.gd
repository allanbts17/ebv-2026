extends FlowTestBase
## Efectos compartidos (`JuiceFx`), audio por nombre (`AudioManager`) y «Menos movimiento».
## Ejecutar: godot --path . res://tests/ui/juice_fx_test.tscn

const SETTINGS_PATH := "user://juice_fx_test_ajustes.json"

var _host: Control


func _setup() -> void:
	JuiceFx.reduce_motion = false
	_host = Control.new()
	_host.size = Vector2(720, 1280)
	add_child(_host)
	await _frames()


func _run() -> void:
	await _check_touch()
	await _check_disabled_touch()
	await _check_overlapping_effects()
	await _check_rest_rotation()
	await _check_particles()
	await _check_flights()
	await _check_oval_trace()
	await _check_seal_drop()
	await _check_freed_parent()
	await _check_counters()
	await _check_seal_and_stars()
	await _check_reduced_motion()
	_check_audio()
	_check_settings()
	JuiceFx.reduce_motion = false
	_run_finished = true


## Pulsar cerca del borde sigue contando aunque el botón se encoja.
func _check_touch() -> void:
	for width: float in [640.0, 120.0]:
		var button := _make_button(Vector2(width, 100))
		var presses := [0]
		button.pressed.connect(func() -> void: presses[0] += 1)
		JuiceFx.attach_button_feel(button)
		var at := button.get_global_rect().position + Vector2(JuiceFx.MAX_PRESS_INSET + 1.0, 50)
		_push_mouse_motion_at(at)
		_push_mouse_button_at(at, true)
		await _wait(0.12)
		_check(button.scale.x < 1.0, "el botón de %d se hunde al pulsarlo" % width)
		_push_mouse_motion_at(at)
		_push_mouse_button_at(at, false)
		await _wait(0.3)
		_check(presses[0] == 1, "un toque cerca del borde cuenta (%d)" % width)
		_check(button.scale.is_equal_approx(Vector2.ONE), "el botón vuelve a su tamaño")
		button.free()


## Un botón deshabilitado no dispara `pressed`, pero responde con vaivén suave y vuelve a reposo.
func _check_disabled_touch() -> void:
	var button := _make_button(Vector2(300, 100))
	button.disabled = true
	var presses := [0]
	button.pressed.connect(func() -> void: presses[0] += 1)
	JuiceFx.attach_button_feel(button)
	var center := button.get_global_rect().get_center()
	_push_mouse_motion_at(center)
	_push_mouse_button_at(center, true)
	await _wait(0.03)
	_check(presses[0] == 0, "un botón deshabilitado no dispara pressed")
	_check(button.offset_transform_enabled, "un botón deshabilitado responde con vaivén visual")
	# Un segundo toque seguido no deja el color ni el desplazamiento atascados.
	_push_mouse_button_at(center, false)
	_push_mouse_button_at(center, true)
	_push_mouse_button_at(center, false)
	await _wait(0.4)
	_check(not button.offset_transform_enabled and button.offset_transform_position.is_equal_approx(Vector2.ZERO),
		"el botón deshabilitado vuelve a su posición visual original")
	_check(button.modulate.is_equal_approx(Color.WHITE), "el botón deshabilitado recupera su color")
	JuiceFx.reduce_motion = true
	await _click_at(center)
	_check(not button.offset_transform_enabled, "con «Menos movimiento» el bloqueo no sacude el botón")
	await _wait(0.25)
	_check(button.modulate.is_equal_approx(Color.WHITE), "con «Menos movimiento» el rubor vuelve al color original")
	JuiceFx.reduce_motion = false
	button.free()

	var quiet := _make_button(Vector2(200, 100))
	quiet.disabled = true
	JuiceFx.attach_button_feel(quiet, false)
	await _click_at(quiet.get_global_rect().get_center())
	_check(not quiet.offset_transform_enabled, "un botón sin aviso de bloqueo queda quieto al tocarlo")
	quiet.free()

	var round_view := (preload("res://scenes/trivia/trivia_round.tscn") as PackedScene).instantiate() as TriviaRound
	round_view.size = Vector2(720, 1280)
	_host.add_child(round_view)
	await _frames()
	for label_name: String in ["HelpButton", "PrimaryButton"]:
		var btn := round_view.find_child(label_name) as Button
		_check(btn != null and btn.disabled, "TriviaRound.%s empieza deshabilitado" % label_name)
		var pt := btn.get_global_rect().get_center()
		_push_mouse_motion_at(pt)
		_push_mouse_button_at(pt, true)
		await _wait(0.03)
		_check(btn.offset_transform_enabled, "TriviaRound.%s responde al tocarlo deshabilitado" % label_name)
		_push_mouse_button_at(pt, false)
		await _wait(0.35)
		_check(not btn.offset_transform_enabled, "TriviaRound.%s vuelve a reposo" % label_name)
	round_view.free()

	# También dentro de PointSession con un reto real cargado.
	var level := load("res://data/expedicion_prueba/nivel_1_patio.tres") as LevelData
	var session := (preload("res://scenes/point/point_session.tscn") as PackedScene).instantiate() as PointSession
	_host.add_child(session)
	session.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	session.start(level, 0, ExpeditionProgress.new(), null)
	await _wait(0.5)
	var active_round := session.get_round()
	for label_name: String in ["HelpButton", "PrimaryButton"]:
		var btn := active_round.find_child(label_name) as Button
		_check(btn != null and btn.disabled, "PointSession.%s deshabilitado con reto real" % label_name)
		var prev_player := AudioManager._next_player
		var pt := btn.get_global_rect().get_center()
		_push_mouse_motion_at(pt)
		_push_mouse_button_at(pt, true)
		await _wait(0.03)
		var played := AudioManager._sfx_players[prev_player].stream
		_check(btn.offset_transform_enabled, "PointSession.%s responde al tocarlo deshabilitado" % label_name)
		_check(played != null and played.resource_path.ends_with("ui_locked.ogg"),
			"PointSession.%s reproduce ui_locked al tocarlo deshabilitado" % label_name)
		_push_mouse_button_at(pt, false)
		await _wait(0.35)
	session.queue_free()
	await _frames()


func _check_overlapping_effects() -> void:
	var button := _make_button(Vector2(200, 100))
	JuiceFx.pulse(button)
	JuiceFx.pop_in(button)
	JuiceFx.bounce(button)
	JuiceFx.shake(button)
	await _wait(0.6)
	_check(button.scale.is_equal_approx(Vector2.ONE) and is_equal_approx(button.modulate.a, 1.0),
		"efectos seguidos terminan con el tamaño y la opacidad normales")
	JuiceFx.pulse(button)
	await _wait(0.3)
	JuiceFx.stop_pulse(button)
	await _frames()
	_check(button.scale == Vector2.ONE, "el latido se detiene")
	button.free()


func _check_rest_rotation() -> void:
	var card := _make_button(Vector2(200, 100))
	card.rotation_degrees = 2.2
	JuiceFx.shake(card)
	await _wait(0.1)
	JuiceFx.shake(card)
	await _wait(0.5)
	_check(is_equal_approx(card.rotation_degrees, 2.2), "una tarjeta girada recupera su giro tras dos sacudidas")
	card.free()


func _check_particles() -> void:
	JuiceFx.burst(_host, Vector2(100, 100))
	JuiceFx.ripple(_host, Vector2(100, 100))
	JuiceFx.confetti_rain(_host)
	_check(_host.get_child_count() == 3, "la ráfaga, la onda y el confeti se añaden")
	await _wait(1.2)
	await _screenshot("efectos_01_confeti")
	# El fin de una ráfaga se cuenta en fotogramas: con el equipo cargado llega más tarde.
	var limit := Time.get_ticks_msec() + 12000
	while _host.get_child_count() > 0 and Time.get_ticks_msec() < limit:
		await get_tree().process_frame
	_check(_host.get_child_count() == 0, "las partículas se borran solas")
	var button := _make_button(Vector2(300, 100))
	JuiceFx.add_sheen(button)
	var ignores := button.get_children().all(func(node: Node) -> bool:
		return (node as Control).mouse_filter == Control.MOUSE_FILTER_IGNORE)
	_check(button.get_child_count() == 1 and ignores, "el brillo no recibe toques")
	button.free()


func _check_freed_parent() -> void:
	var button := _make_button(Vector2(200, 100))
	JuiceFx.attach_button_feel(button)
	JuiceFx.add_sheen(button)
	JuiceFx.pulse(button)
	JuiceFx.shake(button)
	JuiceFx.burst_over(button)
	button.free()
	await _wait(0.4)
	_check(_error_counter.count == 0, "borrar el control a mitad de un efecto no da errores")


func _check_counters() -> void:
	var panel := RewardPanel.new()
	panel.set_texts("120 puntos", "")
	_host.add_child(panel)
	panel.play_count(120, "%d puntos")
	await _frames()
	_check(panel.get_title() == "120 puntos", "el puntaje es el final desde el principio")
	await _wait(1.0)
	_check(panel._title_label.text == "120 puntos", "la cuenta llega al puntaje exacto")
	panel.free()


func _check_seal_and_stars() -> void:
	var stars := StarRow.new(2, 72.0)
	_host.add_child(stars)
	stars.play_reveal(0.0)
	_check(stars.filled == 2 and stars._shown == 0, "las estrellas se descubren sin cambiar el resultado")
	await _wait(0.9)
	_check(stars._shown == 2 and stars._growing_scale == 1.0, "quedan a la vista solo las ganadas")
	stars.free()


func _check_reduced_motion() -> void:
	JuiceFx.reduce_motion = true
	var button := _make_button(Vector2(200, 100))
	JuiceFx.pop_in(button, 0.5)
	JuiceFx.bounce(button)
	JuiceFx.shake(button)
	JuiceFx.pulse(button)
	JuiceFx.add_sheen(button)
	JuiceFx.burst(button, Vector2.ZERO)
	JuiceFx.confetti_rain(button)
	JuiceFx.ripple(button, Vector2.ZERO)
	await _wait(0.2)
	_check(button.scale == Vector2.ONE and button.rotation == 0.0 and button.get_child_count() == 0,
		"«Menos movimiento» quita rebotes, sacudidas, brillos y partículas")
	_check(is_equal_approx(button.modulate.a, 1.0), "la entrada queda en un fundido breve")
	button.free()
	JuiceFx.reduce_motion = false


## Los vuelos y las celebraciones no mueven el área táctil y no dejan nada atrás.
func _check_flights() -> void:
	var first := _make_button(Vector2(120, 100))
	var second := _make_button(Vector2(120, 100))
	second.position.x = 400.0
	var place := second.get_global_rect()
	JuiceFx.fly_from(second, first.get_global_rect().get_center())
	_check(second.offset_transform_enabled and second.get_global_rect().is_equal_approx(place),
		"una ficha que llega volando ya ocupa su sitio")
	await _wait(0.08)
	var presses := [0]
	second.pressed.connect(func() -> void: presses[0] += 1)
	await _click_at(place.get_center())
	_check(presses[0] == 1, "se puede tocar en pleno vuelo")
	await _wait(0.7)
	_check(not second.offset_transform_enabled and second.z_index == 0 and second.scale.is_equal_approx(Vector2.ONE),
		"al llegar queda como antes")
	var before := _host.get_child_count()
	JuiceFx.link(_host, first, second)
	JuiceFx.sweep(_host, Rect2(0, 0, 200, 200))
	JuiceFx.wave([first, second])
	_check(_host.get_child_count() == before + 2, "la línea y el barrido se añaden")
	await _wait(1.4)
	_check(_host.get_child_count() == before, "la línea y el barrido se borran solos")
	_check(first.scale.is_equal_approx(Vector2.ONE) and second.scale.is_equal_approx(Vector2.ONE), "la ola termina en reposo")
	first.free()
	second.free()


func _check_oval_trace() -> void:
	var mark := OvalMark.new()
	mark.size = Vector2(100, 80)
	_host.add_child(mark)
	mark.kind = OvalMark.Kind.CORRECT
	_check(mark._progress < 1.0, "el óvalo empieza a trazarse")
	await _wait(OvalMark.DRAW_SECONDS + 0.1)
	_check(is_equal_approx(mark._progress, 1.0), "el óvalo queda completo")
	mark.kind = OvalMark.Kind.WRONG
	mark.kind = OvalMark.Kind.HINT
	_check(is_equal_approx(mark._progress, 1.0), "la ayuda aparece entera")
	mark.free()


## El sello cae ampliado, pero su medida no cambia.
func _check_seal_drop() -> void:
	var screen := LevelCompleteScreen.new()
	screen._seal = SealBadge.new()
	screen._seal.size = Vector2(230, 230)
	_host.add_child(screen._seal)
	var place := screen._seal.get_global_rect()
	JuiceFx.reduce_motion = true
	screen.play_celebration()
	_check(is_equal_approx(screen._seal.modulate.a, 1.0), "con «Menos movimiento» el sello aparece puesto")
	JuiceFx.reduce_motion = false
	screen._seal.offset_transform_visual_only = true
	screen._seal.offset_transform_scale = Vector2.ONE * 2.2
	screen._seal.offset_transform_enabled = true
	_check(screen._seal.get_global_rect().is_equal_approx(place), "la escala visual no cambia la medida del sello")
	screen._seal.free()
	screen.free()


func _check_audio() -> void:
	_check(AudioManager.get_loop(&"no_existe") == null, "un sonido continuo que aún no existe es nulo")
	for bus: StringName in [&"Voice", &"Music", &"SFX"]:
		_check(AudioServer.get_bus_index(bus) > 0, "existe el bus %s" % bus)
	AudioManager.play_sfx(&"no_existe")
	AudioManager.play_music(&"no_existe")
	_check(AudioManager.get_music_id() == &"no_existe", "un sonido que aún no existe no da error")
	AudioManager.play_music(&"bgm_title", 0.05)
	_check(AudioManager.get_music_id() == &"bgm_title" and AudioManager.is_music_playing(), "la portada reproduce el canto completo")
	AudioManager.play_music(&"bgm_map", 0.05)
	_check(AudioManager.get_music_id() == &"bgm_map" and AudioManager.is_music_playing(), "el mapa hace transición al coro")
	AudioManager.set_dialogue_open(true)
	_check(AudioManager.is_ducking(), "abrir un diálogo baja la música de inmediato")
	AudioManager.set_dialogue_open(false)
	_check(not AudioManager.is_ducking(), "cerrar el diálogo restaura la música")
	_check_audio_files()


## Cada sonido que pide el código tiene su archivo, y no sobra ninguno.
func _check_audio_files() -> void:
	var pattern := RegEx.create_from_string("(?:play_sfx|get_loop)\\((?:self, )?&\"(\\w+)\"")
	var used := {}
	for folder: String in ["res://scenes", "res://scripts"]:
		_collect_ids(folder, pattern, used)
	var missing := used.keys().filter(func(id: String) -> bool: return not ResourceLoader.exists(AudioManager.SFX_PATH % id))
	_check(used.size() > 20 and missing.is_empty(), "los efectos que pide el código existen (faltan: %s)" % [missing])
	var tracks: Array = [
		&"bgm_title", &"bgm_map", &"santo", &"don_de_dios", &"diez_mandamientos",
		&"identidad", &"su_gran_tesoro_es_amor", &"bgm_explore", &"bgm_finale",
	]
	_check(tracks.all(func(id: StringName) -> bool: return ResourceLoader.exists(AudioManager.get_music_track_path(id))), "existen todas las pistas de música")
	var loop := AudioManager.get_loop(&"water_flow") as AudioStreamOggVorbis
	_check(loop != null and loop.loop, "el agua suena en bucle")


func _collect_ids(folder: String, pattern: RegEx, used: Dictionary) -> void:
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			for found in pattern.search_all(FileAccess.get_file_as_string(folder.path_join(file))):
				used[found.get_string(1)] = true
	for child in DirAccess.get_directories_at(folder):
		_collect_ids(folder.path_join(child), pattern, used)


func _check_settings() -> void:
	var settings := GameSettings.new(SETTINGS_PATH)
	_check(not settings.reduce_motion, "«Menos movimiento» empieza apagado")
	settings.reduce_motion = true
	settings.save()
	settings = GameSettings.load_from(SETTINGS_PATH)
	settings.apply()
	_check(settings.reduce_motion and JuiceFx.reduce_motion, "se guarda y se aplica")
	settings.clear()


func _make_button(button_size: Vector2) -> Button:
	var button := Button.new()
	_host.add_child(button)
	button.position = Vector2(40, 300)
	button.size = button_size
	return button
