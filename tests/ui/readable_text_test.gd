extends FlowTestBase
## Letra y botones mínimos (DESIGN.md §4 y §6) en las pantallas y en todos los retos. Se mide en
## 720 × 1280, la ventana con menos alto lógico: si ahí cabe, cabe en las demás. En cada reto se
## prueban también los avisos más largos: error con pista, ayuda y explicación.
## Ejecutar: godot --path . res://tests/ui/readable_text_test.tscn

const MIN_FONT_SIZE := 28
## Los nombres muy largos de un objeto móvil o una carta se ajustan a su espacio.
const MIN_FITTED_SIZE := 26
const MIN_TOUCH := 96.0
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
	await _check_screens()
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
	var screens: Dictionary[String, Callable] = {
		"portada": _game.show_title, "ayuda": _game.show_help, "opciones": _game.show_options,
		"configuración": _game.show_setup, "mapa": _game.show_map, "zona": _game.show_level.bind(0),
		"cuaderno": _game.show_notebook, "puntos": _game.show_score, "sellos": _game.show_seals_ready,
		"carta": _game.show_sealed_letter, "mensaje": _game.show_letter_message, "resumen": _game.show_summary,
	}
	for screen_name in screens:
		screens[screen_name].call()
		await _frames(4)
		_check_texts(_game.get_screen(), screen_name, MIN_FONT_SIZE)
		_check_icon_buttons(_game.get_screen(), screen_name)
		var scroll := _game.get_screen().find_child("Scroll", true, false) as ScrollContainer
		_check(scroll == null or not scroll.get_v_scroll_bar().visible, "%s: cabe sin desplazarse" % screen_name)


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
	_check_icon_buttons(session, context)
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


func _check_icon_buttons(root: Node, context: String) -> void:
	var comfortable := true
	for button: Node in root.find_children("*", "Button", true, false):
		if button is IconTouchButton and (button as Control).is_visible_in_tree():
			var area := (button as IconTouchButton).get_touch_rect().size
			comfortable = comfortable and area.x >= MIN_TOUCH - 0.5 and area.y >= MIN_TOUCH - 0.5
	_check(comfortable, "%s: los botones de ícono se tocan en %d unidades" % [context, int(MIN_TOUCH)])
