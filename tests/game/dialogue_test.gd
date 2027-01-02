extends GameFlowTestBase
## Las escenas de Sofía y Mateo dentro del juego: cuándo aparece cada una, que solo salga una vez por
## dificultad, que se guarde al terminarla o saltarla y que no estorbe al resto del recorrido.
## Ejecutar: godot --path . res://tests/game/dialogue_test.tscn

const CATALOG: DialogueCatalog = preload("res://data/dialogos/catalogo.tres")
const REAL_EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")


func _open_game() -> void:
	await super()
	var expedition := TEST_EXPEDITION.duplicate() as ExpeditionData
	expedition.dialogues = CATALOG
	_game.expedition = expedition


func _run() -> void:
	_check(REAL_EXPEDITION.dialogues == CATALOG, "la expedición real lleva los diálogos")
	_check_old_file()
	await _walk_replay_locked()
	await _walk_intro()
	await _walk_interrupted()
	await _walk_levels()
	await _walk_finale()
	await _walk_replay_unlocked()
	await _walk_difficulty()
	await _walk_replay_other_mode()
	await _walk_voice_setting()
	await _walk_save_failure()
	await _walk_debug()
	GameSettings.new(_settings_path()).clear()
	GameSettings.new(_settings_path()).apply()
	_clear_files()
	_run_finished = true


func _check_old_file() -> void:
	for extra: String in ['', ', "seen_dialogues": "mal"', ', "seen_dialogues": [3, null]']:
		var file := FileAccess.open(_store().path, FileAccess.WRITE)
		file.store_string('{ "version": 4, "points": {}, "delivered_seals": [], "letter_opened": false%s }' % extra)
		file.close()
		_check(_saved().get_seen_dialogues().is_empty(), "un avance sin diálogos válidos se lee igual (%s)" % extra)
	_store().clear()


## Sin avance, «Diálogos» muestra las doce escenas con candado y explica cómo descubrirlas.
func _walk_replay_locked() -> void:
	_game.show_title()
	await _wait(0.6)
	await _screenshot("dialogos_00_portada")
	var title_buttons: Array = [_find(&"PlayButton"), _find(&"HelpButton"), _find(&"OptionsButton"), _find(&"DialoguesButton")]
	_check(_none_overlap(title_buttons), "los botones de la portada no se tocan")
	for button: Control in title_buttons:
		_check_inside_screen(button, "portada: %s" % button.name)
	await _wait_shield()
	_double_click(_find(&"DialoguesButton") as Control)
	await _frames()
	var screen := _game.get_screen() as DialoguesScreen
	_check(screen != null and not _dialogue().is_open(), "«Diálogos» se abre desde la portada, sin reproducir nada")
	_check(screen.get_dialogue_buttons().size() == CATALOG.sequences.size(), "están todas las escenas")
	_check_reward_layout(screen, "diálogos")
	_check(_none_overlap(screen.get_dialogue_buttons()), "diálogos: los botones no se tocan")
	await _wait(0.4)
	await _screenshot("dialogos_01_bloqueados")
	for case: Array in [[&"intro_juego", "Empieza la expedición"], [&"n2_inicio", _level(1).title],
			[&"n3_fin", "sello de %s" % _level(2).title], [&"final_juego", "Carta Sellada"]]:
		await _click(screen.get_dialogue_button(case[0]))
		_check(_dialog().is_open() and _dialog().get_text().contains(case[1]) and not _dialogue().is_open(),
			"%s: explica cómo descubrirla" % case[0])
		await _close_dialog()
	await _click(_header_back())
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE, "«Volver» lleva a la portada")
	await _walk_explorers()
	await _walk_help_panel()


## Tocar a Sofía o a Mateo reacciona y abre la misma página, una sola vez.
func _walk_explorers() -> void:
	for reduces_motion: bool in [false, true]:
		JuiceFx.reduce_motion = reduces_motion
		for is_boy: bool in [true, false]:
			_game.show_title()
			await _wait_shield()
			await _wait(0.5)
			var logo := _find(&"Logo") as TitleLogo
			var requests := [0]
			logo.explorer_greeted.connect(func() -> void: requests[0] += 1)
			var rig: ExplorerRig = logo.get_boy() if is_boy else logo.get_girl()
			var button := logo.get_boy_button() if is_boy else logo.get_girl_button()
			var who := String(rig.name)
			_check(button.get_global_rect().is_equal_approx(rig.get_global_rect()), "%s se toca sobre su figura" % who)
			_double_click(button)
			_check(rig.get_expression() == &"risa", "%s ríe al tocarlo" % who)
			if not reduces_motion:
				_check(_game.get_screen_kind() == GameFlow.Screen.TITLE, "%s: la reacción se alcanza a ver" % who)
				await _wait(0.12)
				await _screenshot("dialogos_03_toque_%s" % who)
				await _wait(TitleLogo.GREETING_SECONDS)
			await _frames()
			_check(_game.get_screen_kind() == GameFlow.Screen.DIALOGUES and requests[0] == 1, "%s abre «Diálogos» una vez" % who)
	JuiceFx.reduce_motion = false
	# Si se elige otra cosa durante la reacción, no la interrumpe.
	_game.show_title()
	await _click((_find(&"Logo") as TitleLogo).get_boy_button())
	_game.show_options()
	await _wait(TitleLogo.GREETING_SECONDS + 0.2)
	_check(_game.get_screen_kind() == GameFlow.Screen.OPTIONS, "salir durante la reacción no abre «Diálogos»")


func _walk_help_panel() -> void:
	_game.show_help()
	var help := _game.get_screen() as HelpScreen
	_check(help.get_panels().size() == 5 and help.get_panels()[4].get_title() == "Escucha a Sofía y Mateo", "«Cómo jugar» explica cómo repetirlos")
	await _wait(0.4)
	_check_reward_layout(help, "cómo jugar con diálogos")
	await _screenshot("dialogos_04_como_jugar")
	_game.show_title()


## Con la expedición completa se repite cualquiera, sin guardar nada.
func _walk_replay_unlocked() -> void:
	_game.show_title()
	await _click(_find(&"DialoguesButton") as Control)
	var screen := _game.get_screen() as DialoguesScreen
	await _wait(0.4)
	await _screenshot("dialogos_02_disponibles")
	for sequence in CATALOG.sequences:
		await _wait_shield()
		_double_click(screen.get_dialogue_button(sequence.id))
		_check(_is_showing(sequence.id) and _dialogue().get_line_index() == 0, "«%s» se repite desde el principio" % sequence.id)
		await _skip()
	await _click(screen.get_dialogue_button(&"intro_juego"))
	await _finish_dialogue()
	_check(_game.get_screen() == screen, "al terminar sigue en «Diálogos»")
	_game.call("_on_modal_voice_toggled")
	_check(screen.get_hero_text() == DialoguesScreen.NO_VOICE_TEXT, "avisa si la lectura en voz alta está desactivada")
	_check_reward_layout(screen, "diálogos sin voz")
	await _click(screen.get_dialogue_button(&"intro_juego"))
	_check(_is_showing(&"intro_juego") and not _dialogue().is_speaking(), "sin lectura en voz alta se puede leer")
	await _skip()
	_game.call("_on_modal_voice_toggled")
	await _click(screen.get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE, "el pie vuelve a la portada")


## Lo visto en un modo se repite en el otro, pero allí su presentación sigue pendiente.
func _walk_replay_other_mode() -> void:
	_game.show_dialogues()
	var screen := _game.get_screen() as DialoguesScreen
	await _click(screen.get_dialogue_button(&"n3_inicio"))
	_check(_is_showing(&"n3_inicio"), "se repite una escena vista solo en el otro modo")
	await _skip()
	_check(not _game.get_progress().has_seen_dialogue(&"n3_inicio")
		and not _saved(Difficulty.SENIOR).has_seen_dialogue(&"n3_inicio"), "repetirla no la da por vista en este modo")


func _walk_intro() -> void:
	_check(not _dialogue().is_open(), "la portada no tiene diálogo")
	await _click(_find(&"PlayButton") as Control)
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP and _is_showing(&"intro_juego"), "la primera vez, el mapa abre con la presentación")
	await _screenshot("dialogo_juego_01_intro")
	await _click(_map().get_marker(0))
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP and not _dialogue().is_typing(), "el toque completa el texto y no llega al mapa")
	await _finish_dialogue()
	_check(_game.get_tap_shield().is_blocking(), "al cerrar se ignora un segundo toque")
	_check(_saved().has_seen_dialogue(&"intro_juego"), "queda guardada como vista")
	_game.show_map()
	_check(not _dialogue().is_open(), "no se repite al volver al mapa")


## Salir de la pantalla a mitad no la da por vista.
func _walk_interrupted() -> void:
	_game.show_level(0)
	_check(_is_showing(&"n1_inicio"), "al abrir la zona 1 lo presentan")
	_game.show_map()
	_check(not _dialogue().is_open() and not _saved().has_seen_dialogue(&"n1_inicio"), "si se interrumpe, no cuenta como vista")


func _walk_levels() -> void:
	for level_index in 5:
		var number := level_index + 1
		_game.show_level(level_index)
		_check(_is_showing(StringName("n%d_inicio" % number)), "zona %d: presentación" % number)
		await _screenshot("dialogo_juego_02_n%d_inicio" % number)
		await _skip()
		_check(_saved().has_seen_dialogue(StringName("n%d_inicio" % number)), "zona %d: saltada también queda vista" % number)
		_game.show_level(level_index)
		_check(not _dialogue().is_open(), "zona %d: no se repite" % number)
		_complete_points(_game.get_progress(), _level(level_index), _level(level_index).get_point_count())
		_game.show_level_complete()
		_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL_DONE and _is_showing(StringName("n%d_fin" % number)),
			"zona %d: celebran el sello" % number)
		await _wait(0.5)
		await _screenshot("dialogo_juego_03_n%d_fin" % number)
		await _skip()
	await _click((_game.get_screen() as LevelCompleteScreen).get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.SEALS_READY and not _dialogue().is_open(), "después el recorrido sigue como siempre")
	_game.get_progress().clear_seen_dialogues()
	_game.show_level(0)
	_check(not _dialogue().is_open(), "una zona ya completada no se presenta")


func _walk_finale() -> void:
	_game.get_progress().open_letter(_expedition())
	_game.show_letter_message()
	_check(not _dialogue().is_open(), "el mensaje de la carta se lee sin interrupciones")
	await _click((_game.get_screen() as LetterMessageScreen).get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.SUMMARY and _is_showing(&"final_juego"), "tras el mensaje se despiden")
	await _screenshot("dialogo_juego_04_final")
	await _finish_dialogue()
	_game.show_summary()
	_check(not _dialogue().is_open(), "la despedida no se repite")


func _walk_difficulty() -> void:
	_game.call("_on_difficulty_selected", Difficulty.SENIOR)
	_game.show_map()
	_check(_is_showing(&"intro_juego"), "la otra dificultad tiene su propia presentación")
	await _skip()
	_check(_saved(Difficulty.SENIOR).get_seen_dialogues() == PackedStringArray(["intro_juego"])
		and _saved().has_seen_dialogue(&"final_juego"), "cada dificultad guarda las suyas")
	await _reopen_game()
	_game.show_map()
	_check(not _dialogue().is_open(), "siguen vistas tras cerrar el juego")


func _walk_voice_setting() -> void:
	for case: Array in [[true, true], [false, true], [true, false]]:
		_game.get_settings().voice_enabled = case[0]
		_game.get_settings().sound_enabled = case[1]
		_game.show_level(0)
		_check(_dialogue().voice_enabled == case[0], "voz depende solo de lectura %s (sonidos %s)" % case)
	_game.get_settings().sound_enabled = true
	_game.get_settings().voice_enabled = true
	_game.show_map()


func _walk_save_failure() -> void:
	DirAccess.make_dir_absolute(_store(Difficulty.SENIOR).path + ".tmp")
	_game.show_level(0)
	await _skip()
	_check(not _dialog().is_open() and _game.get_progress().has_seen_dialogue(&"n1_inicio"), "si no se puede guardar, no se interrumpe al niño")
	_game.show_level(0)
	_check(not _dialogue().is_open(), "y no se repite en la misma partida")
	DirAccess.remove_absolute(_store(Difficulty.SENIOR).path + ".tmp")


func _walk_debug() -> void:
	if not GameSettings.DEBUG_OPTION:
		return
	var debug_store := ProgressStore.for_difficulty(Difficulty.SENIOR, _progress_format().replace("user://", "user://debug_"))
	debug_store.clear()
	for attempt in 2:
		await _toggle_debug()
		_game.show_map()
		_check(_is_showing(&"intro_juego"), "al activar el modo debug se vuelven a ver (%d)" % (attempt + 1))
		await _skip()
		await _toggle_debug()
	_check(_saved(Difficulty.SENIOR).has_seen_dialogue(&"intro_juego"), "el avance normal no cambia")
	debug_store.clear()


func _toggle_debug() -> void:
	_game.show_options()
	await _click((_game.get_screen() as OptionsScreen).get_debug_switch())


func _skip() -> void:
	await _ready_for_tap()
	await _click(_dialogue().get_skip_button())
	_check(not _dialogue().is_open(), "«Saltar» cierra el diálogo")


## Lo recorre entero con «Siguiente», como un niño.
func _finish_dialogue() -> void:
	while _dialogue().is_open():
		await _ready_for_tap()
		await _click(_dialogue().get_next_button())


func _ready_for_tap() -> void:
	await _wait_shield()
	while _dialogue().is_open() and not _dialogue().is_accepting_input():
		await get_tree().process_frame


func _is_showing(id: StringName) -> bool:
	return _dialogue().is_open() and _dialogue().get_sequence().id == id


func _dialogue() -> DialogueOverlay:
	return _game.get_dialogue()
