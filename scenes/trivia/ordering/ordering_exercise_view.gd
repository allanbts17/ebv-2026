class_name OrderingExerciseView
extends TriviaExerciseView
## Base de los formatos de ordenar («Ordena la palabra», «Ordena la historia»). Tocar una ficha
## de la bandeja la pone en la primera casilla libre; tocar una casilla ocupada la devuelve.
## «Listo» (en el pie común) comprueba la fila. Tras un error, las casillas confirmadas quedan
## fijas y las demás conservan su ficha marcada en rojo hasta el siguiente toque; el niño
## las devuelve a la bandeja tocándolas. La ayuda resuelve el siguiente paso: devuelve las fichas
## no confirmadas, señala la primera casilla libre y una ficha que va ahí.
##
## Cada formato carga sus datos y decide qué elemento va en cada casilla, cómo se ve cada
## elemento y qué casillas se marcan y se fijan tras un error. La escena debe tener los nodos
## únicos %SlotRow y %Tray.

const BOX_SCENE: PackedScene = preload("res://scenes/trivia/ordering/order_box.tscn")
const MAX_SHUFFLE_TRIES := 20

var _slots: OrderSlots
## Elemento que muestra cada ficha, en el orden mezclado de la bandeja.
var _tile_items: Array[int] = []
var _slot_boxes: Array[OrderBox] = []
var _tile_boxes: Array[OrderBox] = []
var _is_interactive: bool = false
var _is_checked: bool = false
var _wrong_slots: Array[int] = []
var _hinted_slot: int = OrderSlots.EMPTY
var _hinted_tile: int = OrderSlots.EMPTY

@onready var _slot_row: Container = %SlotRow
@onready var _tray: Container = %Tray


func show_exercise(data: TriviaExerciseData) -> void:
	var item_count := _load_data(data)
	_remove_boxes()
	_slots = OrderSlots.new(item_count)
	_tile_items = _shuffled_items(item_count)
	_is_checked = false
	_wrong_slots.clear()
	_clear_hint()
	_slot_boxes = _create_boxes(_slot_row, item_count, _get_slot_size(), _on_slot_pressed, true)
	_tile_boxes = _create_boxes(_tray, item_count, _get_tile_size(), _on_tile_pressed, false)
	_refresh()
	JuiceFx.stagger_in(_tile_boxes, 0.04, 0.0, false)


func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled
	_refresh()


## Quita las marcas de error; las fichas se quedan donde están.
func clear_marks() -> void:
	_is_checked = false
	_wrong_slots.clear()
	_refresh()


func reveal_help() -> void:
	_slots.clear_unlocked()
	_clear_hint()
	clear_marks()
	_hinted_slot = _slots.first_empty_slot()
	if _hinted_slot != OrderSlots.EMPTY:
		_hinted_tile = _free_tile_for(_hinted_slot)
	set_interactive(true)


func needs_confirmation() -> bool:
	return true


func is_ready_to_confirm() -> bool:
	return _is_interactive and _slots.is_full()


func confirm() -> void:
	if not is_ready_to_confirm():
		return
	_is_interactive = false
	_is_checked = true
	var correct_by_slot: Array[bool] = []
	for slot_index in _slots.get_slot_count():
		correct_by_slot.append(_is_item_correct_at(slot_index, _item_in(slot_index)))
	for slot_index in _select_locked_slots(correct_by_slot):
		_slots.lock(slot_index)
	_wrong_slots = _select_wrong_slots(correct_by_slot)
	_refresh()
	if correct_by_slot.has(false):
		for slot_index in _wrong_slots:
			JuiceFx.shake(_slot_boxes[slot_index], 0.05)
	else:
		JuiceFx.wave(_slot_boxes)
	answered.emit(not correct_by_slot.has(false))


# --- Para cada formato ---------------------------------------------------------

## Valida y guarda los datos; devuelve cuántos elementos (y casillas) hay.
func _load_data(_data: TriviaExerciseData) -> int:
	push_error("%s debe implementar _load_data()." % name)
	return 0


func _is_item_correct_at(_slot_index: int, _item: int) -> bool:
	push_error("%s debe implementar _is_item_correct_at()." % name)
	return false


func _get_item_text(_item: int) -> String:
	return ""


func _get_item_image(_item: int) -> Texture2D:
	return null


## Guía discreta en una casilla vacía.
func _get_empty_slot_text(_slot_index: int) -> String:
	return ""


func _get_slot_size() -> Vector2:
	return Vector2(72, 104)


func _get_tile_size() -> Vector2:
	return Vector2(84, 92)


func _get_font_size() -> int:
	return 44


## Letras con Lilita One; pies de viñeta con Baloo 2.
func _uses_title_font() -> bool:
	return false


## Casillas que se marcan en rojo tras un error. Por defecto, todas las equivocadas.
func _select_wrong_slots(correct_by_slot: Array[bool]) -> Array[int]:
	var wrong: Array[int] = []
	for slot_index in correct_by_slot.size():
		if not correct_by_slot[slot_index]:
			wrong.append(slot_index)
	return wrong


## Casillas que quedan fijas tras comprobar. Por defecto, todas las correctas.
func _select_locked_slots(correct_by_slot: Array[bool]) -> Array[int]:
	var locked: Array[int] = []
	for slot_index in correct_by_slot.size():
		if correct_by_slot[slot_index]:
			locked.append(slot_index)
	return locked


# --- Construcción --------------------------------------------------------------

func _create_boxes(parent: Container, count: int, box_size: Vector2, on_pressed: Callable, are_slots: bool) -> Array[OrderBox]:
	var boxes: Array[OrderBox] = []
	for index in count:
		var box := BOX_SCENE.instantiate() as OrderBox
		parent.add_child(box)
		box.setup(box_size, _get_font_size(), are_slots, _uses_title_font())
		box.pressed.connect(on_pressed.bind(index))
		JuiceFx.attach_button_feel(box)
		boxes.append(box)
	return boxes


## Mezcla los elementos evitando, si se puede, que la bandeja ya muestre la solución.
func _shuffled_items(count: int) -> Array[int]:
	var items: Array[int] = []
	for item in count:
		items.append(item)
	for attempt in MAX_SHUFFLE_TRIES:
		items.shuffle()
		if not _is_solution_order(items):
			break
	return items


func _is_solution_order(items: Array[int]) -> bool:
	for slot_index in items.size():
		if not _is_item_correct_at(slot_index, items[slot_index]):
			return false
	return true


func _remove_boxes() -> void:
	for box in _slot_boxes + _tile_boxes:
		box.get_parent().remove_child(box)
		box.queue_free()
	_slot_boxes.clear()
	_tile_boxes.clear()


# --- Interacción ---------------------------------------------------------------

func _on_tile_pressed(tile_index: int) -> void:
	if not _is_interactive or _slots.is_tile_placed(tile_index) or _slots.is_full():
		return
	_is_checked = false
	_wrong_slots.clear()
	_slots.place(tile_index)
	if _hinted_slot != OrderSlots.EMPTY and _slots.tile_at(_hinted_slot) != OrderSlots.EMPTY:
		_clear_hint()
	_refresh()
	_fly_to_slot(tile_index)
	interacted.emit()


func _on_slot_pressed(slot_index: int) -> void:
	if not _is_interactive or _slots.tile_at(slot_index) == OrderSlots.EMPTY or _slots.is_locked(slot_index):
		return
	_is_checked = false
	_wrong_slots.clear()
	var tile_index := _slots.tile_at(slot_index)
	_slots.remove(slot_index)
	_refresh()
	JuiceFx.fly_from(_tile_boxes[tile_index], _slot_boxes[slot_index].get_global_rect().get_center())
	interacted.emit()


func _fly_to_slot(tile_index: int) -> void:
	AudioManager.play_sfx(&"piece_snap")
	for slot_index in _slots.get_slot_count():
		if _slots.tile_at(slot_index) == tile_index:
			JuiceFx.fly_from(_slot_boxes[slot_index], _tile_boxes[tile_index].get_global_rect().get_center())


func _item_in(slot_index: int) -> int:
	var tile_index := _slots.tile_at(slot_index)
	return OrderSlots.EMPTY if tile_index == OrderSlots.EMPTY else _tile_items[tile_index]


func _free_tile_for(slot_index: int) -> int:
	for tile_index in _tile_items.size():
		if not _slots.is_tile_placed(tile_index) and _is_item_correct_at(slot_index, _tile_items[tile_index]):
			return tile_index
	return OrderSlots.EMPTY


func _clear_hint() -> void:
	_hinted_slot = OrderSlots.EMPTY
	_hinted_tile = OrderSlots.EMPTY


# --- Representación ------------------------------------------------------------

func _refresh() -> void:
	for slot_index in _slot_boxes.size():
		_show_slot(slot_index)
	for tile_index in _tile_boxes.size():
		_show_tile(tile_index)


func _show_slot(slot_index: int) -> void:
	var box := _slot_boxes[slot_index]
	var item := _item_in(slot_index)
	var is_locked := _slots.is_locked(slot_index)
	box.disabled = not _is_interactive or item == OrderSlots.EMPTY or is_locked
	if item == OrderSlots.EMPTY:
		if slot_index == _hinted_slot:
			box.show_state(OrderBox.State.HINTED, _get_empty_slot_text(slot_index))
		else:
			box.show_state(OrderBox.State.EMPTY, _get_empty_slot_text(slot_index))
		return
	var state := OrderBox.State.FILLED
	if is_locked:
		state = OrderBox.State.CORRECT
	elif _is_checked and _wrong_slots.has(slot_index):
		state = OrderBox.State.WRONG
	box.show_state(state, _get_item_text(item), _get_item_image(item))


func _show_tile(tile_index: int) -> void:
	var box := _tile_boxes[tile_index]
	var item := _tile_items[tile_index]
	var is_placed := _slots.is_tile_placed(tile_index)
	box.disabled = not _is_interactive or is_placed
	if is_placed:
		box.show_state(OrderBox.State.USED, _get_item_text(item), _get_item_image(item))
	elif tile_index == _hinted_tile:
		box.show_state(OrderBox.State.HINTED, _get_item_text(item), _get_item_image(item))
	else:
		box.show_state(OrderBox.State.FILLED, _get_item_text(item), _get_item_image(item))
