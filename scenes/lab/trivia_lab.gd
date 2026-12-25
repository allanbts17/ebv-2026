class_name TriviaLab
extends Control
## Laboratorio para revisar las mecánicas en las condiciones del juego: los retos reales, por
## formato, y ejemplos ficticios. Todo se juega con `PointSession` y `PointPause`, como en el juego:
## modo, reloj, pausa y puntos. Al resolver muestra el resultado y permite repetir o seguir. Solo
## las zonas desafío de práctica guardan avance, en un archivo aparte.

## Se pidió volver al juego, desde el catálogo.
signal exit_requested

const SESSION_SCENE: PackedScene = preload("res://scenes/point/point_session.tscn")
## Al volver de una ronda, el catálogo ignora toques durante este tiempo para que el segundo
## toque de un doble toque en «Continuar» no abra otro ejemplo.
const TAP_GUARD_SECONDS := 0.4
const BACK_ICON: Texture2D = preload("res://assets/ui/icons/back.svg")
const ROUND_CAPTION := "Laboratorio · Datos de prueba"
const EXIT_TEXT := "Volver al laboratorio"
const LAB_PROGRESS_PATH := "user://lab_progreso.json"
const STATE_NAMES: Dictionary[ExpeditionProgress.PointState, String] = {
	ExpeditionProgress.PointState.LOCKED: "Bloqueada",
	ExpeditionProgress.PointState.AVAILABLE: "Disponible",
	ExpeditionProgress.PointState.IN_PROGRESS: "En curso",
	ExpeditionProgress.PointState.COMPLETED: "Completada",
}

## De aquí salen los retos reales.
@export var expedition: ExpeditionData = preload("res://data/expedicion/expedicion.tres")
## Ejemplos ficticios del laboratorio. No es contenido de la EBV.
@export var samples: Array[TriviaExerciseData] = []
## Ejemplos de las pruebas dinámicas (docs/PLAN_NUEVAS_PRUEBAS.md), aparte de los 12 formatos.
@export var new_samples: Array[TriviaExerciseData] = []
## Nivel ficticio para probar la zona desafío jugable.
@export var practice_level: LevelData
## Archivo del avance de prueba, separado del avance del juego. Asignar antes de añadir la escena.
@export var progress_path: String = LAB_PROGRESS_PATH
## Ajustes que se usan sin `profile`. Asignar antes de añadir la escena.
@export var settings_path: String = GameSettings.GAME_PATH

## Abierto desde el juego (modo debug): ofrece volver. Asignar antes de añadir la escena.
var can_exit: bool = false
## Los ajustes del juego que lo abrió. El modo y el reloj empiezan como en él, pero cambiarlos aquí no
## cambia los del juego.
var profile: GameProfile

var _session: PointSession
var _progress: ExpeditionProgress
var _store: ProgressStore
var _ignore_taps_until_msec: int = 0
var _point_pause := PointPause.new()
## Los retos sueltos de cada lista, para ofrecer el siguiente.
var _list: Array[LabExercise] = []
var _easy_switch := SettingSwitch.new("Modo Fácil")
var _timer_switch := SettingSwitch.new("Con reloj")

@onready var _catalog: Control = %Catalog
@onready var _catalog_header: ScreenHeader = %CatalogHeader
@onready var _point_list: VBoxContainer = %PointList
@onready var _clear_progress_button: Button = %ClearProgressButton
@onready var _sample_list: VBoxContainer = %SampleList
@onready var _new_sample_list: VBoxContainer = %NewSampleList
@onready var _format_list: VBoxContainer = %FormatList
@onready var _easy_row: HBoxContainer = %EasyRow
@onready var _timer_row: HBoxContainer = %TimerRow
@onready var _dialog: InfoDialog = %InfoDialog
@onready var _tap_shield: TapShield = %LabTapShield
@onready var _status_label: Label = %StatusLabel
@onready var _round_host: Control = %RoundHost


func _ready() -> void:
	if profile == null:
		profile = GameProfile.new(settings_path, "", [])
	_dialog.closed.connect(_tap_shield.block_for)
	_point_pause.exit_text = EXIT_TEXT
	_point_pause.confirms_exit = false
	_point_pause.setup(profile, _dialog, _tap_shield, %OverlayHost as Control)
	add_child(_point_pause)
	_store = ProgressStore.new(progress_path)
	_progress = _store.load_progress([practice_level])
	_catalog_header.set_texts("Las mecánicas, como en el juego", "Laboratorio de retos")
	_catalog_header.set_left_action(BACK_ICON if can_exit else null, "Volver al juego" if can_exit else "")
	_catalog_header.left_pressed.connect(_on_exit_pressed)
	_catalog_header.set_right_action(null, "")
	_clear_progress_button.pressed.connect(_on_clear_progress_pressed)
	_add_formats()
	_add_samples(_sample_list, samples)
	_add_samples(_new_sample_list, new_samples)
	_add_switch(_easy_row, _easy_switch, Difficulty.shows_guides(profile.settings.difficulty))
	_add_switch(_timer_row, _timer_switch, profile.settings.timer_enabled)
	_show_catalog()


## Juega un reto suelto con datos de prueba.
func open_sample(sample: TriviaExerciseData) -> void:
	var exercise := LabExercise.create(sample, sample, ROUND_CAPTION)
	open_exercise(exercise, [exercise])


## Juega un reto con el modo y el reloj elegidos. `list` da el siguiente al terminarlo.
func open_exercise(exercise: LabExercise, list: Array[LabExercise]) -> void:
	_list = list
	var progress := ExpeditionProgress.new()
	var session := _open_session()
	session.point_completed.connect(_on_exercise_completed.bind(exercise).unbind(1))
	_start_session(exercise, 0, progress, null)


## Abre una zona desafío del nivel de práctica si está desbloqueada.
func open_point(point_index: int) -> void:
	if not _progress.is_point_unlocked(practice_level, point_index):
		_status_label.text = "Completa la zona desafío anterior."
		return
	_open_session().point_completed.connect(_on_point_completed.bind(point_index))
	_start_session(practice_level, point_index, _progress, _store)


func _open_session() -> PointSession:
	_close_round()
	_session = SESSION_SCENE.instantiate() as PointSession
	_round_host.add_child(_session)
	_session.exit_requested.connect(_show_catalog)
	return _session


func _start_session(level: LevelData, point_index: int, progress: ExpeditionProgress, store: ProgressStore) -> void:
	progress.difficulty = _get_difficulty()
	_session.timer_enabled = _timer_switch.is_on
	_point_pause.watch(_session)
	_session.start(level, point_index, progress, store)
	_set_catalog_visible(false)


func get_easy_switch() -> SettingSwitch:
	return _easy_switch


func get_timer_switch() -> SettingSwitch:
	return _timer_switch


## La pausa, el tiempo agotado y el resultado.
func get_dialog() -> InfoDialog:
	return _dialog


func _get_difficulty() -> StringName:
	return Difficulty.JUNIOR if _easy_switch.is_on else Difficulty.SENIOR


func get_progress() -> ExpeditionProgress:
	return _progress


func get_session() -> PointSession:
	return _session


## Texto del botón de una zona desafío: número, estado y avance o acción.
func describe_point(point_index: int) -> String:
	var state := _progress.get_point_state(practice_level, point_index)
	var total := practice_level.get_point_for(point_index, _progress.difficulty).get_exercise_count()
	var detail := ""
	match state:
		ExpeditionProgress.PointState.LOCKED:
			detail = "Completa la zona desafío anterior"
		ExpeditionProgress.PointState.AVAILABLE:
			detail = "%d retos" % total
		ExpeditionProgress.PointState.IN_PROGRESS:
			var next := _progress.get_completed_exercises(practice_level, point_index) + 1
			detail = "Sigue en el reto %d de %d" % [next, total]
		ExpeditionProgress.PointState.COMPLETED:
			detail = "Toca para repetir"
	return "Zona Desafío %d · %s\n%s" % [point_index + 1, STATE_NAMES[state], detail]


func _refresh_points() -> void:
	for child in _point_list.get_children():
		_point_list.remove_child(child)
		child.queue_free()
	if practice_level == null:
		return
	for point_index in practice_level.get_point_count():
		_point_list.add_child(_create_point_button(point_index))
	var done := _progress.count_completed_points(practice_level)
	_catalog_header.set_progress("%d de %d zonas desafío de práctica" % [
		done, practice_level.get_point_count()], done, practice_level.get_point_count())


func _create_point_button(point_index: int) -> Button:
	var button := _create_catalog_button(describe_point(point_index))
	var look: Dictionary = TriviaPalette.NEUTRAL
	match _progress.get_point_state(practice_level, point_index):
		ExpeditionProgress.PointState.COMPLETED:
			look = TriviaPalette.SUCCESS
		ExpeditionProgress.PointState.AVAILABLE, ExpeditionProgress.PointState.IN_PROGRESS:
			look = TriviaPalette.SELECTED
	TriviaPalette.apply_look(button, look)
	button.pressed.connect(_on_point_pressed.bind(point_index))
	return button


func _add_switch(row: HBoxContainer, setting: SettingSwitch, is_on: bool) -> void:
	setting.is_on = is_on
	setting.pressed.connect(func() -> void: setting.is_on = not setting.is_on)
	row.add_child(setting)


func _add_samples(target: VBoxContainer, sources: Array[TriviaExerciseData]) -> void:
	var list: Array[LabExercise] = []
	for sample in sources:
		list.append(LabExercise.create(sample, sample, ROUND_CAPTION))
	for exercise in list:
		target.add_child(_create_exercise_button(exercise, list))


## Un botón por formato; al tocarlo muestra u oculta sus retos del juego.
func _add_formats() -> void:
	var rules := ScoringRules.load_default()
	var formats := _group_by_format()
	for file_name: String in TriviaExerciseData.VIEW_SCENES:
		if not formats.has(file_name):
			continue
		var list: Array[LabExercise] = []
		list.assign(formats[file_name])
		var first := list[0].get_exercise(Difficulty.JUNIOR)
		var button := _create_catalog_button("%s\n%d retos · %d s en Fácil y %d s en Normal" % [first.get_format_name(),
				list.size(), rules.get_exercise_seconds(first, Difficulty.JUNIOR), rules.get_exercise_seconds(first, Difficulty.SENIOR)])
		TriviaPalette.apply_look(button, TriviaPalette.SELECTED)
		var exercises := VBoxContainer.new()
		exercises.add_theme_constant_override(&"separation", 14)
		exercises.visible = false
		for exercise in list:
			exercises.add_child(_create_exercise_button(exercise, list))
		button.pressed.connect(_toggle_format.bind(exercises))
		_format_list.add_child(button)
		_format_list.add_child(exercises)


func _group_by_format() -> Dictionary:
	var formats := {}
	for level in expedition.levels:
		for point_index in level.get_point_count():
			var senior := level.get_point_for(point_index, Difficulty.SENIOR)
			var junior := level.get_point_for(point_index, Difficulty.JUNIOR)
			for index in junior.get_exercise_count():
				var data := junior.get_exercise(index)
				var file_name := (data.get_script() as Script).resource_path.get_file()
				formats.get_or_add(file_name, []).append(LabExercise.create(data, senior.get_exercise(index),
						level.get_point_caption(point_index)))
	return formats


func _toggle_format(exercises: Control) -> void:
	if _accepts_taps():
		exercises.visible = not exercises.visible


func _create_exercise_button(exercise: LabExercise, list: Array[LabExercise]) -> Button:
	var data := exercise.get_exercise(Difficulty.JUNIOR)
	var title := data.get_format_name() if exercise.caption == ROUND_CAPTION else exercise.caption
	var button := _create_catalog_button("%s\n%s" % [title, data.prompt])
	TriviaPalette.apply_look(button, TriviaPalette.NEUTRAL)
	button.pressed.connect(_on_exercise_pressed.bind(exercise, list))
	return button


func _create_catalog_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(0, 120)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 26)
	return button


func _show_catalog() -> void:
	_close_round()
	_refresh_points()
	_set_catalog_visible(true)


func _set_catalog_visible(is_visible: bool) -> void:
	_catalog.visible = is_visible
	_round_host.visible = not is_visible


func _close_round() -> void:
	PromptNarrator.stop()
	if _session != null:
		_round_host.remove_child(_session)
		_session.queue_free()
	_session = null


func _accepts_taps() -> bool:
	return Time.get_ticks_msec() >= _ignore_taps_until_msec


func _guard_catalog_taps() -> void:
	_ignore_taps_until_msec = Time.get_ticks_msec() + int(TAP_GUARD_SECONDS * 1000.0)


func _on_exercise_pressed(exercise: LabExercise, list: Array[LabExercise]) -> void:
	if _accepts_taps():
		open_exercise(exercise, list)


func _on_point_pressed(point_index: int) -> void:
	if _accepts_taps():
		open_point(point_index)


func _on_exit_pressed() -> void:
	if can_exit and _accepts_taps():
		exit_requested.emit()


func _on_clear_progress_pressed() -> void:
	if not _accepts_taps():
		return
	_store.clear()
	_progress = ExpeditionProgress.new()
	_status_label.text = "Avance de prueba borrado."
	_refresh_points()


func _on_exercise_completed(exercise: LabExercise) -> void:
	var score := _session.get_result().scores[0]
	_status_label.text = "Último resultado: reto superado %s." % ("con ayuda" if score.used_help else "sin ayuda")
	var choices: Array[InfoDialog.Choice] = [
		InfoDialog.Choice.new("Repetir", FooterAction.Look.GOLD, open_exercise.bind(exercise, _list)),
	]
	var next := _list.find(exercise) + 1
	if next < _list.size():
		choices.append(InfoDialog.Choice.new("Siguiente reto", FooterAction.Look.BLUE, open_exercise.bind(_list[next], _list)))
	_show_result("¡Reto resuelto!", choices)


func _on_point_completed(was_replay: bool, point_index: int) -> void:
	_status_label.text = "Zona Desafío %d %s." % [point_index + 1, "repetida" if was_replay else "completada"]
	_show_result(_status_label.text, [
		InfoDialog.Choice.new("Repetir", FooterAction.Look.GOLD, open_point.bind(point_index)),
	])


## Vuelve al catálogo con el resultado encima: tiempo usado, errores y puntos.
func _show_result(title: String, choices: Array[InfoDialog.Choice]) -> void:
	var run := _session.get_run()
	var result := _session.get_result()
	var text := "Jugaste sin reloj."
	if run.is_timed:
		text = "Usaste %d de %d segundos." % [ceili(run.time_limit - run.time_left), roundi(run.time_limit)]
		if run.retries > 0:
			text += " La arena se acabó antes %d %s." % [run.retries, "vez" if run.retries == 1 else "veces"]
	var lines := PackedStringArray()
	for score in result.scores:
		lines.append(score.describe() + (" · +%d por rapidez" % score.bonus if score.bonus > 0 else ""))
	var panel := RewardPanel.new(RewardPanel.Look.GREEN)
	panel.custom_minimum_size.x = PointDialogs.PANEL_WIDTH
	panel.set_texts("%d puntos" % result.score, "\n".join(lines))
	panel.add_body(StarRow.new(result.stars, 56.0))
	_guard_catalog_taps()
	_show_catalog()
	choices.append(InfoDialog.Choice.new(EXIT_TEXT, FooterAction.Look.NEUTRAL))
	_dialog.open_choices(title, text, choices, null, panel)
