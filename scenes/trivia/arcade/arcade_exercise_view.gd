class_name ArcadeExerciseView
extends TriviaExerciseView
## Base de las pruebas de acción: hace aparecer objetos por carriles, los mueve y lleva la cuenta.
## Empieza con el primer toque, para que el niño lea antes la consigna. Un acierto suma uno; un
## error resta uno (mínimo cero) y cuenta para «Ver ayuda». Un objeto que se escapa no penaliza.
## Con pistas o tras pedir ayuda, los que encajan brillan y van más despacio.

const LANES := 3
const CLUE_SPEED := 0.78
## Un fotograma largo (pestaña en segundo plano) no debe hacer saltar los objetos.
const MAX_STEP := 0.1

var _data: ArcadeExerciseData
var _score: int = 0
## Aciertos seguidos, para celebrar una racha.
var _streak: int = 0
var _items: Array[ArcadeItem] = []
var _is_running: bool = false
var _is_interactive: bool = false
var _has_clues: bool = false
var _spawn_wait: float = 0.0
var _last_lane: int = -1
## Orden barajado en que aparecen: el grupo (encaja o no) y los objetos de cada grupo.
var _kind_bag: Array[bool] = []
var _good_bag: Array[int] = []
var _bad_bag: Array[int] = []
var _error_detail: String = ""

@onready var _field: ArcadeField = %Field
@onready var _item_layer: Control = %Items
@onready var _slots: FoundSlots = %FoundSlots
@onready var _progress_label: Label = %ProgressLabel
@onready var _start_label: Control = %StartLabel


func _ready() -> void:
	_field.gui_input.connect(_on_field_gui_input)


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as ArcadeExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	_clear_items()
	_score = 0
	_streak = 0
	_is_running = false
	_has_clues = with_clues
	_spawn_wait = 0.0
	_last_lane = -1
	_kind_bag.clear()
	_good_bag.clear()
	_bad_bag.clear()
	_error_detail = ""
	_start_label.show()
	_refresh_counter()


## La pausa breve tras un error solo afecta a los toques: los objetos siguen su camino.
func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled


func clear_marks() -> void:
	pass


func reveal_help() -> void:
	_has_clues = true
	for item in _items:
		if item.is_good:
			item.state = ArcadeItem.State.GLOWING


func get_error_detail() -> String:
	return _error_detail


func get_score() -> int:
	return _score


func is_running() -> bool:
	return _is_running


func get_items() -> Array[ArcadeItem]:
	return _items


func _process(delta: float) -> void:
	advance(minf(delta, MAX_STEP))


## Un paso del juego. Separado de `_process()` para poder probarlo sin esperar.
func advance(delta: float) -> void:
	if not _is_running:
		return
	_spawn_wait -= delta
	if _spawn_wait <= 0.0:
		_spawn()
		_spawn_wait = _get_spawn_gap() / _data.speed
	for item in _items.duplicate():
		if not _is_running:
			return
		var pace := CLUE_SPEED if _has_clues and item.is_good else 1.0
		_move_item(item, _data.speed * pace * delta, delta)


# --- Lo que cambia en cada prueba ----------------------------------------------

func _get_shape() -> ArcadeItem.Shape:
	return ArcadeItem.Shape.CARD


## Distancia entre un objeto y el siguiente.
func _get_spawn_gap() -> float:
	return 215.0


func _get_start_y(_item: ArcadeItem) -> float:
	return 0.0


func _move_item(_item: ArcadeItem, _distance: float, _delta: float) -> void:
	pass


func _on_pointer(_position: Vector2, _is_press: bool) -> void:
	pass


func _counter_text() -> String:
	return "%d de %d"


# --- Reglas comunes ------------------------------------------------------------

func _on_field_gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	var motion := event as InputEventMouseMotion
	var is_press := button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT
	var is_drag := motion != null and motion.button_mask & MOUSE_BUTTON_MASK_LEFT != 0
	if not is_press and not is_drag:
		return
	if is_press and not _is_running and _is_interactive:
		_is_running = true
		_start_label.hide()
	_on_pointer((event as InputEventMouse).position, is_press)


func _score_good(item: ArcadeItem) -> void:
	var at := item.position + item.size / 2.0
	_remove_item(item)
	_score += 1
	_streak += 1
	_refresh_counter()
	_play_good(at)
	TouchFx.float_text(_field, at, "+1", true)
	if _score >= _data.target_count:
		_is_running = false
		_clear_items()
		answered.emit(true)
	else:
		interacted.emit()


## Efecto de un acierto; cada prueba tiene el suyo.
func _play_good(at: Vector2) -> void:
	JuiceFx.burst(_field, at)


func _score_bad(item: ArcadeItem, message: String) -> void:
	_streak = 0
	var loses_point := _score > 0
	_score = maxi(_score - 1, 0)
	_refresh_counter()
	# Una sola línea: si el panel creciera, el área de juego cambiaría de alto en plena acción.
	_error_detail = "«%s» no encaja%s." % [item.text, ": −1 acierto" if loses_point else ""]
	TouchFx.float_text(_field, item.position + item.size / 2.0, message + (" −1" if loses_point else ""), false)
	answered.emit(false)


func _refresh_counter() -> void:
	_slots.total = _data.target_count
	_slots.found = _score
	_progress_label.text = _counter_text() % [_score, _data.target_count]


func _spawn() -> void:
	if _kind_bag.is_empty():
		# De cada cuatro, dos encajan: nunca hay una espera larga ni un patrón fijo.
		_kind_bag = [true, true, false, false]
		_kind_bag.shuffle()
	var is_good: bool = _kind_bag.pop_back()
	var texts := _data.good_items if is_good else _data.bad_items
	var images := _data.good_images if is_good else _data.bad_images
	var index := _next_index(_good_bag if is_good else _bad_bag, texts)
	var item := ArcadeItem.new(texts[index], is_good, null if images.is_empty() else images[index], _get_shape())
	item.lane = _next_lane()
	if is_good and _has_clues:
		item.state = ArcadeItem.State.GLOWING
	_items.append(item)
	_item_layer.add_child(item)
	item.position = Vector2(lane_center(item.lane) - item.size.x / 2.0, _get_start_y(item))


## Saca el siguiente objeto del grupo; si se puede, uno que no esté ya en pantalla.
func _next_index(bag: Array[int], texts: PackedStringArray) -> int:
	if bag.is_empty():
		for index in texts.size():
			bag.append(index)
		bag.shuffle()
	for position_in_bag in bag.size():
		var index := bag[position_in_bag]
		if not _items.any(func(item: ArcadeItem) -> bool: return item.text == texts[index]):
			bag.remove_at(position_in_bag)
			return index
	return bag.pop_back()


func _next_lane() -> int:
	var lane := randi() % LANES
	if lane == _last_lane:
		lane = (lane + 1 + randi() % (LANES - 1)) % LANES
	_last_lane = lane
	return lane


func lane_center(lane: int) -> float:
	return _field.size.x * (lane + 0.5) / LANES


func _remove_item(item: ArcadeItem) -> void:
	_items.erase(item)
	item.queue_free()


func _clear_items() -> void:
	for item in _items:
		item.queue_free()
	_items.clear()
