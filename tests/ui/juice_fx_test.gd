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
	await _check_overlapping_effects()
	await _check_rest_rotation()
	await _check_particles()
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


func _check_audio() -> void:
	for bus: StringName in [&"Voice", &"Music", &"SFX"]:
		_check(AudioServer.get_bus_index(bus) > 0, "existe el bus %s" % bus)
	AudioManager.play_sfx(&"no_existe")
	AudioManager.play_music(&"no_existe")
	AudioManager.play_music(&"bgm_menu")
	_check(AudioManager.get_music_id() == &"bgm_menu", "un sonido que aún no existe no da error")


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
