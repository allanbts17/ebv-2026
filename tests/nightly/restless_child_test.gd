class_name RestlessChildTest
extends GameFlowTestBase
## Un niño inquieto: toca al azar botones y lugares vacíos, toca dos veces, arrastra, hace pausas, sale,
## cambia de aplicación y cierra el juego, y de vez en cuando resuelve un reto. Vigila en cada fotograma
## que el juego nunca salte un reto ni pierda avance, y cada tanto que se pueda volver a la portada.
## Nunca toca «Borrar avance» ni «Biblia360», que abre el navegador. Se detiene en el primer problema y escribe lo último que hizo.
##
## La semilla repite las mismas decisiones (`--seed` del runner), pero no los mismos milisegundos: un
## fallo que dependa del ritmo puede necesitar varios intentos.
## Ejecutar: python tools/run_qa.py --group nightly --suite restless_easy_test --seed 7

const REAL_EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")
const Kind := GameFlow.Screen
const PLAY_SECONDS := 420.0
## Toques para volver a la portada, uno cada medio segundo. No es un tiempo: la PC puede suspenderse.
const HOME_TAPS := 90
const ACTIONS_BEFORE_HOME := 45
const REMEMBERED_ACTIONS := 40
## Peso de cada acción.
const ACTIONS: Dictionary[StringName, float] = {
	&"button": 48.0, &"point": 12.0, &"double": 10.0, &"mash": 8.0, &"drag": 8.0,
	&"solve": 20.0, &"background": 2.0, &"reopen": 1.0, &"wait": 2.0,
}

@export var difficulty: StringName = Difficulty.JUNIOR

var _random := RandomNumberGenerator.new()
var _player := ExercisePlayer.new(self)
var _recent: Array[String] = []
var _problem: String = ""
var _solved_count: int = 0
var _visited: Dictionary[int, bool] = {}
## Lo que se vio en el fotograma anterior.
var _last_session_id: int = 0
var _last_exercise: int = -1
var _last_solved: bool = false
## Desafíos completados y sellos de cada modo, que nunca deben bajar.
var _best_progress: Dictionary[StringName, Vector2i] = {}


func _test_id() -> String:
	return "restless_%s" % difficulty


func _get_expedition_data() -> ExpeditionData:
	return REAL_EXPEDITION


func _setup() -> void:
	set_process(false)
	_random.seed = _read_seed()
	_clear_files()
	var settings := GameSettings.new(_settings_path())
	settings.difficulty = difficulty
	settings.setup_done = true
	settings.save()
	_start_midway()
	await _open_game()
	set_process(true)


func _read_seed() -> int:
	var number := int(Time.get_unix_time_from_system())
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--qa-seed="):
			number = argument.trim_prefix("--qa-seed=").to_int()
	print("Semilla: %d" % number)
	return number


## Empieza con una parte de la expedición hecha, para no probar solo la primera zona.
func _start_midway() -> void:
	var progress := ExpeditionProgress.new()
	progress.difficulty = difficulty
	var pending := _random.randi_range(0, 24)
	print("Desafíos ya completados: %d" % pending)
	for level: LevelData in REAL_EXPEDITION.levels:
		var count := mini(pending, level.get_point_count())
		_complete_points(progress, level, count)
		pending -= count
		if count == level.get_point_count():
			progress.deliver_seal(level)
	_check(_store(difficulty).save(progress), "se prepara un avance a medias")


func _run() -> void:
	var end_msec := Time.get_ticks_msec() + int(PLAY_SECONDS * 1000.0)
	var actions := 0
	await _go_play()
	while _problem.is_empty() and Time.get_ticks_msec() < end_msec:
		await _act(_pick_action())
		actions += 1
		if actions % ACTIONS_BEFORE_HOME == 0 and _problem.is_empty():
			await _go_home()
			_check_saved()
			await _go_play()
	set_process(false)
	if _problem.is_empty() and _error_counter.count > 0:
		_problem = "hubo un error de script"
	if not _problem.is_empty():
		print("Últimas acciones:\n  " + "\n  ".join(_recent))
	print("Acciones: %d · retos resueltos: %d · pantallas: %s" % [actions, _solved_count,
		", ".join(_visited.keys().map(func(kind: int) -> String: return Kind.find_key(kind)))])
	_check(_problem.is_empty(), "el juego resiste a un niño inquieto %s" % _problem)
	_check(actions > ACTIONS_BEFORE_HOME, "jugó lo suficiente (%d acciones)" % actions)
	PromptNarrator.stop()
	GameSettings.new(_settings_path()).apply()
	_run_finished = true


# --- Vigilancia ---------------------------------------------------------------------

func _process(_delta: float) -> void:
	if _error_counter.count > 0:
		_report_problem("hubo un error de script")
	if not is_instance_valid(_game) or _game.get_screen() == null:
		return
	_visited[_game.get_screen_kind()] = true
	if _game.get_screen_kind() == Kind.TITLE:
		# Abriría el navegador, y un toque en el fondo también puede caer ahí.
		(_find(&"Biblia360Navigation") as BaseButton).disabled = true
	_watch_exercise()
	_watch_progress()


## De un reto solo se pasa al siguiente, y solo después de verlo resuelto; o al primero, sin arena.
func _watch_exercise() -> void:
	var session := _session()
	if session == null:
		_last_session_id = 0
		return
	var current := session.get_exercise_index()
	if session.get_instance_id() == _last_session_id and current != _last_exercise and current != 0:
		if current != _last_exercise + 1:
			_report_problem("saltó del reto %d al %d" % [_last_exercise + 1, current + 1])
		elif not _last_solved:
			_report_problem("pasó al reto %d sin mostrar resuelto el anterior" % (current + 1))
	_last_session_id = session.get_instance_id()
	_last_exercise = current
	_last_solved = session.get_round() != null and session.get_round().is_solved()


func _watch_progress() -> void:
	var progress := _game.get_progress()
	var points := 0
	for level: LevelData in REAL_EXPEDITION.levels:
		points += progress.count_completed_points(level)
	var now := Vector2i(points, progress.count_seals(REAL_EXPEDITION))
	var before: Vector2i = _best_progress.get(progress.difficulty, now)
	if now.x < before.x or now.y < before.y:
		_report_problem("perdió avance: de %s a %s (desafíos, sellos)" % [before, now])
	elif now.x > before.x + 1 or now.y > before.y + 1:
		_report_problem("avanzó de más: de %s a %s (desafíos, sellos)" % [before, now])
	_best_progress[progress.difficulty] = now


func _check_saved() -> void:
	var progress := _game.get_progress()
	var saved := _store(progress.difficulty).load_progress(REAL_EXPEDITION.levels)
	if JSON.stringify(saved.to_dict()) != JSON.stringify(progress.to_dict()) \
			or saved.get_delivered_seals() != progress.get_delivered_seals() or saved.is_letter_opened() != progress.is_letter_opened():
		_report_problem("lo guardado no es lo que muestra el juego")


func _report_problem(text: String) -> void:
	if _problem.is_empty():
		_problem = text
		_note("PROBLEMA: " + text)


func _note(text: String) -> void:
	var line := "[%.1f s] %s · %s" % [Time.get_ticks_msec() / 1000.0, Kind.find_key(_game.get_screen_kind()), text]
	if _session() != null:
		line += " · zona %d, desafío %d, reto %d" % [_session().get_level().number, _session().get_point_index() + 1, _session().get_exercise_index() + 1]
	_recent.append(line)
	if _recent.size() > REMEMBERED_ACTIONS:
		_recent.pop_front()


# --- Travesuras ---------------------------------------------------------------------

func _pick_action() -> StringName:
	return ACTIONS.keys()[_random.rand_weighted(PackedFloat32Array(ACTIONS.values()))]


func _act(action: StringName) -> void:
	match action:
		&"button", &"double", &"mash":
			await _tap_some_button(action)
		&"point":
			var spot := _random_spot()
			_note("toca %s" % spot)
			await _tap(spot)
		&"drag":
			await _drag_somewhere()
		&"solve":
			await _solve_exercise()
		&"background":
			_note("cambia de aplicación y vuelve")
			get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_PAUSED)
			await _wait(0.3)
			get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_RESUMED)
		&"reopen":
			_note("cierra y abre el juego")
			await _reopen_game()
		&"wait":
			await _wait(1.0)
	await _wait(_random.randf_range(0.0, 0.35))


func _tap_some_button(action: StringName) -> void:
	var buttons := _active_buttons(_top_layer())
	if buttons.is_empty():
		return
	var button := buttons[_random.randi_range(0, buttons.size() - 1)]
	var spot := button.get_global_rect().get_center()
	_note("%s «%s» %s" % [{&"button": "toca", &"double": "toca dos veces", &"mash": "aporrea"}[action], button.name, spot])
	match action:
		&"button":
			await _tap(spot)
		&"double":
			_double_click(button)
			await _frames()
		&"mash":
			for tap in _random.randi_range(3, 7):
				await _tap(spot)


## Sin las esperas de `_click`: un niño no espera a que el juego esté listo.
func _tap(spot: Vector2) -> void:
	_push_mouse_motion_at(spot)
	_push_mouse_button_at(spot, true)
	await get_tree().process_frame
	_push_mouse_button_at(spot, false)
	await get_tree().process_frame


func _drag_somewhere() -> void:
	var from := _random_spot()
	var to := _random_spot()
	_note("arrastra de %s a %s" % [from, to])
	_push_mouse_motion_at(from)
	_push_mouse_button_at(from, true)
	for step in 8:
		await get_tree().process_frame
		_push_drag(from.lerp(to, (step + 1.0) / 8.0))
	_push_mouse_button_at(to, false)
	await _frames()


## Reinicia el reto, lo resuelve como en el recorrido completo y a veces pulsa «Continuar».
func _solve_exercise() -> void:
	if _session() == null or _top_layer() != _game.get_screen() or _round() == null or _round().is_solved():
		return
	_note("resuelve el reto")
	await _wait_shield()
	if _session() == null or _round().is_solved():
		return
	# Que no se acabe la arena a mitad de la solución.
	_session().get_run().time_left = _session().get_run().time_limit
	await _click(_find(&"RightButton") as Control)
	_player.session = _session()
	await _player.solve(_session_exercise())
	_solved_count += 1
	if _random.randf() < 0.8 and _session() != null and _round() != null and _round().is_solved():
		await _wait_shield()
		if _round() != null and _round().is_solved() and _find(&"PrimaryButton") != null:
			_note("continúa")
			await _tap((_find(&"PrimaryButton") as Control).get_global_rect().get_center())


# --- Volver y seguir ------------------------------------------------------------------

## Desde cualquier lugar, tocando solo lo que se ve, se llega a la portada.
func _go_home() -> void:
	_note("quiere volver a la portada")
	var taps := 0
	while _game.get_screen_kind() != Kind.TITLE or _top_layer() != _game.get_screen():
		if taps == HOME_TAPS:
			_report_problem("no se pudo volver a la portada con %d toques" % HOME_TAPS)
			return
		taps += 1
		var layer := _top_layer()
		var buttons := _active_buttons(layer)
		var back := layer.find_child("LeftButton", true, false) as Control
		if back != null and back.is_visible_in_tree():
			_note("vuelve con «LeftButton» de %s" % layer.name)
			await _tap(back.get_global_rect().get_center())
		elif not buttons.is_empty():
			# En los avisos, salir es la última opción. Casi siempre la elige: solo al azar podría pasar
			# mucho tiempo entre «Continuar reto» y la pausa sin que el juego falle.
			var wants_exit := layer is InfoDialog and _random.randf() < 0.8
			var button: BaseButton = buttons.back() if wants_exit else buttons[_random.randi_range(0, buttons.size() - 1)]
			_note("sale con «%s» de %s" % [_button_text(button), layer.name])
			await _tap(button.get_global_rect().get_center())
		else:
			_note("no hay botones en %s" % layer.name)
		await _wait(0.45)


func _button_text(button: BaseButton) -> String:
	for label: Label in button.find_children("*", "Label", true, false):
		if not label.text.is_empty():
			return label.text
	return (button as Button).text if button is Button else String(button.name)


## Entra a un desafío disponible, para no quedarse jugando con los menús. Un toque anterior puede
## cambiar la pantalla mientras espera: cada paso comprueba dónde está.
func _go_play() -> void:
	await _wait(0.45)
	if _is_showing(Kind.TITLE):
		await _tap((_find(&"PlayButton") as Control).get_global_rect().get_center())
	await _wait(0.6)
	if _game.get_dialogue().is_open():
		await _tap(_game.get_dialogue().get_skip_button().get_global_rect().get_center())
		await _wait(0.6)
	if _is_showing(Kind.MAP):
		var next := mini(_game.get_progress().count_completed_levels(REAL_EXPEDITION), 4)
		await _tap(_map().get_marker(next).get_global_rect().get_center())
	await _wait(0.6)
	if _game.get_dialogue().is_open():
		await _tap(_game.get_dialogue().get_skip_button().get_global_rect().get_center())
		await _wait(0.6)
	if _is_showing(Kind.LEVEL):
		await _tap(_level_view().get_play_button().get_global_rect().get_center())
		await _wait(0.6)


func _is_showing(kind: GameFlow.Screen) -> bool:
	return _game.get_screen_kind() == kind and _top_layer() == _game.get_screen()


## Lo que está encima de todo y recibe los toques.
func _top_layer() -> Control:
	var session := _session()
	if session != null and session.save_dialog != null and session.save_dialog.is_open():
		return session.save_dialog
	if _dialog().is_open():
		return _dialog()
	if _game.get_audio_modal().is_open():
		return _game.get_audio_modal()
	if _game.get_dialogue().is_open():
		return _game.get_dialogue()
	if _game.get_audio_settings() != null:
		return _game.get_audio_settings()
	return _game.get_screen()


func _active_buttons(layer: Control) -> Array[BaseButton]:
	var buttons: Array[BaseButton] = []
	var reset: BaseButton = null
	if layer is OptionsScreen:
		reset = (layer as OptionsScreen).get_reset_button() as BaseButton
	for button: BaseButton in layer.find_children("*", "BaseButton", true, false):
		if button != reset and button.is_visible_in_tree() and not button.disabled and button.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			buttons.append(button)
	return buttons


func _random_spot() -> Vector2:
	var area := get_viewport().get_visible_rect()
	return (area.position + area.size * Vector2(_random.randf(), _random.randf())).round()
