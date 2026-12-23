class_name SceneBuildExerciseView
extends TriviaExerciseView
## «Arma la escena» (GDD §2): el niño toca una pieza de la bandeja y luego su lugar sobre la
## ilustración. Tocar una pieza colocada la devuelve a la bandeja ya elegida, así que el
## siguiente toque en un lugar la mueve; si no se toca ningún lugar, se queda en la bandeja.
## Poner una pieza en un lugar ocupado devuelve la anterior. «Listo» (en el pie común) comprueba
## cuando todos los lugares tienen pieza; las bien puestas quedan fijas y las demás conservan la
## marca «revisa» hasta el siguiente toque. La ayuda resuelve el siguiente paso: devuelve las
## piezas no fijas, señala un lugar libre y una pieza que encaja en él. Las piezas que no van en la
## escena (distractores) se quedan en la bandeja.

const TILE_SCENE: PackedScene = preload("res://scenes/trivia/ordering/order_box.tscn")
const SLOT_SCENE: PackedScene = preload("res://scenes/trivia/scene_build/build_slot.tscn")
const TILE_SIZE := Vector2(130, 132)
## Con cinco piezas, la bandeja sigue en una sola fila.
const NARROW_TILE_SIZE := Vector2(118, 132)
const MAX_WIDE_TILES := 4
const TILE_FONT_SIZE := 20
## Lado mínimo de una zona táctil, aunque la pieza se vea pequeña.
const MIN_TOUCH_SIZE := Vector2(96.0, 96.0)
const NONE := OrderSlots.EMPTY
## Tras colocar una pieza, tocar el mismo lugar no la retira durante este tiempo: así el segundo
## toque de un doble toque no deshace la colocación.
const REMOVE_GUARD_MSEC := 300

var _data: SceneBuildExerciseData
## Las fichas de la bandeja se indexan como las piezas de los datos.
var _slots: OrderSlots
var _slot_buttons: Array[BuildSlot] = []
var _tiles: Array[OrderBox] = []
var _selected_piece: int = NONE
var _is_interactive: bool = false
var _is_checked: bool = false
var _hinted_slot: int = NONE
var _hinted_piece: int = NONE
var _last_placed_slot: int = NONE
var _last_placed_msec: int = 0

@onready var _stage: Control = %Stage
@onready var _base_image: TextureRect = %BaseImage
@onready var _slot_layer: Control = %Slots
@onready var _tray: Container = %Tray
@onready var _placed_label: Label = %PlacedLabel


func _ready() -> void:
	_stage.resized.connect(_layout)


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as SceneBuildExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «Arma la escena» no válidos.")
	_remove_children()
	_slots = OrderSlots.new(_data.get_slot_count())
	_selected_piece = NONE
	_is_checked = false
	_clear_hint()
	_base_image.texture = _data.base_image
	for index in _data.get_slot_count():
		_slot_buttons.append(_create_slot(index))
	for index in _data.get_piece_count():
		_tiles.append(_create_tile(index))
	_refresh()


func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled
	_selected_piece = NONE
	_refresh()


## Quita las marcas «revisa»; las piezas se quedan donde están.
func clear_marks() -> void:
	_is_checked = false
	_refresh()


func reveal_help() -> void:
	_slots.clear_unlocked()
	_selected_piece = NONE
	_clear_hint()
	clear_marks()
	_hinted_slot = _slots.first_empty_slot()
	if _hinted_slot != NONE:
		_hinted_piece = _free_piece_for(_hinted_slot)
	set_interactive(true)


func get_help_message() -> String:
	return "Toca la pieza marcada «toca» y luego el lugar marcado «aquí». Después completa los demás lugares y pulsa «Listo»."


func get_intro_message() -> String:
	return "Toca una pieza y luego el lugar donde va."


func needs_confirmation() -> bool:
	return true


func is_ready_to_confirm() -> bool:
	return _is_interactive and _slots.is_full()


func confirm() -> void:
	if not is_ready_to_confirm():
		return
	_is_interactive = false
	_is_checked = true
	_selected_piece = NONE
	var all_correct := true
	for slot_index in _slots.get_slot_count():
		if _data.fits(_slots.tile_at(slot_index), slot_index):
			_slots.lock(slot_index)
		else:
			all_correct = false
	_refresh()
	answered.emit(all_correct)


## Rectángulo de la ilustración base tal como se ve, en coordenadas del escenario.
func get_shown_base_rect() -> Rect2:
	var bounds := _data.get_scene_bounds()
	var base_size := _data.base_image.get_size()
	var shown_bounds := ImageFitting.fit(bounds.size * base_size, Rect2(Vector2.ZERO, _stage.size))
	var base_scale := shown_bounds.size / bounds.size
	return Rect2(shown_bounds.position - bounds.position * base_scale, base_scale)


# --- Interacción ---------------------------------------------------------------

func _on_tile_pressed(piece_index: int) -> void:
	if not _is_interactive or _slots.is_tile_placed(piece_index):
		return
	_is_checked = false
	_selected_piece = piece_index
	_refresh()
	interacted.emit()


func _on_slot_pressed(slot_index: int) -> void:
	if not _is_interactive or _slots.is_locked(slot_index):
		return
	_is_checked = false
	if _selected_piece != NONE:
		_place_selected(slot_index)
	elif _slots.tile_at(slot_index) != NONE and not _was_just_placed(slot_index):
		_selected_piece = _slots.tile_at(slot_index)
		_slots.remove(slot_index)
	_refresh()
	interacted.emit()


func _place_selected(slot_index: int) -> void:
	_slots.place_at(_selected_piece, slot_index)
	_selected_piece = NONE
	_last_placed_slot = slot_index
	_last_placed_msec = Time.get_ticks_msec()
	if _hinted_slot != NONE and _slots.tile_at(_hinted_slot) != NONE:
		_clear_hint()


func _was_just_placed(slot_index: int) -> bool:
	return slot_index == _last_placed_slot and Time.get_ticks_msec() - _last_placed_msec < REMOVE_GUARD_MSEC


func _free_piece_for(slot_index: int) -> int:
	for piece_index in _data.get_piece_count():
		if not _slots.is_tile_placed(piece_index) and _data.fits(piece_index, slot_index):
			return piece_index
	return NONE


func _clear_hint() -> void:
	_hinted_slot = NONE
	_hinted_piece = NONE


# --- Construcción --------------------------------------------------------------

func _create_slot(index: int) -> BuildSlot:
	var slot := SLOT_SCENE.instantiate() as BuildSlot
	_slot_layer.add_child(slot)
	slot.setup(index)
	slot.pressed.connect(_on_slot_pressed.bind(index))
	return slot


func _create_tile(index: int) -> OrderBox:
	var tile := TILE_SCENE.instantiate() as OrderBox
	_tray.add_child(tile)
	tile.setup(TILE_SIZE if _data.get_piece_count() <= MAX_WIDE_TILES else NARROW_TILE_SIZE, TILE_FONT_SIZE)
	tile.pressed.connect(_on_tile_pressed.bind(index))
	return tile


func _remove_children() -> void:
	for node: Control in _slot_buttons + _tiles:
		node.get_parent().remove_child(node)
		node.queue_free()
	_slot_buttons.clear()
	_tiles.clear()


# --- Representación ------------------------------------------------------------

func _refresh() -> void:
	for slot in _slot_buttons:
		_show_slot(slot)
	for piece_index in _tiles.size():
		_show_tile(piece_index)
	var placed := _data.get_piece_count() - _count_free_pieces()
	_placed_label.text = "%d de %d piezas colocadas" % [placed, _data.get_slot_count()]
	_layout()


func _count_free_pieces() -> int:
	var free := 0
	for piece_index in _data.get_piece_count():
		if not _slots.is_tile_placed(piece_index):
			free += 1
	return free


func _show_slot(slot: BuildSlot) -> void:
	var piece := _slots.tile_at(slot.slot_index)
	var is_locked := _slots.is_locked(slot.slot_index)
	slot.disabled = not _is_interactive or is_locked
	if piece == NONE:
		var empty_state := BuildSlot.State.TARGETABLE if _selected_piece != NONE else BuildSlot.State.EMPTY
		slot.show_state(BuildSlot.State.HINTED if slot.slot_index == _hinted_slot else empty_state)
		return
	var state := BuildSlot.State.FILLED
	if is_locked:
		state = BuildSlot.State.CORRECT
	elif _is_checked:
		state = BuildSlot.State.WRONG
	slot.show_state(state, _data.piece_images[piece])


func _show_tile(piece_index: int) -> void:
	var tile := _tiles[piece_index]
	var is_placed := _slots.is_tile_placed(piece_index)
	tile.disabled = not _is_interactive or is_placed
	var name_text := _data.piece_names[piece_index]
	var image := _data.piece_images[piece_index]
	if is_placed:
		tile.show_state(OrderBox.State.USED, name_text, image)
	elif piece_index == _selected_piece:
		tile.show_state(OrderBox.State.SELECTED, name_text, image)
	elif piece_index == _hinted_piece:
		tile.show_state(OrderBox.State.HINTED, name_text, image, "toca")
	else:
		tile.show_state(OrderBox.State.FILLED, name_text, image)


## Ubica la base y los lugares sobre el escenario; se repite cuando cambia el tamaño.
func _layout() -> void:
	if _data == null:
		return
	var base_rect := get_shown_base_rect()
	_base_image.position = base_rect.position
	_base_image.size = base_rect.size
	var areas: Array[Rect2] = []
	for area in _data.slot_areas:
		areas.append(ImageFitting.to_shown(area, base_rect))
	for slot in _slot_buttons:
		var piece_rect := areas[slot.slot_index]
		slot.place(ImageFitting.grow_to_min(piece_rect, MIN_TOUCH_SIZE), piece_rect)
		slot.set_touch_areas(piece_rect, areas)
