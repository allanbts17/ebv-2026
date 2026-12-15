class_name WordOrderExerciseView
extends TriviaExerciseView
## «Ordena la palabra» (GDD §7): tocar una ficha de la bandeja la pone en la primera casilla
## libre; tocar una casilla ocupada devuelve su letra. «Listo» comprueba la palabra. Tras un
## error, las letras bien colocadas quedan fijas y las demás vuelven a la bandeja.

const BOX_SCENE: PackedScene = preload("res://scenes/trivia/word_order/letter_box.tscn")
const SLOT_SIZE := Vector2(72, 104)
const TILE_SIZE := Vector2(84, 92)
const MAX_SHUFFLE_TRIES := 20

var _data: WordOrderExerciseData
var _slots: WordSlots
## Letra de cada ficha, en el orden mezclado de la bandeja.
var _tile_letters := PackedStringArray()
var _slot_boxes: Array[LetterBox] = []
var _tile_boxes: Array[LetterBox] = []
var _is_interactive: bool = false
var _is_checked: bool = false
var _hinted_slot: int = WordSlots.EMPTY
var _hinted_tile: int = WordSlots.EMPTY

@onready var _slot_row: HBoxContainer = %SlotRow
@onready var _tray: HFlowContainer = %Tray
@onready var _ready_button: Button = %ReadyButton


func _ready() -> void:
	_ready_button.pressed.connect(_on_ready_pressed)


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as WordOrderExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «Ordena la palabra» no válidos.")
	_remove_boxes()
	_slots = WordSlots.new(_data.word.length())
	_tile_letters = _shuffled_letters()
	_is_checked = false
	_clear_hint()
	_slot_boxes = _create_boxes(_slot_row, _tile_letters.size(), SLOT_SIZE, _on_slot_pressed)
	_tile_boxes = _create_boxes(_tray, _tile_letters.size(), TILE_SIZE, _on_tile_pressed)
	_refresh()


func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled
	_refresh()


## Devuelve a la bandeja las letras mal colocadas; las fijas se quedan.
func clear_marks() -> void:
	_slots.clear_unlocked()
	_is_checked = false
	_clear_hint()
	_refresh()


## Resuelve el siguiente paso: señala la primera casilla libre y una ficha con su letra.
func reveal_help() -> void:
	clear_marks()
	_hinted_slot = _slots.first_empty_slot()
	if _hinted_slot != WordSlots.EMPTY:
		_hinted_tile = _free_tile_with(_data.word[_hinted_slot])
	set_interactive(true)


func get_help_message() -> String:
	return "Toca la ficha marcada para ponerla en la casilla «aquí». Luego completa la palabra y pulsa «Listo»."


# --- Construcción --------------------------------------------------------------

func _create_boxes(parent: Container, count: int, box_size: Vector2, on_pressed: Callable) -> Array[LetterBox]:
	var boxes: Array[LetterBox] = []
	for index in count:
		var box := BOX_SCENE.instantiate() as LetterBox
		parent.add_child(box)
		box.setup(box_size)
		box.pressed.connect(on_pressed.bind(index))
		boxes.append(box)
	return boxes


## Mezcla las letras evitando, si se puede, que la bandeja ya muestre la palabra.
func _shuffled_letters() -> PackedStringArray:
	var letters: Array = Array(_data.get_letters())
	for attempt in MAX_SHUFFLE_TRIES:
		letters.shuffle()
		if "".join(PackedStringArray(letters)) != _data.word:
			break
	return PackedStringArray(letters)


func _remove_boxes() -> void:
	for box in _slot_boxes + _tile_boxes:
		box.get_parent().remove_child(box)
		box.queue_free()
	_slot_boxes.clear()
	_tile_boxes.clear()


# --- Interacción ---------------------------------------------------------------

func _on_tile_pressed(tile_index: int) -> void:
	if not _is_interactive or _slots.is_tile_placed(tile_index):
		return
	_slots.place(tile_index)
	if _hinted_slot != WordSlots.EMPTY and _slots.tile_at(_hinted_slot) != WordSlots.EMPTY:
		_clear_hint()
	_refresh()


func _on_slot_pressed(slot_index: int) -> void:
	if not _is_interactive or _slots.tile_at(slot_index) == WordSlots.EMPTY or _slots.is_locked(slot_index):
		return
	_slots.remove(slot_index)
	_refresh()


func _on_ready_pressed() -> void:
	if not _is_interactive or not _slots.is_full():
		return
	_is_interactive = false
	_is_checked = true
	var is_word_correct := true
	for slot_index in _slots.get_slot_count():
		if _data.is_letter_correct(slot_index, _letter_in(slot_index)):
			_slots.lock(slot_index)
		else:
			is_word_correct = false
	_refresh()
	answered.emit(is_word_correct)


func _letter_in(slot_index: int) -> String:
	var tile_index := _slots.tile_at(slot_index)
	return "" if tile_index == WordSlots.EMPTY else _tile_letters[tile_index]


func _free_tile_with(letter: String) -> int:
	for tile_index in _tile_letters.size():
		if _tile_letters[tile_index] == letter and not _slots.is_tile_placed(tile_index):
			return tile_index
	return WordSlots.EMPTY


func _clear_hint() -> void:
	_hinted_slot = WordSlots.EMPTY
	_hinted_tile = WordSlots.EMPTY


# --- Representación ------------------------------------------------------------

func _refresh() -> void:
	for slot_index in _slot_boxes.size():
		_show_slot(slot_index)
	for tile_index in _tile_boxes.size():
		_show_tile(tile_index)
	_ready_button.disabled = not (_is_interactive and _slots.is_full())


func _show_slot(slot_index: int) -> void:
	var box := _slot_boxes[slot_index]
	var letter := _letter_in(slot_index)
	var is_locked := _slots.is_locked(slot_index)
	box.disabled = not _is_interactive or letter.is_empty() or is_locked
	if letter.is_empty():
		var is_hinted := slot_index == _hinted_slot
		box.show_state(LetterBox.State.HINTED if is_hinted else LetterBox.State.EMPTY, "", "aquí" if is_hinted else "")
	elif is_locked:
		box.show_state(LetterBox.State.CORRECT, letter)
	elif _is_checked:
		box.show_state(LetterBox.State.WRONG, letter)
	else:
		box.show_state(LetterBox.State.LETTER, letter)


func _show_tile(tile_index: int) -> void:
	var box := _tile_boxes[tile_index]
	var is_placed := _slots.is_tile_placed(tile_index)
	box.disabled = not _is_interactive or is_placed
	if is_placed:
		box.show_state(LetterBox.State.USED)
	elif tile_index == _hinted_tile:
		box.show_state(LetterBox.State.HINTED, _tile_letters[tile_index], "toca")
	else:
		box.show_state(LetterBox.State.LETTER, _tile_letters[tile_index])
