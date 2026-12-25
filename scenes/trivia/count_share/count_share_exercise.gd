class_name CountShareExerciseView
extends TriviaExerciseView
## «Cuenta y reparte»: cada canasta tiene sus botones «−» y «+», como en el prototipo aprobado.
## «+» toma una ficha de las que quedan y «−» la devuelve. «Listo» (en el pie común) comprueba
## las cantidades. Tras un error, cada canasta dice si le faltan o le sobran fichas, sin decir
## cuántas, y las fichas se quedan donde estaban. La ayuda resalta el siguiente botón: «−» en
## una canasta a la que le sobran o, si no sobra en ninguna, «+» en una a la que le faltan.

const BASKET_SCENE: PackedScene = preload("res://scenes/trivia/count_share/count_basket.tscn")
## Un segundo toque del mismo botón dentro de este tiempo se ignora: un doble toque cuenta una vez.
const PRESS_GUARD_MSEC := 150

var _data: CountShareExerciseData
var _state: CountBaskets
var _baskets: Array[CountBasket] = []
var _last_press_msec: Dictionary[String, int] = {}
var _is_interactive: bool = false
var _is_checked: bool = false
var _is_solved: bool = false
var _hinted_basket: int = CountBaskets.NONE

@onready var _basket_row: HBoxContainer = %Baskets
@onready var _pool_label: Label = %PoolLabel


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as CountShareExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	_remove_baskets()
	_state = CountBaskets.new(_data.get_basket_count(), _data.get_token_count())
	_last_press_msec.clear()
	_is_checked = false
	_is_solved = false
	_hinted_basket = CountBaskets.NONE
	for basket_index in _data.get_basket_count():
		_add_basket(basket_index)
	JuiceFx.stagger_in(_baskets, 0.08)
	_refresh()


func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled
	_refresh()


func clear_marks() -> void:
	_is_checked = false
	_hinted_basket = CountBaskets.NONE
	_refresh()


func reveal_help() -> void:
	_is_checked = false
	_hinted_basket = _find_step_basket()
	set_interactive(true)


func get_intro_message() -> String:
	if _data.get_basket_count() == 1:
		return "Usa «+» y «−» hasta tener las fichas justas y pulsa «Listo»."
	return "Usa «+» y «−» en cada canasta hasta tener las fichas justas y pulsa «Listo»."


func needs_confirmation() -> bool:
	return true


func is_ready_to_confirm() -> bool:
	return _is_interactive and _state.placed_count() > 0


func confirm() -> void:
	if not is_ready_to_confirm():
		return
	_is_interactive = false
	_is_checked = true
	_hinted_basket = CountBaskets.NONE
	_is_solved = _data.is_distribution_correct(_state.get_counts())
	_refresh()
	if _is_solved:
		JuiceFx.wave(_baskets, 0.08, 0.05)
	else:
		for basket_index in _baskets.size():
			if _difference(basket_index) != 0:
				JuiceFx.shake(_baskets[basket_index], 0.02)
	answered.emit(_is_solved)


func get_counts() -> Array[int]:
	return _state.get_counts()


func get_basket(basket_index: int) -> CountBasket:
	return _baskets[basket_index]


func get_error_detail() -> String:
	var lines: PackedStringArray = []
	for basket_index in _data.get_basket_count():
		var difference := _difference(basket_index)
		if difference != 0:
			lines.append("En «%s» %s." % [_data.basket_names[basket_index], _problem_word(difference)])
	return " ".join(lines)


func get_help_message() -> String:
	var basket_index := _find_step_basket()
	if basket_index == CountBaskets.NONE:
		return super()
	var basket_name := _data.basket_names[basket_index]
	if _difference(basket_index) > 0:
		return "En «%s» sobran fichas. Toca «−» y luego pulsa «Listo»." % basket_name
	return "En «%s» faltan fichas. Toca «+» y luego pulsa «Listo»." % basket_name


static func _problem_word(difference: int) -> String:
	return "faltan fichas" if difference < 0 else "sobran fichas"


# --- Construcción --------------------------------------------------------------

func _add_basket(basket_index: int) -> void:
	var basket := BASKET_SCENE.instantiate() as CountBasket
	_basket_row.add_child(basket)
	basket.setup(_data.basket_names[basket_index])
	basket.add_requested.connect(_on_add_requested.bind(basket_index))
	basket.remove_requested.connect(_on_remove_requested.bind(basket_index))
	_baskets.append(basket)


func _remove_baskets() -> void:
	for basket in _baskets:
		_basket_row.remove_child(basket)
		basket.queue_free()
	_baskets.clear()


# --- Interacción ---------------------------------------------------------------

func _on_add_requested(basket_index: int) -> void:
	if not _accepts_press("+%d" % basket_index):
		return
	var slot := _state.first_token_slot()
	if slot != CountBaskets.NONE and _state.take(slot, basket_index):
		_after_change()
		_baskets[basket_index].play_change()
		_fly_token(_pool_label.get_global_rect().get_center(), _baskets[basket_index].get_tokens_center())


func _on_remove_requested(basket_index: int) -> void:
	if _accepts_press("-%d" % basket_index) and _state.give_back(basket_index):
		_after_change()
		_baskets[basket_index].play_change()
		_fly_token(_baskets[basket_index].get_tokens_center(), _pool_label.get_global_rect().get_center())


func _fly_token(from: Vector2, to: Vector2) -> void:
	if JuiceFx.reduce_motion:
		return
	var token := BasketTokens.make_token()
	add_child(token)
	token.global_position = to - token.size / 2.0
	JuiceFx.fly_from(token, from, 0.26, 40.0)
	token.create_tween().tween_callback(token.queue_free).set_delay(0.26)


func _accepts_press(button_key: String) -> bool:
	if not _is_interactive:
		return false
	var now := Time.get_ticks_msec()
	if now - _last_press_msec.get(button_key, -PRESS_GUARD_MSEC) < PRESS_GUARD_MSEC:
		return false
	_last_press_msec[button_key] = now
	return true


## Un cambio quita las marcas de la comprobación anterior y la ayuda ya seguida.
func _after_change() -> void:
	_is_checked = false
	_hinted_basket = CountBaskets.NONE
	_refresh()
	interacted.emit()


func _difference(basket_index: int) -> int:
	return _data.get_difference(basket_index, _state.count_in(basket_index))


## Primero una canasta a la que le sobran fichas; si no hay, una a la que le faltan.
func _find_step_basket() -> int:
	for basket_index in _data.get_basket_count():
		if _difference(basket_index) > 0:
			return basket_index
	for basket_index in _data.get_basket_count():
		if _difference(basket_index) < 0:
			return basket_index
	return CountBaskets.NONE


# --- Representación ------------------------------------------------------------

func _refresh() -> void:
	if _state == null:
		return
	var can_add := _state.first_token_slot() != CountBaskets.NONE
	for basket_index in _baskets.size():
		_show_basket(basket_index, can_add)
	_pool_label.text = _pool_text()


func _show_basket(basket_index: int, can_add: bool) -> void:
	var basket := _baskets[basket_index]
	var count := _state.count_in(basket_index)
	var difference := _difference(basket_index)
	if _is_checked:
		var basket_state := CountBasket.State.CORRECT if difference == 0 else CountBasket.State.WRONG
		var status := "" if difference == 0 else _problem_word(difference)
		basket.show_basket(count, basket_state, _is_interactive, can_add, status)
	elif basket_index == _hinted_basket:
		var is_removing := difference > 0
		var hint := CountBasket.Hint.REMOVE if is_removing else CountBasket.Hint.ADD
		basket.show_basket(count, CountBasket.State.HINTED, _is_interactive, can_add,
				"toca «−»" if is_removing else "toca «+»", hint)
	else:
		basket.show_basket(count, CountBasket.State.NORMAL, _is_interactive, can_add)


func _pool_text() -> String:
	var left := _state.get_tray_size() - _state.placed_count()
	if left == 0:
		return "Ya no quedan fichas"
	if left == 1:
		return "Queda 1 ficha por repartir"
	return "Quedan %d fichas por repartir" % left
