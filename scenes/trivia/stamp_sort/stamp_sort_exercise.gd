class_name StampSortExerciseView
extends ClueExerciseView
## «Inspector con sello»: el niño desliza cada tarjeta a un lado o toca el sello correspondiente.
## Si acierta, la tarjeta queda sellada y sale hacia ese lado; si falla, vuelve al centro.

## Cuánto hay que deslizar la tarjeta para que cuente al soltarla.
const SWIPE_DISTANCE := 110.0
const CARD_MAX_SIZE := Vector2(430, 460)
const STAMP_SECONDS := 0.4
const FLY_SECONDS := 0.28

var _data: StampSortExerciseData
var _index: int = 0
var _is_dragging: bool = false
var _drag_start_x: float = 0.0
var _is_leaving: bool = false
var _tween: Tween
var _error_detail: String = ""

@onready var _progress_label: Label = %ProgressLabel
@onready var _stage: Control = %Stage
@onready var _pile: Control = %Pile
@onready var _card: StampCard = %Card
@onready var _buttons: Array[Button] = [%LeftStamp, %RightStamp]


func _ready() -> void:
	_stage.resized.connect(_layout)
	_stage.gui_input.connect(_on_stage_gui_input)
	_pile.draw.connect(_draw_pile)
	for side: StampSortExerciseData.Group in [StampSortExerciseData.Group.LEFT, StampSortExerciseData.Group.RIGHT]:
		_buttons[side].pressed.connect(_classify.bind(side))


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as StampSortExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	_index = 0
	_error_detail = ""
	for side: StampSortExerciseData.Group in [StampSortExerciseData.Group.LEFT, StampSortExerciseData.Group.RIGHT]:
		_buttons[side].text = _data.get_side_label(side)
	_show_current_card()


func set_interactive(enabled: bool) -> void:
	super(enabled)
	_refresh_buttons()


func clear_marks() -> void:
	if _card.state == StampCard.State.WRONG:
		_card.set_state(StampCard.State.NORMAL)


func reveal_help() -> void:
	clear_marks()
	_mark_button(_data.card_sides[_index])


func get_error_detail() -> String:
	return _error_detail


func get_help_message() -> String:
	return "Usa el sello con contorno azul: «%s»." % _data.get_side_label(_data.card_sides[_index])


func get_intro_message() -> String:
	return "Desliza la tarjeta hacia su grupo o toca el sello."


func get_card_index() -> int:
	return _index


func _show_clue() -> void:
	if not _is_leaving:
		_mark_button(_data.card_sides[_index])


# --- Interacción ---------------------------------------------------------------

func _on_stage_gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed and _can_play():
			_is_dragging = true
			_drag_start_x = button.position.x
			_stop_tween()
			clear_marks()
		elif not button.pressed and _is_dragging:
			_release(button.position.x - _drag_start_x)
	elif event is InputEventMouseMotion and _is_dragging:
		_offset_card((event as InputEventMouseMotion).position.x - _drag_start_x)


func _release(distance: float) -> void:
	_is_dragging = false
	if absf(distance) >= SWIPE_DISTANCE and _can_play():
		_classify(StampSortExerciseData.Group.LEFT if distance < 0.0 else StampSortExerciseData.Group.RIGHT)
	else:
		_return_card()


func _classify(side: StampSortExerciseData.Group) -> void:
	if not _can_play():
		return
	_is_dragging = false
	_restart_clue_wait()
	if side != _data.card_sides[_index]:
		_error_detail = "«%s» no va en «%s»." % [_data.cards[_index], _data.get_side_label(side)]
		_card.set_state(StampCard.State.WRONG)
		_return_card()
		TouchFx.shake(_buttons[side])
		answered.emit(false)
		return
	_mark_button(-1)
	_is_leaving = true
	_refresh_buttons()
	_card.set_state(StampCard.State.STAMPED, _data.get_side_label(side))
	interacted.emit()
	var direction := -1.0 if side == StampSortExerciseData.Group.LEFT else 1.0
	_stop_tween()
	_tween = create_tween()
	_tween.tween_interval(STAMP_SECONDS)
	_tween.tween_property(_card, "position:x", _card.position.x + direction * _stage.size.x, FLY_SECONDS).set_ease(Tween.EASE_IN)
	_tween.parallel().tween_property(_card, "rotation", direction * 0.35, FLY_SECONDS)
	_tween.tween_callback(_on_card_left)


func _on_card_left() -> void:
	_index += 1
	if _index < _data.cards.size():
		_show_current_card()
		return
	_is_leaving = false
	_card.hide()
	_refresh_progress()
	answered.emit(true)


func _can_play() -> bool:
	return _is_interactive and not _is_leaving and _data != null and _index < _data.cards.size()


# --- Representación ------------------------------------------------------------

func _show_current_card() -> void:
	_stop_tween()
	_is_leaving = false
	_is_dragging = false
	_restart_clue_wait()
	_mark_button(-1)
	_card.show()
	_card.show_card(_data.cards[_index], _data.get_card_image(_index))
	_layout()
	TouchFx.bounce(_card, 0.05)
	_refresh_buttons()
	_refresh_progress()


func _refresh_progress() -> void:
	var total := _data.cards.size()
	_progress_label.text = "Tarjeta %d de %d" % [_index + 1, total] if _index < total else "¡%d tarjetas selladas!" % total
	_pile.queue_redraw()


func _refresh_buttons() -> void:
	for button in _buttons:
		button.disabled = not _can_play()


func _mark_button(side: int) -> void:
	for index in _buttons.size():
		HintOutline.mark(_buttons[index], index == side)


func _card_rect() -> Rect2:
	var card_size := CARD_MAX_SIZE.min(_stage.size - Vector2(120.0, 34.0)).max(Vector2(120, 120))
	return Rect2((_stage.size - card_size) / 2.0 - Vector2(0.0, 8.0), card_size)


func _layout() -> void:
	if _data == null or _is_leaving:
		return
	var rect := _card_rect()
	_card.size = rect.size
	_card.pivot_offset = Vector2(rect.size.x / 2.0, rect.size.y)
	_pile.queue_redraw()
	if _is_dragging:
		return
	if _tween != null and _tween.is_running():
		# La tarjeta ya volvía al centro: sigue hacia el centro nuevo.
		_return_card()
		return
	_card.position = rect.position
	_card.rotation = 0.0


func _offset_card(distance: float) -> void:
	_card.position.x = _card_rect().position.x + distance
	_card.rotation = clampf(distance / 900.0, -0.3, 0.3)


func _return_card() -> void:
	_stop_tween()
	_tween = create_tween().set_parallel()
	_tween.tween_property(_card, "position", _card_rect().position, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_card, "rotation", 0.0, 0.2)


func _stop_tween() -> void:
	if _tween != null:
		_tween.kill()


## Las tarjetas que faltan asoman detrás de la actual.
func _draw_pile() -> void:
	if _data == null:
		return
	var rect := _card_rect()
	var behind := clampi(_data.cards.size() - _index - 1, 0, 2)
	var box := TriviaPalette.make_box(Color("f6e6c6"), UiPalette.PAPER_EDGE)
	for depth in range(behind, 0, -1):
		var inset := depth * 14.0
		_pile.draw_style_box(box, Rect2(rect.position + Vector2(inset, depth * 12.0), rect.size - Vector2(inset * 2.0, 0.0)))
