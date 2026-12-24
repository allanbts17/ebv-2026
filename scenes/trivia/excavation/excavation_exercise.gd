class_name ExcavationExerciseView
extends ClueExerciseView
## «Excavación de arena»: frotar aparta la arena y nunca es un error. Un objeto desenterrado se
## elige con un toque; el que lo desentierra no cuenta como elección.

const RUB_RADIUS := 46.0
const TAP_MAX_MOVE := 18.0
const GAP := 30.0

var _data: ExcavationExerciseData
var _mounds: Array[SandMound] = []
var _is_rubbing: bool = false
var _has_moved: bool = false
var _press_point := Vector2.ZERO
var _last_point := Vector2.ZERO
## Objeto que ya estaba a la vista al empezar el toque; -1 si no había ninguno.
var _pressed_mound: int = -1
var _error_detail: String = ""

@onready var _stage: Control = %Stage


func _ready() -> void:
	_stage.resized.connect(_layout)
	_stage.gui_input.connect(_on_stage_gui_input)


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as ExcavationExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	for mound in _mounds:
		_stage.remove_child(mound)
		mound.queue_free()
	_mounds.clear()
	for index in _data.item_names.size():
		var mound := SandMound.new()
		_stage.add_child(mound)
		mound.setup(_data.item_names[index], _data.item_images[index])
		mound.excavated.connect(_on_mound_excavated.bind(mound))
		_mounds.append(mound)
	_is_rubbing = false
	_error_detail = ""
	_restart_clue_wait()
	_layout()


func clear_marks() -> void:
	for mound in _mounds:
		if mound.state == SandMound.State.WRONG:
			mound.set_state(SandMound.State.FOUND)


func reveal_help() -> void:
	clear_marks()
	HintOutline.mark(_mounds[_data.correct_index], true)


func get_error_detail() -> String:
	return _error_detail


func get_help_message() -> String:
	if _mounds[_data.correct_index].is_excavated():
		return "El objeto con contorno azul es el que buscas. Tócalo."
	return "Excava en el montículo con contorno azul y toca lo que aparezca."


func get_intro_message() -> String:
	return "Frota la arena para desenterrar. Luego toca tu respuesta."


func get_mounds() -> Array[SandMound]:
	return _mounds


func _show_clue() -> void:
	HintOutline.mark(_mounds[_data.correct_index], true)


# --- Interacción ---------------------------------------------------------------

func _on_stage_gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed and _is_interactive:
			_start_rub(button.position)
		elif not button.pressed and _is_rubbing:
			_is_rubbing = false
			if not _has_moved and _pressed_mound != -1 and _is_interactive:
				_choose(_pressed_mound)
	elif event is InputEventMouseMotion and _is_rubbing and _is_interactive:
		_continue_rub((event as InputEventMouseMotion).position)


func _start_rub(at: Vector2) -> void:
	_is_rubbing = true
	_has_moved = false
	_press_point = at
	_last_point = at
	_pressed_mound = -1
	for index in _mounds.size():
		if _mounds[index].is_excavated() and _mounds[index].get_rect().has_point(at):
			_pressed_mound = index
	if _mounds.any(func(mound: SandMound) -> bool: return mound.state == SandMound.State.WRONG):
		clear_marks()
		interacted.emit()
	_rub_at(at)


func _continue_rub(at: Vector2) -> void:
	_has_moved = _has_moved or at.distance_to(_press_point) > TAP_MAX_MOVE
	# Un gesto rápido llega en pocos eventos: se recorre el tramo entero.
	var steps := maxi(ceili(at.distance_to(_last_point) / (RUB_RADIUS * 0.6)), 1)
	for step in steps:
		_rub_at(_last_point.lerp(at, (step + 1.0) / steps))
	_last_point = at


func _rub_at(at: Vector2) -> void:
	var removed := 0
	for mound in _mounds:
		if mound.get_rect().grow(RUB_RADIUS).has_point(at):
			removed += mound.rub(at - mound.position, RUB_RADIUS)
	if removed > 0:
		TouchFx.burst(_stage, at, TouchFx.DUST, 5)


func _on_mound_excavated(mound: SandMound) -> void:
	_restart_clue_wait()
	TouchFx.bounce(mound, 0.06)
	interacted.emit()


func _choose(index: int) -> void:
	_restart_clue_wait()
	if index == _data.correct_index:
		HintOutline.mark(_mounds[index], false)
		_mounds[index].set_state(SandMound.State.CORRECT)
		TouchFx.bounce(_mounds[index])
		TouchFx.burst(_stage, _mounds[index].get_rect().get_center())
		answered.emit(true)
		return
	_error_detail = "«%s» no es lo que buscamos." % _data.item_names[index]
	_mounds[index].set_state(SandMound.State.WRONG)
	TouchFx.shake(_mounds[index])
	answered.emit(false)


## Dos por fila; si queda uno solo en la última, va centrado.
func _layout() -> void:
	if _mounds.is_empty():
		return
	var rows := ceili(_mounds.size() / 2.0)
	var width := (_stage.size.x - GAP) / 2.0
	var height := (_stage.size.y - GAP * (rows - 1)) / rows
	var mound_size := Vector2(minf(width, height * 1.05), minf(height, width + SandMound.NAME_HEIGHT))
	var top := (_stage.size.y - mound_size.y * rows - GAP * (rows - 1)) / 2.0
	for index in _mounds.size():
		var row := index / 2
		var in_row := mini(_mounds.size() - row * 2, 2)
		var left := (_stage.size.x - mound_size.x * in_row - GAP * (in_row - 1)) / 2.0
		_mounds[index].size = mound_size
		_mounds[index].position = Vector2(left + (index % 2) * (mound_size.x + GAP), top + row * (mound_size.y + GAP))
