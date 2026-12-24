class_name DialogueTestBase
extends FlowTestBase
## Ayudantes de las pruebas de la ventana de diálogo en su laboratorio.

const LAB_SCENE: PackedScene = preload("res://scenes/lab/dialogue_lab.tscn")
const MIN_TOUCH := 96.0

var _lab: DialogueLab
var _overlay: DialogueOverlay
var _finished: Array = []
var _shown: Array[int] = []


func _setup() -> void:
	_lab = LAB_SCENE.instantiate() as DialogueLab
	add_child(_lab)
	_overlay = _lab.get_overlay()
	_overlay.dialogue_finished.connect(func(id: StringName, skipped: bool) -> void: _finished.append([id, skipped]))
	_overlay.line_shown.connect(func(index: int, _line: DialogueLine) -> void: _shown.append(index))
	await _frames()


## Todo cabe en la columna, sin tapar el texto y con botones cómodos.
func _check_line(context: String) -> void:
	await _wait(DialoguePortrait.CHANGE_SECONDS)
	var column := _overlay.get_global_rect()
	var box := _overlay.get_box().get_global_rect()
	var label := _overlay.get_text_label()
	var fits := column.encloses(box) and column.encloses(_overlay.get_name_plate().get_global_rect())
	fits = fits and box.encloses(label.get_global_rect()) and label.get_content_height() <= label.size.y + 0.5
	fits = fits and not _overlay.get_name_plate().get_global_rect().intersects(label.get_global_rect())
	for button: Button in [_overlay.get_next_button(), _overlay.get_skip_button()]:
		fits = fits and column.encloses(button.get_global_rect()) and button.size.x >= MIN_TOUCH and button.size.y >= MIN_TOUCH
	fits = fits and _overlay.get_speaker_portrait().size.y > 100.0
	_check(fits, "%s: cabe completa" % context)


## Toca el fondo, fuera de los botones.
func _tap() -> void:
	await _ready_for_tap()
	var column := _overlay.get_global_rect()
	await _click_at(column.position + Vector2(column.size.x / 2.0, 200.0))


func _ready_for_tap() -> void:
	while _overlay.is_open() and not _overlay.is_accepting_input():
		await get_tree().process_frame


func _scene(id: StringName) -> DialogueSequence:
	return DialogueLab.CATALOG.get_sequence(id)
