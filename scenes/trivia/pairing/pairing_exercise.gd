class_name PairingExerciseView
extends TriviaExerciseView
## «Pareo» (GDD §5): el niño toca una tarjeta de cada grupo. Cada combinación se comprueba al
## formarla: las parejas correctas quedan unidas y una equivocada cuenta como error, se suelta en
## el acto y queda marcada hasta el siguiente toque. El reto se resuelve al unir todas.

const ITEM_SCENE: PackedScene = preload("res://scenes/trivia/pairing/pairing_item.tscn")
## Con algún texto más largo que esto, todas las tarjetas usan la letra pequeña.
const LONG_TEXT_CHARS := 26
const LONG_TEXT_SIZE := 23
## Con cuatro parejas de textos largos, las tarjetas de una línea ceden altura a las demás.
const COMPACT_HEIGHT := 100.0
const COMPACT_PAIRS := 4

var _data: PairingExerciseData
var _board: PairingBoard
## Ambas listas se indexan por posición en los datos, no por posición en pantalla.
var _left_items: Array[PairingItem] = []
var _right_items: Array[PairingItem] = []
var _selected: PairingItem = null
var _wrong_items: Array[PairingItem] = []
var _hinted_pair: int = PairingBoard.NONE
var _is_interactive: bool = false

@onready var _left_column: VBoxContainer = %LeftColumn
@onready var _right_column: VBoxContainer = %RightColumn
@onready var _progress_label: Label = %ProgressLabel


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as PairingExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «Pareo» no válidos.")
	_remove_items()
	_board = PairingBoard.new(_data.get_pair_count())
	_selected = null
	_wrong_items.clear()
	_hinted_pair = PairingBoard.NONE
	_left_items = _create_column(_left_column, _data.left_items, _identity_order())
	_right_items = _create_column(_right_column, _data.right_items, _shuffled_order())
	_refresh()
	for column: VBoxContainer in [_left_column, _right_column]:
		JuiceFx.stagger_in(column.get_children(), 0.06)


func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled
	_selected = null
	_refresh()


## Suelta la combinación equivocada. Las parejas unidas se conservan.
func clear_marks() -> void:
	_wrong_items.clear()
	_refresh()


## Resuelve el siguiente paso: marca la próxima pareja para que el niño la una.
func reveal_help() -> void:
	clear_marks()
	_hinted_pair = _board.first_free_left()
	set_interactive(true)


func get_help_message() -> String:
	return "Las dos tarjetas marcadas van juntas. Tócalas para unirlas."


func get_intro_message() -> String:
	return "Toca una tarjeta de cada lado para unirlas."


# --- Construcción --------------------------------------------------------------

func _create_column(column: VBoxContainer, texts: PackedStringArray, order: Array[int]) -> Array[PairingItem]:
	var items: Array[PairingItem] = []
	items.resize(texts.size())
	for item_index in order:
		var item := ITEM_SCENE.instantiate() as PairingItem
		column.add_child(item)
		item.setup(item_index, texts[item_index])
		if _has_long_text():
			item.set_text_size(LONG_TEXT_SIZE)
			if _data.get_pair_count() >= COMPACT_PAIRS:
				item.make_compact(COMPACT_HEIGHT)
		item.fit_height_to_content()
		item.pressed.connect(_on_item_pressed.bind(item))
		JuiceFx.attach_button_feel(item)
		items[item_index] = item
	return items


func _has_long_text() -> bool:
	for text: String in _data.left_items + _data.right_items:
		if text.length() > LONG_TEXT_CHARS:
			return true
	return false


func _identity_order() -> Array[int]:
	var order: Array[int] = []
	for index in _data.get_pair_count():
		order.append(index)
	return order


## Mezcla la columna derecha y evita que quede alineada con la izquierda.
func _shuffled_order() -> Array[int]:
	var order := _identity_order()
	order.shuffle()
	if order == _identity_order():
		order.push_back(order.pop_front())
	return order


func _remove_items() -> void:
	for item in _left_items + _right_items:
		item.get_parent().remove_child(item)
		item.queue_free()
	_left_items.clear()
	_right_items.clear()


# --- Interacción ---------------------------------------------------------------

func _on_item_pressed(item: PairingItem) -> void:
	if not _is_interactive or _is_joined(item):
		return
	if not _wrong_items.is_empty():
		clear_marks()
	if _selected != null and _is_left(_selected) != _is_left(item):
		_try_pair(_selected, item)
		return
	_selected = null if _selected == item else item
	_refresh()
	interacted.emit()


func _try_pair(first: PairingItem, second: PairingItem) -> void:
	var left := first if _is_left(first) else second
	var right := second if left == first else first
	_selected = null
	if not _data.is_correct_pair(left.item_index, right.item_index):
		_wrong_items.assign([left, right])
		for item in _wrong_items:
			JuiceFx.shake(item, 0.03)
		_finish_attempt(false)
		return
	_board.join(left.item_index, right.item_index)
	_play_join(left, right)
	if left.item_index == _hinted_pair:
		_hinted_pair = PairingBoard.NONE
	if _board.is_complete():
		_finish_attempt(true)
	else:
		_refresh()
		interacted.emit()


func _play_join(left: PairingItem, right: PairingItem) -> void:
	AudioManager.play_sfx(&"pair_match")
	JuiceFx.link(self, left, right)
	for item: PairingItem in [left, right]:
		JuiceFx.bounce(item, 0.06)
		JuiceFx.burst_over(item, JuiceFx.GOLD, 10)


func _finish_attempt(is_correct: bool) -> void:
	_is_interactive = false
	_refresh()
	answered.emit(is_correct)


func _is_left(item: PairingItem) -> bool:
	return _left_items.has(item)


func _is_joined(item: PairingItem) -> bool:
	if _is_left(item):
		return _board.is_left_joined(item.item_index)
	return _board.is_right_joined(item.item_index)


# --- Representación ------------------------------------------------------------

func _refresh() -> void:
	for item in _left_items:
		_show_item_state(item, item.item_index)
	for item in _right_items:
		var left_index := _board.left_for(item.item_index)
		_show_item_state(item, left_index if left_index != PairingBoard.NONE else item.item_index)
	_progress_label.text = "Parejas unidas: %d de %d" % [_board.get_joined_count(), _board.get_pair_count()]


## `pair_index` es el índice de la pareja a la que pertenece o pertenecería la tarjeta.
func _show_item_state(item: PairingItem, pair_index: int) -> void:
	var is_joined := _is_joined(item)
	item.disabled = not _is_interactive or is_joined
	if is_joined:
		item.set_state(PairingItem.State.JOINED, pair_index + 1)
	elif _wrong_items.has(item):
		item.set_state(PairingItem.State.WRONG)
	elif item == _selected:
		item.set_state(PairingItem.State.SELECTED)
	elif pair_index == _hinted_pair:
		item.set_state(PairingItem.State.HINTED)
	else:
		item.set_state(PairingItem.State.NORMAL)
