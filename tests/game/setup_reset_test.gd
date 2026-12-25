extends GameFlowTestBase
## La configuración inicial (solo la primera vez), «Borrar avance» en «Opciones» y la escritura
## segura de los ajustes.
## Ejecutar: godot --path . res://tests/game/setup_reset_test.tscn

const JUNIOR := Difficulty.JUNIOR
const SENIOR := Difficulty.SENIOR


func _setup() -> void:
	_skips_setup = false
	await super()


func _clear_files() -> void:
	super()
	_debug_store().clear()


func _debug_store() -> ProgressStore:
	return ProgressStore.for_difficulty(JUNIOR, _progress_format().replace("user://", "user://debug_"))


func _run() -> void:
	await _walk_setup()
	await _walk_known_players()
	_check_settings_write()
	await _walk_reset()
	await _walk_reset_failure()
	await _walk_debug_reset()
	GameSettings.new(_settings_path()).apply()
	_clear_files()
	_run_finished = true


func _walk_setup() -> void:
	var setup := _options()
	_check(_game.get_screen_kind() == GameFlow.Screen.SETUP and setup != null, "la primera vez abre la configuración inicial")
	_check(setup.get_header().get_title() == "Prepara tu aventura", "no se llama «Opciones»")
	_check(setup.get_reset_button() == null and setup.get_debug_switch() == null and not setup.get_secondary_button().visible
		and (_header_back() as Button).disabled, "solo ofrece los ajustes y «¡Listo!»")
	_check_reward_layout(setup, "configuración inicial")
	await _screenshot("inicio_01_configuracion")
	await _click(setup.get_difficulty_selector().get_button(SENIOR))
	await _click(setup.get_music_switch())
	await _click(setup.get_untimed_switch())
	var saved := GameSettings.load_from(_settings_path())
	_check(saved.difficulty == SENIOR and not saved.music_enabled and not saved.timer_enabled and not saved.setup_done,
		"cada ajuste se guarda al tocarlo, sin dar la configuración por terminada")
	await _reopen_game()
	setup = _options()
	_check(_game.get_screen_kind() == GameFlow.Screen.SETUP and setup.get_difficulty_selector().get_selected() == SENIOR
		and not setup.get_music_switch().is_on, "si se cerró a medias vuelve a salir, con lo elegido")
	await _resize_window(WIDE_SIZE)
	_check_reward_layout(setup, "configuración inicial en ancho")
	await _resize_window(PORTRAIT_SIZE)
	await _wait_shield()
	_double_click(setup.get_primary_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE and GameSettings.load_from(_settings_path()).setup_done,
		"«¡Listo!» lleva a la portada y queda guardado")
	await _reopen_game()
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE and _game.get_progress().difficulty == SENIOR,
		"la segunda vez abre la portada con el modo elegido")


## Quien ya jugaba antes de esta pantalla no la ve.
func _walk_known_players() -> void:
	_write_settings('{ "sound_enabled": true, "difficulty": "senior" }')
	await _reopen_game()
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE, "con ajustes de una versión anterior abre la portada")
	_clear_files()
	var progress := ExpeditionProgress.new()
	_complete_points(progress, _level(0), 1)
	_store().save(progress)
	await _reopen_game()
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE and _game.get_progress().is_point_completed(_level(0), 0),
		"con avance y sin ajustes también, y lo conserva")
	_write_settings("{ dañado")
	await _reopen_game()
	_check(_game.get_screen_kind() == GameFlow.Screen.SETUP and _game.get_progress().is_point_completed(_level(0), 0),
		"con los ajustes dañados se vuelven a pedir, sin tocar el avance")


func _check_settings_write() -> void:
	var settings := GameSettings.new(_settings_path())
	settings.difficulty = SENIOR
	_check(settings.save() and not FileAccess.file_exists(settings.path + ".tmp"), "los ajustes se guardan sin dejar temporal")
	DirAccess.make_dir_absolute(settings.path + ".tmp")
	settings.difficulty = JUNIOR
	_check(not settings.save() and GameSettings.load_from(settings.path).difficulty == SENIOR,
		"si falla la escritura, los ajustes anteriores siguen intactos")
	DirAccess.remove_absolute(settings.path + ".tmp")


func _walk_reset() -> void:
	_clear_files()
	_skips_setup = true
	for difficulty in Difficulty.ALL:
		var progress := ExpeditionProgress.new()
		progress.difficulty = difficulty
		for level in _expedition().levels:
			_complete_points(progress, level, level.get_point_count())
			progress.deliver_seal(level)
		progress.open_letter(_expedition())
		progress.mark_dialogue_seen(DialogueCatalog.INTRO)
		progress.scores.submit(ExpeditionProgress.point_key(_level(0), 0), 500)
		_store(difficulty).save(progress)
	await _reopen_game()
	await _click(_find(&"OptionsButton") as Control)
	_check_reward_layout(_options(), "opciones con «Borrar avance»")
	var button := _options().get_reset_button()
	_check(button.size.y >= MIN_TOUCH and _none_overlap([button, _options().get_difficulty_selector()]), "«Borrar avance» es cómodo de tocar")
	await _wait(0.4)
	await _screenshot("inicio_02_opciones")
	await _click(button)
	_check(_titles() == ["Fácil · 25 de 25 desafíos", "Normal · 25 de 25 desafíos", "Cancelar"], "pregunta qué modo borrar y dice su avance")
	await _wait(0.4)
	await _screenshot("inicio_03_elegir_modo")
	await _choose(2)
	_check(not _dialog().is_open() and not _saved().is_empty(), "«Cancelar» no borra nada")
	await _click(button)
	# Un doble toque al elegir el modo no debe llegar a la confirmación.
	await _wait(InfoDialog.CLOSE_GUARD_MSEC / 1000.0)
	await _wait_shield()
	_double_click(_dialog().get_choice_buttons()[1])
	await _frames()
	_check(_dialog().is_open() and _dialog().get_title() == "¿Borrar el avance de Normal?"
		and _dialog().get_text().contains("No se puede deshacer") and not _saved(SENIOR).is_empty(), "advierte antes de borrar")
	_check(_titles() == ["No, conservarlo", "Sí, borrar todo"]
		and _dialog().get_choice_buttons()[1].look == FooterAction.Look.CORAL, "la acción principal es conservarlo")
	await _wait(0.4)
	await _screenshot("inicio_04_advertencia")
	await _choose(0)
	_check(not _dialog().is_open() and not _saved(SENIOR).is_empty(), "«No, conservarlo» no borra nada")
	await _reset(1)
	_check(_dialog().get_title() == "Avance borrado" and _is_blank(_saved(SENIOR)), "borra el modo que no se está jugando")
	_check(_saved(JUNIOR).is_letter_opened() and _game.get_progress().is_letter_opened(), "el otro modo no cambia")
	await _close_dialog()
	await _reset(0)
	_check(_is_blank(_saved(JUNIOR)) and _is_blank(_game.get_progress()), "borra el modo elegido, también en la partida abierta")
	await _close_dialog()
	await _reopen_game()
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE and _is_blank(_game.get_progress()),
		"al reabrir sigue vacío y no repite la configuración inicial")


func _walk_reset_failure() -> void:
	_complete_points(_game.get_progress(), _level(0), 2)
	_save()
	await _click(_find(&"OptionsButton") as Control)
	DirAccess.make_dir_absolute(_store().path + ".tmp")
	await _reset(0)
	_check(_dialog().get_title() == "No se pudo borrar" and _game.get_progress().count_completed_points(_level(0)) == 2
		and _saved().count_completed_points(_level(0)) == 2, "si falla, avisa y conserva todo el avance")
	DirAccess.remove_absolute(_store().path + ".tmp")
	await _choose(0)
	_check(_dialog().get_title() == "Avance borrado" and _is_blank(_saved()), "reintentar lo borra")
	await _close_dialog()


func _walk_debug_reset() -> void:
	if not GameSettings.DEBUG_OPTION:
		return
	_complete_points(_game.get_progress(), _level(0), 1)
	_save()
	await _click(_options().get_debug_switch())
	_complete_points(_game.get_progress(), _level(0), 3)
	_debug_store().save(_game.get_progress())
	await _reset(0)
	_check(_is_blank(_debug_store().load_progress()) and _saved().count_completed_points(_level(0)) == 1,
		"con el modo debug solo borra el avance de debug")
	await _close_dialog()


func _reset(choice_index: int) -> void:
	await _click(_options().get_reset_button())
	await _choose(choice_index)
	await _choose(1)


func _is_blank(progress: ExpeditionProgress) -> bool:
	return progress.is_empty() and progress.get_seen_dialogues().is_empty() \
			and progress.scores.get_best(ExpeditionProgress.point_key(_level(0), 0)) == 0


func _titles() -> Array:
	return _dialog().get_choice_buttons().map(func(button: FooterAction) -> String: return button.get_title())


func _options() -> OptionsScreen:
	return _game.get_screen() as OptionsScreen


func _write_settings(content: String) -> void:
	var file := FileAccess.open(_settings_path(), FileAccess.WRITE)
	file.store_string(content)
	file.close()
