extends FlowTestBase
## Letra y botones mínimos (DESIGN.md §4 y §6) en las pantallas y en todos los retos. Se mide en
## 720 × 1280, la ventana con menos alto lógico: si ahí cabe, cabe en las demás. En cada reto se
## prueban también los avisos más largos: error con pista, ayuda y explicación. Una pantalla nueva
## de `GameFlow` hace fallar la prueba hasta agregarla a `_check_screens`. Los mínimos los aprobó
## Allan: si algo falla, se corrige la composición, no el mínimo ni la prueba.
## Ejecutar: godot --path . res://tests/ui/readable_text_test.tscn

const MIN_FONT_SIZE := 28
## Los nombres muy largos de un objeto móvil o una carta se ajustan a su espacio.
const MIN_FITTED_SIZE := 26
const MIN_TOUCH := 96.0
## Piezas de una cuadrícula llena: las letras y el rompecabezas.
const MIN_PIECE_TOUCH := 86.0
## Solo para adultos: no siguen los mínimos.
const TOOL_SCREENS: Array[GameFlow.Screen] = [GameFlow.Screen.LABS, GameFlow.Screen.LAB]
const TOOL_FOLDERS: PackedStringArray = ["res://scenes/debug", "res://scenes/lab"]
const SOURCE_FOLDERS: PackedStringArray = ["res://scenes", "res://scripts", "res://assets/theme", "res://data"]
## Piso del ajuste automático de los objetos móviles; lo que se ve lo mide `MIN_FITTED_SIZE`.
const FITTED_SOURCES: PackedStringArray = ["res://scenes/trivia/arcade/arcade_item.gd"]
const DIALOGUE_PATH := "res://data/dialogos/intro_juego.tres"
const SESSION_SCENE: PackedScene = preload("res://scenes/point/point_session.tscn")

var _game: GameFlow


func _setup() -> void:
	get_window().size = Vector2i(720, 1280)
	var settings := GameSettings.new("user://readable_text_test_settings.json")
	settings.voice_enabled = false
	settings.reduce_motion = true
	settings.setup_done = true
	settings.save()
	_game = (load("res://scenes/game/game.tscn") as PackedScene).instantiate() as GameFlow
	_game.progress_path_format = "user://readable_text_test_%s.json"
	_game.settings_path = settings.path
	var expedition := _game.expedition.duplicate() as ExpeditionData
	expedition.dialogues = null
	_game.expedition = expedition
	add_child(_game)
	await _frames()


func _run() -> void:
	_check_sources()
	await _check_screens()
	await _check_overlays()
	for level: LevelData in _game.expedition.levels:
		for point_index in level.get_point_count():
			var junior := level.get_point_for(point_index, Difficulty.JUNIOR)
			var senior := level.get_point_for(point_index, Difficulty.SENIOR)
			for index in junior.get_exercise_count():
				await _check_exercise(junior.get_exercise(index), level.get_point_caption(point_index))
				if senior.get_exercise(index) != junior.get_exercise(index):
					await _check_exercise(senior.get_exercise(index), level.get_point_caption(point_index))
	_run_finished = true


func _check_screens() -> void:
	var progress := _game.get_progress()
	for level: LevelData in _game.expedition.levels:
		for point_index in level.get_point_count():
			for index in level.get_point_for(point_index, progress.difficulty).get_exercise_count():
				progress.record_exercise(level, point_index, index)
		progress.deliver_seal(level)
	# El desafío (`POINT`) se revisa reto por reto.
	var pending: Array = GameFlow.Screen.values().filter(func(kind: GameFlow.Screen) -> bool:
		return kind != GameFlow.Screen.POINT and not TOOL_SCREENS.has(kind))
	# Con récord, que es cuando muestra más contenido.
	var rules := load("res://data/puntuacion/reglas.tres") as ScoringRules
	var point := _game.expedition.levels[0].get_point_for(0, progress.difficulty)
	var result := PointResult.new(rules, PointRun.begin(rules, point, progress.difficulty, point.get_exercise_count()), 1)
	var screens: Dictionary[String, Callable] = {
		"portada": _game.show_title, "ayuda": _game.show_help, "opciones": _game.show_options,
		"configuración": _game.show_setup, "mapa": _game.show_map, "zona": _game.show_level.bind(0),
		"desafío completado": _show_point_complete.bind(result), "zona completada": _game.show_level_complete,
		"nueva zona": _game.show_level_unlocked.bind(1),
		"cuaderno": _game.show_notebook, "puntos": _game.show_score, "sellos": _game.show_seals_ready,
		"carta": _game.show_sealed_letter, "mensaje": _game.show_letter_message, "resumen": _game.show_summary,
	}
	for screen_name in screens:
		screens[screen_name].call()
		pending.erase(_game.get_screen_kind())
		await _frames(4)
		_check_texts(_game.get_screen(), screen_name, MIN_FONT_SIZE)
		_check_buttons(_game.get_screen(), screen_name, MIN_TOUCH)
		var scroll := _game.get_screen().find_child("Scroll", true, false) as ScrollContainer
		_check(scroll == null or not scroll.get_v_scroll_bar().visible, "%s: cabe sin desplazarse" % screen_name)
	var missing := pending.map(func(kind: GameFlow.Screen) -> String: return GameFlow.Screen.find_key(kind))
	_check(missing.is_empty(), "todas las pantallas están en esta prueba %s" % ", ".join(missing))


func _show_point_complete(result: PointResult) -> void:
	_game._point_index = 0
	_game.show_point_complete(result)


## Lo que se abre encima de las pantallas: avisos, sonido y diálogos.
func _check_overlays() -> void:
	var dialog := _game._dialog
	var audio := _game._audio_modal
	var dialogue := _game._dialogue
	PointDialogs.open_locked(dialog, 1, 0, false, Callable())
	await _check_overlay(dialog, "aviso de desafío bloqueado")
	PointDialogs.open_replay(dialog, 0, Callable())
	await _check_overlay(dialog, "aviso de repetir")
	PointDialogs.open_time_up(dialog, true, Callable(), Callable())
	await _check_overlay(dialog, "aviso de tiempo agotado")
	dialog.dismiss()
	audio.open(GameSettings.new("user://readable_text_test_settings.json"))
	await _check_overlay(audio, "sonido")
	audio.dismiss()
	dialogue.play(load(DIALOGUE_PATH) as DialogueSequence)
	await _check_overlay(dialogue, "diálogo")
	dialogue.stop()


func _check_overlay(overlay: Control, context: String) -> void:
	await _frames(3)
	_check(overlay.is_visible_in_tree(), "%s: se muestra" % context)
	_check_texts(overlay, context, MIN_FONT_SIZE)
	_check_buttons(overlay, context, MIN_TOUCH)


## Los tamaños escritos en escenas, scripts, tema y datos, aunque nadie abra esa pantalla aquí.
func _check_sources() -> void:
	var pattern := RegEx.create_from_string(
			"(?i)(?:font|text|title|status|caption|message|detail|label)\\w*_size\"?(?:\\s*:\\s*int)?\\s*(?::=|=|,)\\s*(\\d+)")
	var small := PackedStringArray()
	var found := 0
	var folders := Array(SOURCE_FOLDERS)
	while not folders.is_empty():
		var folder: String = folders.pop_back()
		if TOOL_FOLDERS.has(folder):
			continue
		for child in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(child))
		for file in DirAccess.get_files_at(folder):
			var path := folder.path_join(file)
			if not file.get_extension() in ["gd", "tscn", "tres"] or FITTED_SOURCES.has(path):
				continue
			for size_match in pattern.search_all(FileAccess.get_file_as_string(path)):
				found += 1
				if size_match.get_string(1).to_int() < MIN_FONT_SIZE:
					small.append("%s: %s" % [path, size_match.get_string()])
	_check(found > 0 and small.is_empty(), "ningún tamaño escrito en el proyecto baja de %d %s" % [MIN_FONT_SIZE, ", ".join(small)])


func _check_exercise(data: TriviaExerciseData, caption: String) -> void:
	var session := SESSION_SCENE.instantiate() as PointSession
	_game._replace_screen(session, GameFlow.Screen.POINT)
	session.enable_audio_action(true)
	session.start(LabExercise.create(data, data, caption), 0, ExpeditionProgress.new(), null)
	await _frames(2)
	var trivia_round := session.get_round()
	# Con lectura en voz alta, el botón de la consigna le quita ancho al texto.
	(trivia_round.get_node("%AudioButton") as Button).show()
	await _frames(4)
	var context := "%s (%s)" % [data.resource_path.get_file().get_basename(), data.get_format_name()]
	_check_texts(session, context, MIN_FITTED_SIZE)
	_check_buttons(session, context, MIN_PIECE_TOUCH)
	var view := (trivia_round.get_node("%ExerciseHolder") as Container).get_child(0) as TriviaExerciseView
	var feedback := trivia_round.get_node("%Feedback") as TriviaFeedback
	var notices: Dictionary[String, Callable] = {
		"la instrucción": feedback.show_intro.bind(view.get_intro_message()),
		"el error": feedback.show_error.bind(data.hint, view.get_error_detail()),
		"la ayuda": feedback.show_help.bind(view.get_help_message()),
		"el acierto": feedback.show_success.bind(data.explanation),
	}
	var tight := PackedStringArray()
	for notice in notices:
		notices[notice].call()
		await _frames(3)
		if trivia_round.get_combined_minimum_size().y > get_viewport().get_visible_rect().size.y + 0.5:
			tight.append(notice)
	_check(tight.is_empty(), "%s: caben la instrucción, el error, la ayuda y el acierto %s" % [context, ", ".join(tight)])


func _check_texts(root: Node, context: String, smallest: int) -> void:
	var small := PackedStringArray()
	for control: Control in root.find_children("*", "Control", true, false):
		if not control.is_visible_in_tree() or not (control is Label or control is Button or control is RichTextLabel):
			continue
		var text: String = control.get(&"text")
		var size_name := &"normal_font_size" if control is RichTextLabel else &"font_size"
		if not text.is_empty() and control.get_theme_font_size(size_name) < smallest:
			small.append("«%s» %d" % [text, control.get_theme_font_size(size_name)])
	_check(small.is_empty(), "%s: ningún texto baja de %d unidades %s" % [context, smallest, ", ".join(small)])


func _check_buttons(root: Node, context: String, smallest: float) -> void:
	var small := PackedStringArray()
	for button: Button in root.find_children("*", "Button", true, false):
		if not button.is_visible_in_tree():
			continue
		var is_icon := button is IconTouchButton
		var area := (button as IconTouchButton).get_touch_rect().size if is_icon else button.size
		var needed := MIN_TOUCH if is_icon else smallest
		if minf(area.x, area.y) < needed - 0.5:
			small.append("%s «%s» %s" % [button.name, button.text, area])
	_check(small.is_empty(), "%s: los botones se tocan en %d unidades %s" % [context, int(smallest), ", ".join(small)])
