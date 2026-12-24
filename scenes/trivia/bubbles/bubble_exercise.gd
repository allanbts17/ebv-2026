class_name BubbleExerciseView
extends ArcadeExerciseView
## «Revienta burbujas»: las burbujas suben despacio y se revientan al tocarlas. Una que no encaja
## queda marcada en coral y sigue subiendo; tocarla otra vez no vuelve a restar.

const SWAY := 14.0

var _time: float = 0.0


func get_intro_message() -> String:
	return "Toca solo las burbujas que encajan. Si una se va, volverá."


func get_help_message() -> String:
	return "Las burbujas doradas encajan. Tócalas para reventarlas."


func advance(delta: float) -> void:
	_time += delta
	super(delta)


func _counter_text() -> String:
	return "Reventadas: %d de %d"


func _get_shape() -> ArcadeItem.Shape:
	return ArcadeItem.Shape.BUBBLE


func _get_spawn_gap() -> float:
	return 150.0


func _get_start_y(_item: ArcadeItem) -> float:
	return _field.size.y


func _move_item(item: ArcadeItem, distance: float, _delta: float) -> void:
	item.position.y -= distance
	item.position.x = lane_center(item.lane) - item.size.x / 2.0 + SWAY * sin(_time * 1.6 + item.lane * 2.0)
	if item.position.y < -item.size.y:
		_remove_item(item)


func _on_pointer(at: Vector2, is_press: bool) -> void:
	if not is_press or not _is_interactive:
		return
	# La última es la que se dibuja encima.
	for index in range(_items.size() - 1, -1, -1):
		var item := _items[index]
		if item.is_touched(at):
			_pop(item)
			return


func _pop(item: ArcadeItem) -> void:
	if item.is_good:
		_score_good(item)
	elif item.state != ArcadeItem.State.WRONG:
		item.state = ArcadeItem.State.WRONG
		TouchFx.shake(item)
		_score_bad(item, "¡Esa no!")
