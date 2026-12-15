class_name PairingExerciseView
extends TriviaExerciseView
## «Pareo»: el niño toca un elemento de cada columna para unirlos y pulsa «Comprobar» cuando
## todas las parejas están formadas. Tras un error, las parejas correctas quedan fijas y solo
## se rehacen las equivocadas.

const ITEM_SCENE: PackedScene = preload("res://scenes/trivia/pairing/pairing_item.tscn")
const CHECK_TEXT := "Comprobar"
const INCOMPLETE_TEXT := "Une todas las parejas"

var _data: PairingExerciseData
var _board: PairingBoard
## Ambas listas se indexan por posición en los datos, no por posición en pantalla.
var _left_items: Array[PairingItem] = []
var _right_items: Array[PairingItem] = []
var _selected: PairingItem = null
var _is_interactive: bool = false
var _is_checked: bool = false
var _is_hinted: bool = false

@onready var _left_column: VBoxContainer = %LeftColumn
@onready var _right_column: VBoxContainer = %RightColumn
@onready var _check_button: Button = %CheckAnswerButton


func _ready() -> void:
	_check_button.pressed.connect(_on_check_pressed)


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as PairingExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «Pareo» no válidos.")
	_remove_items()
	_board = PairingBoard.new(_data.get_pair_count())
	_selected = null
	_is_checked = false
	_is_hinted = false
	_left_items = _create_column(_left_column, _data.left_items, _identity_order())
	_right_items = _create_column(_right_column, _data.right_items, _shuffled_order())
	_refresh()


func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled
	_selected = null
	_refresh()


func clear_marks() -> void:
	for left_index in _board.get_pair_count():
		_board.unlink_left(left_index)
	_is_checked = false
	_selected = null
	_refresh()


func reveal_help() -> void:
	clear_marks()
	_is_hinted = true
	set_interactive(true)


func get_help_message() -> String:
	return "Las parejas que faltan tienen el mismo número. Únelas y pulsa «%s»." % CHECK_TEXT


# --- Construcción --------------------------------------------------------------

func _create_column(column: VBoxContainer, texts: PackedStringArray, order: Array[int]) -> Array[PairingItem]:
	var items: Array[PairingItem] = []
	items.resize(texts.size())
	for item_index in order:
		var item := ITEM_SCENE.instantiate() as PairingItem
		column.add_child(item)
		item.setup(item_index, texts[item_index])
		item.pressed.connect(_on_item_pressed.bind(item))
		items[item_index] = item
	return items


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
	if not _is_interactive:
		return
	if _selected != null and _is_left(_selected) != _is_left(item):
		_link(_selected, item)
		_selected = null
	elif _selected == item:
		_selected = null
	else:
		_unlink(item)
		_selected = item
	_refresh()


func _on_check_pressed() -> void:
	if not _is_interactive or not _board.is_complete():
		return
	_is_interactive = false
	_is_checked = true
	var is_all_correct := true
	for left_index in _board.get_pair_count():
		if _data.is_correct_pair(left_index, _board.right_for(left_index)):
			_board.lock_left(left_index)
		else:
			is_all_correct = false
	_refresh()
	answered.emit(is_all_correct)


func _link(first: PairingItem, second: PairingItem) -> void:
	var left := first if _is_left(first) else second
	var right := second if left == first else first
	_board.link(left.item_index, right.item_index)


func _unlink(item: PairingItem) -> void:
	if _is_left(item):
		_board.unlink_left(item.item_index)
	else:
		_board.unlink_right(item.item_index)


func _is_left(item: PairingItem) -> bool:
	return _left_items.has(item)


# --- Representación ------------------------------------------------------------

func _refresh() -> void:
	for item in _left_items:
		_show_item_state(item, item.item_index, _board.right_for(item.item_index))
	for item in _right_items:
		_show_item_state(item, _board.left_for(item.item_index), item.item_index)
	var can_check := _is_interactive and _board.is_complete()
	_check_button.disabled = not can_check
	_check_button.text = CHECK_TEXT if _board.is_complete() else INCOMPLETE_TEXT


## Muestra un elemento según la pareja (left_index, right_index) a la que pertenece.
## Uno de los dos índices es el del propio elemento; el otro es NONE si no está unido.
func _show_item_state(item: PairingItem, left_index: int, right_index: int) -> void:
	var is_paired := left_index != PairingBoard.NONE and right_index != PairingBoard.NONE
	var is_locked := is_paired and _board.is_left_locked(left_index)
	item.disabled = not _is_interactive or is_locked
	if is_locked:
		item.set_state(PairingItem.State.CORRECT, left_index + 1)
	elif is_paired and _is_checked:
		item.set_state(PairingItem.State.WRONG, left_index + 1)
	elif is_paired:
		item.set_state(PairingItem.State.PAIRED, left_index + 1)
	elif item == _selected:
		item.set_state(PairingItem.State.SELECTED)
	elif _is_hinted:
		item.set_state(PairingItem.State.HINTED, item.item_index + 1)
	else:
		item.set_state(PairingItem.State.NORMAL)
