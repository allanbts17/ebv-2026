class_name TriviaLab
extends Control
## Laboratorio para probar cada formato de trivia por separado con datos ficticios.

const ROUND_SCENE: PackedScene = preload("res://scenes/trivia/trivia_round.tscn")
## Al volver de una ronda, el catálogo ignora toques durante este tiempo para que el segundo
## toque de un doble toque en «Continuar» no abra otro ejemplo.
const TAP_GUARD_SECONDS := 0.4
const ROUND_CAPTION := "Laboratorio · Datos de prueba"

## Ejemplos ficticios del laboratorio. No es contenido de la EBV.
@export var samples: Array[TriviaExerciseData] = []

var _round: TriviaRound
var _ignore_taps_until_msec: int = 0

@onready var _catalog: Control = %Catalog
@onready var _catalog_header: ScreenHeader = %CatalogHeader
@onready var _sample_list: VBoxContainer = %SampleList
@onready var _status_label: Label = %StatusLabel
@onready var _round_host: Control = %RoundHost


func _ready() -> void:
	_catalog_header.set_texts("Datos de prueba · no es contenido de la EBV", "Laboratorio de trivias")
	_catalog_header.set_progress("%d ejemplos" % samples.size())
	_catalog_header.set_left_action(null, "")
	_catalog_header.set_right_action(null, "")
	for sample in samples:
		_sample_list.add_child(_create_sample_button(sample))
	_show_catalog()


func open_sample(sample: TriviaExerciseData) -> void:
	_close_round()
	_round = ROUND_SCENE.instantiate() as TriviaRound
	_round_host.add_child(_round)
	_round.completed.connect(_on_round_completed)
	_round.back_requested.connect(_show_catalog, CONNECT_DEFERRED)
	_round.set_context(ROUND_CAPTION, 0, 1)
	_round.start(sample)
	_set_catalog_visible(false)


func _create_sample_button(sample: TriviaExerciseData) -> Button:
	var button := Button.new()
	button.text = "%s\n%s" % [sample.get_format_name(), sample.prompt]
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(0, 120)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 26)
	TriviaPalette.apply_look(button, TriviaPalette.NEUTRAL)
	button.pressed.connect(_on_sample_pressed.bind(sample))
	return button


func _show_catalog() -> void:
	_close_round()
	_set_catalog_visible(true)


func _set_catalog_visible(is_visible: bool) -> void:
	_catalog.visible = is_visible
	_round_host.visible = not is_visible


func _close_round() -> void:
	if _round == null:
		return
	_round_host.remove_child(_round)
	_round.queue_free()
	_round = null


func _on_sample_pressed(sample: TriviaExerciseData) -> void:
	if Time.get_ticks_msec() >= _ignore_taps_until_msec:
		open_sample(sample)


func _on_round_completed(used_help: bool) -> void:
	_ignore_taps_until_msec = Time.get_ticks_msec() + int(TAP_GUARD_SECONDS * 1000.0)
	_status_label.text = "Último resultado: ejercicio superado %s." % ("con ayuda" if used_help else "sin ayuda")
	_show_catalog()
