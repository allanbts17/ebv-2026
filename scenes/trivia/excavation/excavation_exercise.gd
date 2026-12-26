class_name ExcavationExerciseView
extends ClueExerciseView
## «Excavación de arena»: un solo terreno cubierto de arena con los objetos mezclados debajo, sin
## recuadros ni nombres. Frotar aparta la arena y nunca es un error. Un objeto desenterrado se
## elige con un toque; el que lo desentierra no cuenta como elección.

const RUB_RADIUS := 52.0
const TAP_MAX_MOVE := 18.0
## Parte de la arena de un objeto que hay que apartar para darlo por desenterrado; el resto cae solo.
const CLEARED_RATIO := 0.62
## Lado de un objeto en fracciones del terreno.
const ITEM_SIZE := Vector2(0.36, 0.43)
## Centro de cada lugar, en fracciones del terreno, según cuántos objetos hay.
const PLACES: Dictionary[int, Array] = {
	2: [Vector2(0.28, 0.33), Vector2(0.7, 0.67)],
	3: [Vector2(0.25, 0.27), Vector2(0.75, 0.42), Vector2(0.37, 0.74)],
	4: [Vector2(0.25, 0.26), Vector2(0.74, 0.29), Vector2(0.27, 0.74), Vector2(0.75, 0.73)],
}
const PLACE_JITTER := 0.02
## Frotar suena como mucho una vez cada tanto.
const BRUSH_MSEC := 140
const MAX_TILT := 0.22

var _data: ExcavationExerciseData
var _items: Array[BuriedItem] = []
## Centro de cada objeto, en fracciones del terreno.
var _centers := PackedVector2Array()
var _last_brush_msec: int = -BRUSH_MSEC
var _is_rubbing: bool = false
var _has_moved: bool = false
var _press_point := Vector2.ZERO
var _last_point := Vector2.ZERO
## Objeto que ya estaba a la vista al empezar el toque; -1 si no había ninguno.
var _pressed_item: int = -1
var _error_detail: String = ""

@onready var _stage: Control = %Stage
@onready var _item_layer: Control = %Items
@onready var _sand: SandField = %Sand
@onready var _mark_layer: Control = %Marks


func _ready() -> void:
	_stage.resized.connect(_layout)
	_stage.gui_input.connect(_on_stage_gui_input)


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as ExcavationExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	for item in _items:
		item.mark.queue_free()
		item.queue_free()
	_items.clear()
	for index in _data.item_names.size():
		var item := BuriedItem.new(_data.item_names[index], _data.item_images[index], _data.has_round_images)
		item.tilt = randf_range(-MAX_TILT, MAX_TILT)
		_item_layer.add_child(item)
		_mark_layer.add_child(item.mark)
		_items.append(item)
	_scatter_items()
	_is_rubbing = false
	_error_detail = ""
	_restart_clue_wait()
	_layout()
	if _stage.size.x > 0.0:
		_sand.cover_all()


func clear_marks() -> void:
	for item in _items:
		if item.mark.kind == OvalMark.Kind.WRONG:
			item.mark.kind = OvalMark.Kind.NONE


func reveal_help() -> void:
	clear_marks()
	_items[_data.correct_index].mark.kind = OvalMark.Kind.HINT


func get_error_detail() -> String:
	return _error_detail


func get_help_message() -> String:
	if _items[_data.correct_index].is_excavated:
		return "El óvalo azul rodea lo que buscas. Tócalo."
	return "Excava dentro del óvalo azul y toca lo que aparezca."


func get_intro_message() -> String:
	return "Frota la arena para desenterrar. Luego toca tu respuesta."


func get_items() -> Array[BuriedItem]:
	return _items


func _show_clue() -> void:
	_items[_data.correct_index].mark.kind = OvalMark.Kind.HINT


# --- Interacción ---------------------------------------------------------------

func _on_stage_gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed and _is_interactive:
			_start_rub(button.position)
		elif not button.pressed and _is_rubbing:
			_is_rubbing = false
			if not _has_moved and _pressed_item != -1 and _is_interactive:
				_choose(_pressed_item)
	elif event is InputEventMouseMotion and _is_rubbing and _is_interactive:
		_continue_rub((event as InputEventMouseMotion).position)


func _start_rub(at: Vector2) -> void:
	_is_rubbing = true
	_has_moved = false
	_press_point = at
	_last_point = at
	_pressed_item = _excavated_item_at(at)
	if _items.any(func(item: BuriedItem) -> bool: return item.mark.kind == OvalMark.Kind.WRONG):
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
	if _sand.rub(at, RUB_RADIUS) == 0:
		return
	TouchFx.burst(_stage, at, TouchFx.DUST, 5)
	if Time.get_ticks_msec() - _last_brush_msec >= BRUSH_MSEC:
		_last_brush_msec = Time.get_ticks_msec()
		AudioManager.play_sfx(&"sand_brush", 0.1)
	for item in _items:
		if not item.is_excavated and _sand.get_cleared_ratio(item.get_rect()) >= CLEARED_RATIO:
			_excavate(item)


func _excavate(item: BuriedItem) -> void:
	item.is_excavated = true
	_sand.clear_area(item.get_rect())
	_restart_clue_wait()
	AudioManager.play_sfx(&"discovery_found")
	JuiceFx.bounce(item, 0.1)
	JuiceFx.ripple(_stage, item.get_rect().get_center(), JuiceFx.GOLD, item.size.x * 0.6, 0.5)
	JuiceFx.burst(_stage, item.get_rect().get_center())
	interacted.emit()


## Si dos zonas táctiles se tocan, responde el objeto de centro más cercano.
func _excavated_item_at(at: Vector2) -> int:
	var nearest := -1
	for index in _items.size():
		var rect := _items[index].get_rect()
		if not _items[index].is_excavated or not rect.has_point(at):
			continue
		if nearest == -1 or at.distance_to(rect.get_center()) < at.distance_to(_items[nearest].get_rect().get_center()):
			nearest = index
	return nearest


func _choose(index: int) -> void:
	_restart_clue_wait()
	var item := _items[index]
	if index == _data.correct_index:
		item.mark.kind = OvalMark.Kind.CORRECT
		TouchFx.bounce(item)
		TouchFx.burst(_stage, item.get_rect().get_center())
		answered.emit(true)
		return
	_error_detail = "«%s» no es lo que buscamos." % item.item_name
	item.mark.kind = OvalMark.Kind.WRONG
	TouchFx.shake(item)
	answered.emit(false)


# --- Composición ---------------------------------------------------------------

## Cada partida entierra los objetos en lugares distintos.
func _scatter_items() -> void:
	var places: Array = PLACES[_items.size()].duplicate()
	places.shuffle()
	var is_mirrored := randf() < 0.5
	_centers.clear()
	for place: Vector2 in places:
		var center := place + Vector2(randf_range(-PLACE_JITTER, PLACE_JITTER), randf_range(-PLACE_JITTER, PLACE_JITTER))
		_centers.append(Vector2(1.0 - center.x, center.y) if is_mirrored else center)


func _layout() -> void:
	if _items.is_empty() or _stage.size.x <= 0.0:
		return
	var limits := _stage.size * ITEM_SIZE
	var side := minf(limits.x, limits.y)
	for index in _items.size():
		_items[index].place(Rect2(_centers[index] * _stage.size - Vector2.ONE * side / 2.0, Vector2.ONE * side))
	if not _sand.is_covered():
		_sand.cover_all()
