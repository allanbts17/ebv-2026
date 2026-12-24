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
	await _walk_intro()
	await _walk_interrupted()
	await _walk_levels()
	await _walk_finale()
	await _walk_difficulty()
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
	_check(_is_showing(&"n1_inicio"), "al abrir el nivel 1 lo presentan")
	_game.show_map()
	_check(not _dialogue().is_open() and not _saved().has_seen_dialogue(&"n1_inicio"), "si se interrumpe, no cuenta como vista")


func _walk_levels() -> void:
	for level_index in 5:
		var number := level_index + 1
		_game.show_level(level_index)
		_check(_is_showing(StringName("n%d_inicio" % number)), "nivel %d: presentación" % number)
		await _screenshot("dialogo_juego_02_n%d_inicio" % number)
		await _skip()
		_check(_saved().has_seen_dialogue(StringName("n%d_inicio" % number)), "nivel %d: saltada también queda vista" % number)
		_game.show_level(level_index)
		_check(not _dialogue().is_open(), "nivel %d: no se repite" % number)
		_complete_points(_game.get_progress(), _level(level_index), _level(level_index).get_point_count())
		_game.show_level_complete()
		_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL_DONE and _is_showing(StringName("n%d_fin" % number)),
			"nivel %d: celebran el sello" % number)
		await _wait(0.5)
		await _screenshot("dialogo_juego_03_n%d_fin" % number)
		await _skip()
	await _click((_game.get_screen() as LevelCompleteScreen).get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.SEALS_READY and not _dialogue().is_open(), "después el recorrido sigue como siempre")
	_game.get_progress().clear_seen_dialogues()
	_game.show_level(0)
	_check(not _dialogue().is_open(), "un nivel ya completado no se presenta")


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
		_check(_dialogue().voice_enabled == (case[0] and case[1]), "voz con lectura %s y sonidos %s" % case)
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
