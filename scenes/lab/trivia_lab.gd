class_name TriviaLab
extends Control
## Laboratorio con datos ficticios: juega los puntos de un nivel de práctica, con avance guardado,
## o cada formato de trivia por separado.

## Se pidió volver al juego, desde el catálogo.
signal exit_requested

const ROUND_SCENE: PackedScene = preload("res://scenes/trivia/trivia_round.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/point/point_session.tscn")
## Al volver de una ronda, el catálogo ignora toques durante este tiempo para que el segundo
## toque de un doble toque en «Continuar» no abra otro ejemplo.
const TAP_GUARD_SECONDS := 0.4
const BACK_ICON: Texture2D = preload("res://assets/ui/icons/back.svg")
const ROUND_CAPTION := "Laboratorio · Datos de prueba"
const LAB_PROGRESS_PATH := "user://lab_progreso.json"
const STATE_NAMES: Dictionary[ExpeditionProgress.PointState, String] = {
	ExpeditionProgress.PointState.LOCKED: "Bloqueado",
	ExpeditionProgress.PointState.AVAILABLE: "Disponible",
	ExpeditionProgress.PointState.IN_PROGRESS: "En curso",
	ExpeditionProgress.PointState.COMPLETED: "Completado",
}

## Ejemplos ficticios del laboratorio. No es contenido de la EBV.
@export var samples: Array[TriviaExerciseData] = []
## Ejemplos de las pruebas dinámicas (docs/PLAN_NUEVAS_PRUEBAS.md), aparte de los 12 formatos.
@export var new_samples: Array[TriviaExerciseData] = []
## Nivel ficticio para probar el punto jugable.
@export var practice_level: LevelData
## Archivo del avance de prueba, separado del avance del juego. Asignar antes de añadir la escena.
@export var progress_path: String = LAB_PROGRESS_PATH

## Abierto desde el juego (modo debug): ofrece volver. Asignar antes de añadir la escena.
var can_exit: bool = false

var _round: TriviaRound
var _session: PointSession
var _progress: ExpeditionProgress
var _store: ProgressStore
var _ignore_taps_until_msec: int = 0
var _clues_switch := SettingSwitch.new("Modo con pistas")

@onready var _catalog: Control = %Catalog
@onready var _catalog_header: ScreenHeader = %CatalogHeader
@onready var _point_list: VBoxContainer = %PointList
@onready var _clear_progress_button: Button = %ClearProgressButton
@onready var _sample_list: VBoxContainer = %SampleList
@onready var _new_sample_list: VBoxContainer = %NewSampleList
@onready var _clues_row: HBoxContainer = %CluesRow
@onready var _status_label: Label = %StatusLabel
@onready var _round_host: Control = %RoundHost


func _ready() -> void:
	_store = ProgressStore.new(progress_path)
	_progress = _store.load_progress([practice_level])
	_catalog_header.set_texts("Datos de prueba · no es contenido de la EBV", "Laboratorio de trivias")
	_catalog_header.set_progress("%d ejemplos" % _count_samples())
	_catalog_header.set_left_action(BACK_ICON if can_exit else null, "Volver al juego" if can_exit else "")
	_catalog_header.left_pressed.connect(_on_exit_pressed)
	_catalog_header.set_right_action(null, "")
	_clear_progress_button.pressed.connect(_on_clear_progress_pressed)
	for sample in samples:
		_sample_list.add_child(_create_sample_button(sample))
	for sample in new_samples:
		_new_sample_list.add_child(_create_sample_button(sample))
	_clues_switch.is_on = false
	_clues_switch.pressed.connect(func() -> void: _clues_switch.is_on = not _clues_switch.is_on)
	_clues_row.add_child(_clues_switch)
	_show_catalog()


func open_sample(sample: TriviaExerciseData) -> void:
	_close_round()
	_round = ROUND_SCENE.instantiate() as TriviaRound
	_round_host.add_child(_round)
	_round.completed.connect(_on_round_completed)
	_round.back_requested.connect(_show_catalog, CONNECT_DEFERRED)
	_round.set_context(ROUND_CAPTION, 0, 1)
	_round.with_clues = _clues_switch.is_on
	_round.start(sample)
	_set_catalog_visible(false)


## Abre un punto del nivel de práctica si está desbloqueado.
func open_point(point_index: int) -> void:
	if not _progress.is_point_unlocked(practice_level, point_index):
		_status_label.text = "Completa el punto anterior."
		return
	_close_round()
	_session = SESSION_SCENE.instantiate() as PointSession
	_round_host.add_child(_session)
	_session.point_completed.connect(_on_point_completed.bind(point_index))
	_session.exit_requested.connect(_show_catalog)
	_session.start(practice_level, point_index, _progress, _store)
	_set_catalog_visible(false)


func get_clues_switch() -> SettingSwitch:
	return _clues_switch


func _count_samples() -> int:
	return samples.size() + new_samples.size()


func get_progress() -> ExpeditionProgress:
	return _progress


func get_session() -> PointSession:
	return _session


## Texto del botón de un punto: número, estado y avance o acción.
func describe_point(point_index: int) -> String:
	var state := _progress.get_point_state(practice_level, point_index)
	var total := practice_level.get_point_for(point_index, _progress.difficulty).get_exercise_count()
	var detail := ""
	match state:
		ExpeditionProgress.PointState.LOCKED:
			detail = "Completa el punto anterior"
		ExpeditionProgress.PointState.AVAILABLE:
			detail = "%d ejercicios" % total
		ExpeditionProgress.PointState.IN_PROGRESS:
			var next := _progress.get_completed_exercises(practice_level, point_index) + 1
			detail = "Sigue en el ejercicio %d de %d" % [next, total]
		ExpeditionProgress.PointState.COMPLETED:
			detail = "Toca para repetir"
	return "Punto %d · %s\n%s" % [point_index + 1, STATE_NAMES[state], detail]


func _refresh_points() -> void:
	for child in _point_list.get_children():
		_point_list.remove_child(child)
		child.queue_free()
	if practice_level == null:
		return
	for point_index in practice_level.get_point_count():
		_point_list.add_child(_create_point_button(point_index))
	var done := _progress.count_completed_points(practice_level)
	_catalog_header.set_progress("%d de %d puntos completados · %d ejemplos" % [
		done, practice_level.get_point_count(), _count_samples()], done, practice_level.get_point_count())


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


func _create_sample_button(sample: TriviaExerciseData) -> Button:
	var button := _create_catalog_button("%s\n%s" % [sample.get_format_name(), sample.prompt])
	TriviaPalette.apply_look(button, TriviaPalette.NEUTRAL)
	button.pressed.connect(_on_sample_pressed.bind(sample))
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
	for screen: Control in [_round, _session]:
		if screen != null:
			_round_host.remove_child(screen)
			screen.queue_free()
	_round = null
	_session = null


func _accepts_taps() -> bool:
	return Time.get_ticks_msec() >= _ignore_taps_until_msec


func _guard_catalog_taps() -> void:
	_ignore_taps_until_msec = Time.get_ticks_msec() + int(TAP_GUARD_SECONDS * 1000.0)


func _on_sample_pressed(sample: TriviaExerciseData) -> void:
	if _accepts_taps():
		open_sample(sample)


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


func _on_round_completed(used_help: bool) -> void:
	_guard_catalog_taps()
	_status_label.text = "Último resultado: ejercicio superado %s." % ("con ayuda" if used_help else "sin ayuda")
	_show_catalog()


func _on_point_completed(was_replay: bool, point_index: int) -> void:
	_guard_catalog_taps()
	_status_label.text = "Punto %d %s." % [point_index + 1, "repetido" if was_replay else "completado"]
	_show_catalog()
