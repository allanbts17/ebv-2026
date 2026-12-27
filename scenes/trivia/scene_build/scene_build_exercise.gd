class_name SceneBuildExerciseView
extends TriviaExerciseView
## «Arma la escena» (GDD §2): el niño arrastra cada pieza de la bandeja a la ilustración. Al soltarla
## queda en el lugar más cercano; si cae lejos de todos, regresa a la bandeja. Una pieza colocada se
## puede arrastrar a otro lugar o sacarla de la escena, y ponerla sobre otra devuelve la anterior a la
## bandeja. «Listo» (en el pie común) comprueba cuando todos los lugares tienen pieza; las bien puestas
## quedan fijas y las demás se marcan en rojo hasta el siguiente toque. Con todo bien, la escena queda
## limpia, sin marcas. La ayuda resuelve el siguiente
## paso: devuelve las piezas no fijas, señala un lugar libre y una pieza que encaja en él. Las piezas
## que no van en la escena (distractores) se quedan en la bandeja. Si el lugar no importa
## (`any_place`), soltar una pieza en cualquier parte de la ilustración la lleva al lugar libre más
## cercano, y solo reemplaza a otra cuando no queda ninguno.

const TILE_SCENE: PackedScene = preload("res://scenes/trivia/ordering/order_box.tscn")
const SLOT_SCENE: PackedScene = preload("res://scenes/trivia/scene_build/build_slot.tscn")
const TILE_SIZE := Vector2(162, 156)
## Con cinco piezas la bandeja pasa a dos filas de fichas bajas, con el dibujo junto al nombre.
const LOW_TILE_SIZE := Vector2(216, 98)
const MAX_ROW_TILES := 4
const TILE_FONT_SIZE := 28
## Lado mínimo de una zona táctil, aunque la pieza se vea pequeña.
const MIN_TOUCH_SIZE := Vector2(96.0, 96.0)
const NONE := OrderSlots.EMPTY
## Hasta qué distancia del borde de un lugar se acepta una pieza soltada fuera de él.
const SNAP_DISTANCE := 90.0
const RETURN_SECONDS := 0.26
const LIFT_SCALE := 1.06
const LIFT_SHADOW := Color(0.2, 0.12, 0.05, 0.28)
const LIFT_OFFSET := Vector2(6, 10)

var _data: SceneBuildExerciseData
## Las fichas de la bandeja se indexan como las piezas de los datos.
var _slots: OrderSlots
var _slot_buttons: Array[BuildSlot] = []
var _tiles: Array[OrderBox] = []
## Pieza en la mano; NONE si no se arrastra ninguna.
var _dragged_piece: int = NONE
var _is_interactive: bool = false
var _is_checked: bool = false
var _hinted_slot: int = NONE
var _hinted_piece: int = NONE
## Dibujo de la pieza que sigue al dedo, por encima de todo.
var _floating := TextureRect.new()
var _floating_tween: Tween
var _shadow := TextureRect.new()

@onready var _stage: Control = %Stage
@onready var _base_image: TextureRect = %BaseImage
@onready var _slot_layer: Control = %Slots
@onready var _tray: Container = %Tray
@onready var _placed_label: Label = %PlacedLabel


func _ready() -> void:
	_stage.resized.connect(_layout)
	_floating.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_floating.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_floating.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_floating.top_level = true
	_floating.hide()
	_floating.offset_transform_enabled = true
	_floating.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	_floating.offset_transform_scale = Vector2.ONE * LIFT_SCALE
	_shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shadow.show_behind_parent = true
	_shadow.self_modulate = LIFT_SHADOW
	_shadow.material = _make_shadow_material()
	_floating.add_child(_shadow)
	add_child(_floating)


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as SceneBuildExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «Arma la escena» no válidos.")
	_remove_children()
	_slots = OrderSlots.new(_data.get_slot_count())
	_stop_dragging()
	_is_checked = false
	_clear_hint()
	_base_image.texture = _data.base_image
	for index in _data.get_slot_count():
		_slot_buttons.append(_create_slot(index))
	for index in _data.get_piece_count():
		_tiles.append(_create_tile(index))
	_refresh()
	JuiceFx.stagger_in(_tiles, 0.05, 0.0, false)


func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled
	_stop_dragging()
	_refresh()


## Quita las marcas de error; las piezas se quedan donde están.
func clear_marks() -> void:
	_is_checked = false
	_refresh()


func reveal_help() -> void:
	_slots.clear_unlocked()
	_stop_dragging()
	_clear_hint()
	clear_marks()
	_hinted_slot = _slots.first_empty_slot()
	if _hinted_slot != NONE:
		_hinted_piece = _free_piece_for(_hinted_slot)
	set_interactive(true)


func get_help_message() -> String:
	return "Arrastra la pieza amarilla hasta el contorno azul. Después coloca las demás y pulsa «Listo»."


func get_intro_message() -> String:
	if _data != null and _data.any_place:
		return "Arrastra a la escena solo las piezas que pertenecen. Puedes ponerlas donde quieras."
	return "Arrastra cada pieza hasta su lugar en la escena."


func needs_confirmation() -> bool:
	return true


func is_ready_to_confirm() -> bool:
	return _is_interactive and _slots.is_full()


func confirm() -> void:
	if not is_ready_to_confirm():
		return
	_is_interactive = false
	_is_checked = true
	var all_correct := true
	for slot_index in _slots.get_slot_count():
		if _data.fits(_slots.tile_at(slot_index), slot_index):
			_slots.lock(slot_index)
		else:
			all_correct = false
	_refresh()
	if all_correct:
		JuiceFx.sweep(_stage, Rect2(Vector2.ZERO, _stage.size).intersection(_base_image.get_rect()))
	else:
		for slot in _slot_buttons:
			if slot.state == BuildSlot.State.WRONG:
				JuiceFx.shake(slot, 0.04)
	answered.emit(all_correct)


## Rectángulo de la ilustración base tal como se ve, en coordenadas del escenario.
func get_shown_base_rect() -> Rect2:
	var bounds := _data.get_scene_bounds()
	var base_size := _data.base_image.get_size()
	var shown_bounds := ImageFitting.fit(bounds.size * base_size, Rect2(Vector2.ZERO, _stage.size))
	var base_scale := shown_bounds.size / bounds.size
	return Rect2(shown_bounds.position - bounds.position * base_scale, base_scale)


# --- Interacción ---------------------------------------------------------------

func _on_tile_gui_input(event: InputEvent, piece_index: int) -> void:
	if _is_press(event) and _dragged_piece == NONE and _is_interactive and not _slots.is_tile_placed(piece_index):
		_start_dragging(piece_index, _global_point(event, _tiles[piece_index]))
	else:
		_continue_dragging(event, _tiles[piece_index])


func _on_slot_gui_input(event: InputEvent, slot_index: int) -> void:
	var piece := _slots.tile_at(slot_index)
	if _is_press(event) and _dragged_piece == NONE and _is_interactive and piece != NONE and not _slots.is_locked(slot_index):
		_slots.remove(slot_index)
		_start_dragging(piece, _global_point(event, _slot_buttons[slot_index]))
	else:
		_continue_dragging(event, _slot_buttons[slot_index])


func _is_press(event: InputEvent) -> bool:
	var button := event as InputEventMouseButton
	return button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT


## La pieza ya tiene en la mano el tamaño que tendrá en la escena.
func _start_dragging(piece_index: int, at: Vector2) -> void:
	_is_checked = false
	_dragged_piece = piece_index
	if _floating_tween != null:
		_floating_tween.kill()
	_floating.texture = _data.piece_images[piece_index]
	_floating.size = _shown_piece_size(piece_index)
	_shadow.texture = _floating.texture
	_shadow.size = _floating.size
	_shadow.position = LIFT_OFFSET
	_floating.show()
	_move_floating(at)
	_refresh()
	interacted.emit()


## El control donde empezó el toque recibe también el movimiento y el final, aunque el dedo salga de él.
func _continue_dragging(event: InputEvent, source: Control) -> void:
	if _dragged_piece == NONE:
		return
	if event is InputEventMouseMotion:
		_move_floating(_global_point(event, source))
		return
	var button := event as InputEventMouseButton
	if button != null and not button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		var at := _global_point(event, source)
		_move_floating(at)
		_drop(at)


func _global_point(event: InputEvent, source: Control) -> Vector2:
	return source.get_global_transform() * (event as InputEventMouse).position


func _move_floating(at: Vector2) -> void:
	_floating.global_position = at - _floating.size / 2.0


func _drop(at: Vector2) -> void:
	var piece := _dragged_piece
	var slot_index := _nearest_slot(_stage.get_global_transform().affine_inverse() * at)
	_dragged_piece = NONE
	if slot_index == NONE:
		_return_floating(_tiles[piece])
	else:
		_floating.hide()
		_slots.place_at(piece, slot_index)
		_play_snap(_slot_buttons[slot_index])
		var used_hint := _data.any_place and piece == _hinted_piece
		if used_hint or (_hinted_slot != NONE and _slots.tile_at(_hinted_slot) != NONE):
			_clear_hint()
	_refresh()
	interacted.emit()


## El lugar sin pieza fija más cercano al punto, o NONE si todos quedan lejos. Dentro de varios a la
## vez, el de centro más cercano. Si el lugar no importa, vale toda la ilustración y se prefieren los
## lugares libres.
func _nearest_slot(point: Vector2) -> int:
	var base_rect := get_shown_base_rect()
	var accepts_anywhere := _data.any_place and base_rect.has_point(point)
	var only_free := _data.any_place and not _slots.is_full()
	var nearest := NONE
	var nearest_distance := Vector2.INF
	for slot_index in _slots.get_slot_count():
		if _slots.is_locked(slot_index) or (only_free and _slots.tile_at(slot_index) != NONE):
			continue
		var area := ImageFitting.to_shown(_data.slot_areas[slot_index], base_rect)
		var distance := Vector2(point.distance_to(point.clamp(area.position, area.end)), point.distance_to(area.get_center()))
		if (accepts_anywhere or distance.x <= SNAP_DISTANCE) and distance < nearest_distance:
			nearest = slot_index
			nearest_distance = distance
	return nearest


func _return_floating(tile: OrderBox) -> void:
	_floating_tween = create_tween()
	_floating_tween.tween_property(_floating, "global_position",
			tile.get_global_rect().get_center() - _floating.size / 2.0, RETURN_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_floating_tween.tween_callback(_floating.hide)


func _play_snap(slot: BuildSlot) -> void:
	AudioManager.play_sfx(&"piece_snap")
	JuiceFx.bounce(slot, 0.08)
	JuiceFx.burst(_slot_layer, slot.get_rect().get_center(), JuiceFx.GOLD, 10)


## Silueta de la pieza en un solo color.
static func _make_shadow_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = "shader_type canvas_item;\nvoid fragment() { COLOR = vec4(COLOR.rgb * 0.0, COLOR.a); }"
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


## Suelta la pieza sin colocarla: sigue en la bandeja.
func _stop_dragging() -> void:
	_dragged_piece = NONE
	_floating.hide()


func _shown_piece_size(piece_index: int) -> Vector2:
	var own_slot := maxi(_data.slot_kinds.find(_data.piece_kinds[piece_index]), 0)
	return ImageFitting.to_shown(_data.slot_areas[own_slot], get_shown_base_rect()).size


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
	slot.gui_input.connect(_on_slot_gui_input.bind(index))
	return slot


func _create_tile(index: int) -> OrderBox:
	var tile := TILE_SCENE.instantiate() as OrderBox
	_tray.add_child(tile)
	var fits_in_row := _data.get_piece_count() <= MAX_ROW_TILES
	tile.setup(TILE_SIZE if fits_in_row else LOW_TILE_SIZE, TILE_FONT_SIZE)
	if not fits_in_row:
		tile.set_image_beside_text()
	tile.gui_input.connect(_on_tile_gui_input.bind(index))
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
	# Un lugar vacío no responde: las piezas se sueltan encima. Durante un arrastre no se toca, porque
	# el lugar del que salió la pieza sigue recibiendo el movimiento.
	if _dragged_piece == NONE:
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE if piece == NONE else Control.MOUSE_FILTER_STOP
	if piece == NONE:
		slot.show_state(BuildSlot.State.HINTED if slot.slot_index == _hinted_slot else BuildSlot.State.EMPTY)
		return
	var state := BuildSlot.State.FILLED
	if _is_solved():
		state = BuildSlot.State.FILLED
	elif is_locked:
		state = BuildSlot.State.CORRECT
	elif _is_checked:
		state = BuildSlot.State.WRONG
	slot.show_state(state, _data.piece_images[piece])


func _is_solved() -> bool:
	return range(_slots.get_slot_count()).all(_slots.is_locked)


func _show_tile(piece_index: int) -> void:
	var tile := _tiles[piece_index]
	var is_placed := _slots.is_tile_placed(piece_index)
	tile.disabled = not _is_interactive or is_placed
	var name_text := _data.piece_names[piece_index]
	var image := _data.piece_images[piece_index]
	if is_placed or piece_index == _dragged_piece:
		tile.show_state(OrderBox.State.USED, name_text, image)
	elif piece_index == _hinted_piece:
		tile.show_state(OrderBox.State.HINTED, name_text, image)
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
	for slot_index in _data.get_slot_count():
		var piece := _slots.tile_at(slot_index)
		var area := _data.slot_areas[slot_index] if piece == NONE else _data.get_piece_area(piece, slot_index)
		areas.append(ImageFitting.to_shown(area, base_rect))
	for slot in _slot_buttons:
		var piece_rect := areas[slot.slot_index]
		slot.place(ImageFitting.grow_to_min(piece_rect, MIN_TOUCH_SIZE), piece_rect)
		slot.set_touch_areas(piece_rect, areas)
