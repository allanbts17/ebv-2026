class_name CombinationLockExerciseView
extends ClueExerciseView
## «Candado antiguo»: girar las ruedas y pulsar «Listo». Las que están bien quedan fijas en verde;
## las demás se marcan en coral y se pueden seguir girando.

const MARGIN := 18.0
const GAP := 12.0
const MAX_HEIGHT := 640.0

var _data: CombinationLockExerciseData
var _wheels: Array[LockWheel] = []
## Hay algo nuevo que comprobar desde la última vez.
var _has_changed: bool = false

@onready var _stage: Control = %Stage
@onready var _body: LockBody = %Body
@onready var _sentence_panel: Control = %SentencePanel
@onready var _sentence: RichTextLabel = %SentenceText


func _ready() -> void:
	_stage.resized.connect(_layout)


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as CombinationLockExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	for wheel in _wheels:
		_body.remove_child(wheel)
		wheel.queue_free()
	_wheels.clear()
	for index in _data.wheels.size():
		var wheel := LockWheel.new(_data.wheels[index], _data.get_start_index(index))
		wheel.turned.connect(_on_wheel_turned)
		_body.add_child(wheel)
		_wheels.append(wheel)
	_has_changed = false
	_body.opening = 0.0
	_sentence_panel.visible = _data.has_sentence()
	_refresh_sentence()
	_restart_clue_wait()
	_layout()


func set_interactive(enabled: bool) -> void:
	super(enabled)
	for wheel in _wheels:
		wheel.is_enabled = enabled
		wheel.refresh()


func clear_marks() -> void:
	for wheel in _wheels:
		if wheel.state == LockWheel.State.WRONG:
			wheel.set_state(LockWheel.State.NORMAL)


func reveal_help() -> void:
	clear_marks()
	_mark_wheel(_next_wrong_wheel())


func get_help_message() -> String:
	var next := _next_wrong_wheel()
	if next == -1:
		return "Todas las ruedas están en su lugar. Pulsa «Listo»."
	return "Gira la rueda con contorno azul hasta «%s»." % _data.wheels[next][_data.solution_indices[next]]


func get_error_detail() -> String:
	var right := _wheels.filter(func(wheel: LockWheel) -> bool: return wheel.state == LockWheel.State.CORRECT).size()
	if right == 0:
		return "Ninguna rueda está en su lugar todavía."
	return "%s. Gira las otras." % ("1 rueda ya encajó" if right == 1 else "%d ruedas ya encajaron" % right)


func get_intro_message() -> String:
	return "Gira cada rueda con las flechas y pulsa «Listo»."


func needs_confirmation() -> bool:
	return true


func is_ready_to_confirm() -> bool:
	return _is_interactive and _has_changed


func confirm() -> void:
	_has_changed = false
	_restart_clue_wait()
	var is_open := true
	for index in _wheels.size():
		var is_right := _is_wheel_right(index)
		is_open = is_open and is_right
		_wheels[index].set_state(LockWheel.State.CORRECT if is_right else LockWheel.State.WRONG)
		if not is_right:
			TouchFx.shake(_wheels[index])
	if is_open:
		_mark_wheel(-1)
		AudioManager.play_sfx(&"lock_open")
		JuiceFx.shake(_body, 0.015)
		create_tween().tween_property(_body, "opening", 1.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		TouchFx.burst(_stage, Vector2(_stage.size.x / 2.0, _body.position.y + LockBody.SHACKLE_HEIGHT), TouchFx.GOLD, 24)
	answered.emit(is_open)


func get_wheels() -> Array[LockWheel]:
	return _wheels


## Texto visible de la frase, sin formato.
func get_sentence_text() -> String:
	return _sentence.get_parsed_text()


func _show_clue() -> void:
	_mark_wheel(_next_wrong_wheel())


func _on_wheel_turned() -> void:
	_has_changed = true
	_refresh_sentence()
	_restart_clue_wait()
	clear_marks()
	for index in _wheels.size():
		if HintOutline.is_marked(_wheels[index]) and _is_wheel_right(index):
			HintOutline.mark(_wheels[index], false)
	interacted.emit()


## La frase se lee con lo que marca ahora cada rueda.
func _refresh_sentence() -> void:
	if not _data.has_sentence():
		return
	var parts := _data.get_sentence_parts()
	var text := FillBlankExerciseView.escape(parts[0])
	for index in _wheels.size():
		text += FillBlankExerciseView.WORD_LOOK % FillBlankExerciseView.escape(_wheels[index].get_selected_text())
		text += FillBlankExerciseView.escape(parts[index + 1])
	_sentence.text = text


func _is_wheel_right(index: int) -> bool:
	return _wheels[index].selected == _data.solution_indices[index]


func _next_wrong_wheel() -> int:
	for index in _wheels.size():
		if not _is_wheel_right(index):
			return index
	return -1


func _mark_wheel(marked: int) -> void:
	for index in _wheels.size():
		HintOutline.mark(_wheels[index], index == marked)


func _layout() -> void:
	if _wheels.is_empty():
		return
	var height := minf(_stage.size.y, MAX_HEIGHT)
	_body.size = Vector2(_stage.size.x, height)
	_body.position = Vector2(0.0, (_stage.size.y - height) / 2.0)
	var width := (_body.size.x - MARGIN * 2.0 - GAP * (_wheels.size() - 1)) / _wheels.size()
	for index in _wheels.size():
		_wheels[index].position = Vector2(MARGIN + index * (width + GAP), LockBody.SHACKLE_HEIGHT + MARGIN)
		_wheels[index].size = Vector2(width, height - LockBody.SHACKLE_HEIGHT - MARGIN * 2.0)
	var tallest := 0.0
	for wheel in _wheels:
		tallest = maxf(tallest, wheel.get_tallest_text())
	for wheel in _wheels:
		wheel.neighbor_height = tallest
