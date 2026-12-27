extends GameFlowTestBase
## Las pantallas auxiliares con clics de ratón: «Cómo jugar», «Opciones» y sus ajustes de audio,
## la pausa que conserva el reto, la salida con el avance guardado, el desafío bloqueado y la
## repetición. La dificultad de «Opciones» está en `difficulty_test`.
## Ejecutar: godot --path . res://tests/game/auxiliary_test.tscn


func _run() -> void:
	_check_settings()
	await _walk_help()
	await _walk_options()
	await _walk_locked_point()
	await _walk_pause()
	await _walk_audio_from_pause()
	await _walk_exit()
	await _walk_replay()
	await _walk_leave_on_last_exercise()
	await _walk_wide()
	GameSettings.new(_settings_path()).apply()
	_clear_files()
	_run_finished = true


func _check_settings() -> void:
	var path := _settings_path()
	var settings := GameSettings.new(path)
	_check(settings.sound_enabled and settings.voice_enabled, "el audio empieza activado")
	settings.voice_enabled = false
	settings.save()
	var loaded := GameSettings.load_from(path)
	_check(loaded.sound_enabled and not loaded.voice_enabled, "la lectura se guarda aparte de los sonidos")
	loaded.apply()
	_check(not PromptNarrator.is_enabled and not PromptNarrator.speak("Hola"), "con la lectura desactivada no se lee nada")
	_check(not _is_muted(), "desactivar la lectura no silencia los sonidos")
	for content: String in ['{ "sound_enabled": false }', '{ "sound_enabled": false, "voice_enabled": "no" }']:
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(content)
		file.close()
		_check(GameSettings.load_from(path).voice_enabled, "sin un ajuste de lectura válido queda activada: %s" % content)
	settings.clear()
	GameSettings.new(path).apply()


func _walk_help() -> void:
	await _wait_shield()
	_double_click(_find(&"HelpButton") as Control)
	await _frames()
	var help := _game.get_screen() as HelpScreen
	_check(help != null and help.get_header().get_title() == "Cómo jugar", "«Cómo jugar» abre las instrucciones")
	_check(help.get_panels().map(func(panel: RewardPanel) -> String: return panel.get_title())
		== ["Explora el mapa", "Resuelve los retos", "Gana los sellos", "Abre la Carta Sellada"], "explica los cuatro pasos")
	_check(help.get_panels().all(func(panel: RewardPanel) -> bool: return panel.get_image() != null), "cada paso lleva su ilustración")
	_check_reward_layout(help, "instrucciones")
	await _screenshot("auxiliar_01_como_jugar")
	await _click(_header_back())
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE, "«Volver» lleva a la portada")
	await _click(_find(&"HelpButton") as Control)
	await _click((_game.get_screen() as HelpScreen).get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "«¡A explorar!» abre el mapa")
	await _click(_header_back())


func _walk_options() -> void:
	var title_buttons: Array = [_find(&"PlayButton"), _find(&"HelpButton"), _find(&"OptionsButton")]
	_check(_none_overlap(title_buttons), "los botones de la portada no se tocan")
	for button: Control in title_buttons:
		_check_inside_screen(button, "portada: %s" % button.name)
	await _click(_find(&"OptionsButton") as Control)
	var options := _game.get_screen() as OptionsScreen
	_check(options != null and options.get_header().get_title() == "Opciones" and options.get_difficulty_selector() != null,
		"«Opciones» incluye la dificultad")
	var options_right := options.get_header().find_child("RightButton", true, false) as Button
	_check(options_right.disabled and options_right.icon == null, "«Opciones» no muestra el botón de bocina en la cabecera")
	_check_options_layout(options, "opciones")
	await _screenshot("auxiliar_02_opciones")
	var master_bus := AudioServer.get_bus_index(&"Master")
	var music_bus := AudioServer.get_bus_index(&"Music")
	var voice_bus := AudioServer.get_bus_index(&"Voice")
	await _click(options.get_sound_switch())
	_check(_is_muted() and not AudioServer.is_bus_mute(master_bus) and not AudioServer.is_bus_mute(music_bus)
		and not AudioServer.is_bus_mute(voice_bus) and not options.get_sound_switch().is_on and options.get_sound_switch().text == "No",
		"el interruptor silencia solo los efectos de sonido")
	await _click(options.get_sound_switch())
	_check(not _is_muted() and options.get_sound_switch().is_on, "los efectos de sonido vuelven")
	await _click(options.get_music_switch())
	_check(AudioServer.is_bus_mute(music_bus) and not _is_muted() and not AudioServer.is_bus_mute(voice_bus)
		and not options.get_music_switch().is_on and not GameSettings.load_from(_settings_path()).music_enabled,
		"la música se apaga sola, sin los demás sonidos")
	await _click(options.get_music_switch())
	_check(not AudioServer.is_bus_mute(music_bus) and options.get_music_switch().is_on, "la música vuelve")
	await _click(options.get_voice_switch())
	_check(not PromptNarrator.is_enabled and AudioServer.is_bus_mute(voice_bus) and not options.get_voice_switch().is_on
		and not _is_muted() and not AudioServer.is_bus_mute(music_bus),
		"la lectura se desactiva sin silenciar los sonidos ni la música")
	_check(not GameSettings.load_from(_settings_path()).voice_enabled, "la lectura se guarda al tocarla")
	await _screenshot("auxiliar_03_opciones_sin_lectura")
	await _click(options.get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE, "«Listo» vuelve a la portada")
	await _reopen_game()
	await _click(_find(&"OptionsButton") as Control)
	options = _game.get_screen() as OptionsScreen
	_check(not options.get_voice_switch().is_on, "el ajuste sigue tras cerrar el juego")
	_game.show_letter_message()
	_check(not AudioManager.is_trivia_voice_playing() and not _dialog().is_open(), "sin lectura, la carta se abre en silencio y sin avisos")
	await _click((_game.get_screen() as LetterMessageScreen).get_listen_button())
	_check(_dialog().is_open() and _dialog().get_text().contains("desactivada"), "la carta explica que la lectura está desactivada")
	await _close_dialog()


func _walk_locked_point() -> void:
	_game.show_level(0)
	await _click(_level_view().get_marker(2))
	_check(_dialog().get_title() == "¡Aún no está disponible!"
		and _dialog().get_text() == "Primero completa el desafío 2.", "un desafío bloqueado explica qué falta")
	var panel := _dialog().get_extra() as RewardPanel
	_check(panel.get_title() == "Desafío 1" and panel.get_text() == "Disponible para explorar", "señala el desafío disponible")
	_check_dialog("bloqueado", ["Ir al desafío disponible", "Entendido"])
	await _screenshot("auxiliar_04_bloqueado")
	await _choose(1)
	_check(not _dialog().is_open() and _game.get_screen_kind() == GameFlow.Screen.LEVEL, "«Entendido» sigue en la zona")
	await _click(_level_view().get_marker(2))
	await _choose(0)
	_check(_session() != null and _session().get_point_index() == 0, "«Ir al desafío disponible» lo abre")


func _walk_pause() -> void:
	_check(not (_find(&"AudioButton") as Control).visible, "sin lectura no se ofrece escuchar la consigna")
	await _solve_and_continue()
	var session := _session()
	var trivia_round := _round()
	await _solve()
	await _wait_shield()
	_double_click(_header_back())
	await _frames()
	_check(_dialog().is_open() and _dialog().get_title() == "¿Necesitas una pausa?", "la cabecera del reto abre la pausa")
	_check((_dialog().get_extra() as RewardPanel).get_title() == "Reto 2 de 3", "la pausa dice el reto")
	_check_dialog("pausa", ["Continuar reto", "Ajustes de audio", "Volver a la zona"])
	await _screenshot("auxiliar_05_pausa")
	# Un doble toque en «Continuar reto» no debe tocar el reto que hay debajo.
	await _wait(InfoDialog.CLOSE_GUARD_MSEC / 1000.0)
	_double_click(_dialog().get_choice_buttons()[0])
	await _frames()
	_check(not _dialog().is_open() and _game.get_tap_shield().is_blocking(), "al continuar se ignora un segundo toque")
	_check(_session() == session and _round() == trivia_round and trivia_round.is_solved(), "el reto sigue como estaba")


func _walk_audio_from_pause() -> void:
	var trivia_round := _round()
	await _click(_header_back())
	await _choose(1)
	var audio := _game.get_audio_settings()
	_check(audio != null and audio.get_header().get_title() == "Ajustes de audio" and audio.get_difficulty_selector() == null,
		"la pausa abre los ajustes de audio, sin dificultad")
	var audio_right := audio.get_header().find_child("RightButton", true, false) as Button
	_check(audio_right.disabled and audio_right.icon == null, "«Ajustes de audio» no muestra el botón de bocina en la cabecera")
	_check_options_layout(audio, "ajustes de audio")
	await _screenshot("auxiliar_06_ajustes_audio")
	await _click(audio.get_music_switch())
	_check(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Music")), "la música se apaga desde la pausa")
	await _click(audio.get_music_switch())
	await _click(audio.get_voice_switch())
	_check(PromptNarrator.is_enabled and audio.get_voice_switch().is_on, "se reactiva la lectura desde la pausa")
	await _click(audio.get_sound_switch())
	_check(_is_muted() and not audio.get_sound_switch().is_on, "se silencian los sonidos desde la pausa")
	await _click(audio.get_sound_switch())
	await _click(audio.get_primary_button())
	_check(_game.get_audio_settings() == null and _dialog().get_title() == "¿Necesitas una pausa?", "«Listo» vuelve a la pausa")
	await _choose(0)
	_check(_round() == trivia_round and trivia_round.is_solved() and (_find(&"AudioButton") as Control).visible,
		"el reto sigue igual y vuelve a ofrecer la lectura")
	# El icono de bocina en la cabecera del reto abre el modal compacto de ajustes de audio.
	var trivia_audio_btn := _round().get_header().get_right_extra_button()
	_check(trivia_audio_btn.visible and trivia_audio_btn.icon == ScreenSound.SOUND_ON_ICON,
		"el reto muestra el botón de bocina en la esquina superior derecha")
	await _click(trivia_audio_btn)
	var modal := _game.get_audio_modal()
	_check(modal.is_open() and _session().process_mode == Node.PROCESS_MODE_DISABLED,
		"la bocina del reto abre el modal compacto y detiene el reto")
	await _click(modal.get_voice_switch())
	_check(not PromptNarrator.is_enabled and not (_find(&"AudioButton") as Control).visible,
		"el modal del reto actualiza la lectura en voz alta al instante")
	await _click(modal.get_voice_switch())
	await _wait(AudioSettingsModal.CLOSE_GUARD_MSEC / 1000.0)
	await _click(modal.get_close_button())
	_check(not modal.is_open() and _session().process_mode == Node.PROCESS_MODE_INHERIT
		and (_find(&"AudioButton") as Control).visible, "cerrar el modal reanuda el reto")


func _walk_exit() -> void:
	await _click(_header_back())
	await _choose(2)
	_check(_dialog().get_title() == "¿Volver a la zona?" and _dialog().get_text().contains("se conservan"), "salir pide confirmación")
	_check_dialog("salida", ["Seguir jugando", "Volver a la zona"])
	await _screenshot("auxiliar_07_salida")
	await _choose(0)
	_check(_session() != null and _session().get_exercise_index() == 1, "«Seguir jugando» sigue en el reto")
	await _leave_point()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "al confirmar vuelve a la zona")
	_check(_saved().get_completed_exercises(_level(0), 0) == 2, "conserva también el reto resuelto sin «Continuar»")
	await _click(_level_view().get_marker(1))
	_check((_dialog().get_extra() as RewardPanel).get_text() == "En curso", "el aviso de bloqueo dice que el desafío 1 está en curso")
	await _choose(0)
	_check(_session().get_exercise_index() == 2, "se reanuda en el reto pendiente")
	await _leave_point()
	_check(_saved().get_completed_exercises(_level(0), 0) == 2, "salir sin resolver no suma avance")


func _walk_replay() -> void:
	_complete_points(_game.get_progress(), _level(0), 1)
	_game.get_progress().record_exercise(_level(0), 0, 2)
	_save()
	_game.show_level(0)
	await _click(_level_view().get_marker(0))
	_check(_dialog().get_title() == "¿Explorar otra vez?"
		and (_dialog().get_extra() as RewardPanel).get_title() == "Desafío 1 completado", "un desafío completado ofrece repetirlo")
	_check_dialog("repetición", ["¡Repetir desafío!", "Volver a la zona"])
	await _screenshot("auxiliar_08_repetir")
	await _choose(1)
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL and not _dialog().is_open(), "se puede no repetir")
	await _click(_level_view().get_marker(0))
	await _choose(0)
	_check(_session().is_replay() and _session().get_exercise_index() == 0, "«¡Repetir desafío!» empieza desde el primero")
	await _solve()
	await _click(_header_back())
	await _choose(2)
	_check(_dialog().get_text().contains("ya está completado"), "al salir recuerda que el desafío ya está completado")
	await _choose(1)
	_check(_saved().is_point_completed(_level(0), 0) and _game.get_screen_kind() == GameFlow.Screen.LEVEL, "repetir no cambia el avance")


## Salir con el último reto ya resuelto termina el desafío, con su recompensa.
func _walk_leave_on_last_exercise() -> void:
	var count := _level(0).get_point_for(1, Difficulty.JUNIOR).get_exercise_count()
	for exercise_index in count - 1:
		_game.get_progress().record_exercise(_level(0), 1, exercise_index)
	_game.open_point(1)
	await _solve()
	await _leave_point()
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT_DONE and _saved().is_point_completed(_level(0), 1),
		"salir con el último reto resuelto completa el desafío")


func _walk_wide() -> void:
	await _resize_window(WIDE_SIZE)
	_game.show_help()
	await _wait_shield()
	_check_reward_layout(_game.get_screen() as RewardScreen, "instrucciones en ancho")
	_game.show_options()
	await _wait_shield()
	_check_options_layout(_game.get_screen() as OptionsScreen, "opciones en ancho")
	_game.open_point(2)
	await _click(_header_back())
	_check_dialog("pausa en ancho", ["Continuar reto", "Ajustes de audio", "Volver a la zona"])
	await _screenshot("auxiliar_09_pausa_ancha")
	await _resize_window(PORTRAIT_SIZE)


func _check_options_layout(screen: OptionsScreen, context: String) -> void:
	_check_reward_layout(screen, context)
	for button: Control in [screen.get_sound_switch(), screen.get_music_switch(), screen.get_voice_switch()]:
		_check_inside_screen(button, "%s: interruptor" % context)
		_check(button.size.x >= MIN_TOUCH and button.size.y >= MIN_TOUCH, "%s: el interruptor es cómodo de tocar" % context)


func _check_dialog(context: String, texts: Array) -> void:
	var buttons := _dialog().get_choice_buttons()
	_check(buttons.map(func(button: FooterAction) -> String: return button.get_title()) == texts, "%s: ofrece sus acciones" % context)
	_check(not _dialog().get_close_button().visible and _none_overlap(buttons), "%s: los botones no se tocan" % context)
	_check_inside_screen(_dialog().find_child("Card", true, false) as Control, "%s: el aviso" % context)
	_check(buttons.all(func(button: FooterAction) -> bool: return button.size.y >= MIN_TOUCH), "%s: botones cómodos de tocar" % context)


func _is_muted() -> bool:
	return AudioServer.is_bus_mute(AudioServer.get_bus_index(&"SFX"))
