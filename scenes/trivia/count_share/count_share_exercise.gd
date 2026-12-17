class_name CountShareExerciseView
extends TriviaExerciseView
## «Cuenta y reparte»: tocar una ficha de la bandeja la pone en la canasta elegida y tocar una
## ficha de una canasta la devuelve. Con varias canastas, se toca primero la canasta para
## elegirla. «Listo» comprueba las cantidades. Tras un error, cada canasta dice si le faltan o
## le sobran fichas, sin decir cuántas, y las fichas se quedan donde estaban. La ayuda resuelve
## el siguiente paso: señala una ficha que sobra («quita») o, si no sobra ninguna, una ficha de
## la bandeja para la canasta a la que le falta («toca»).

const BASKET_SCENE: PackedScene = preload("res://scenes/trivia/count_share/count_basket.tscn")

enum Step { NONE, ADD, REMOVE }

var _data: CountShareExerciseData
var _state: CountBaskets
var _baskets: Array[CountBasket] = []
var _tray_tokens: Array[CountToken] = []
var _active_basket: int = CountBaskets.NONE
var _is_interactive: bool = false
var _is_checked: bool = false
var _hint_step: Step = Step.NONE
var _hinted_basket: int = CountBaskets.NONE

@onready var _basket_row: HBoxContainer = %Baskets
@onready var _tray_label: Label = %TrayLabel
@onready var _tray: HFlowContainer = %Tray
@onready var _ready_button: Button = %ReadyButton


func _ready() -> void:
	_ready_button.pressed.connect(_on_ready_pressed)


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as CountShareExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	_remove_nodes()
	_state = CountBaskets.new(_data.get_basket_count(), _data.get_token_count())
	_active_basket = 0 if _data.get_basket_count() == 1 else CountBaskets.NONE
	_is_checked = false
	_clear_hint()
	for basket_index in _data.get_basket_count():
		_add_basket(basket_index)
	for slot in _state.get_tray_size():
		_add_tray_token(slot)
	_refresh()


func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled
	_refresh()


func clear_marks() -> void:
	_is_checked = false
	_clear_hint()
	_refresh()


func reveal_help() -> void:
	_is_checked = false
	_hinted_basket = _find_step_basket()
	_hint_step = _step_for(_hinted_basket)
	if _hint_step == Step.ADD:
		_active_basket = _hinted_basket
	set_interactive(true)


func get_counts() -> Array[int]:
	return _state.get_counts()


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
	if _step_for(basket_index) == Step.REMOVE:
		return "En «%s» sobran fichas. Toca la ficha marcada para devolverla y luego pulsa «Listo»." % basket_name
	return "En «%s» faltan fichas. Toca la ficha marcada para añadirla y luego pulsa «Listo»." % basket_name


static func _problem_word(difference: int) -> String:
	return "faltan fichas" if difference < 0 else "sobran fichas"


# --- Construcción --------------------------------------------------------------

func _add_basket(basket_index: int) -> void:
	var basket := BASKET_SCENE.instantiate() as CountBasket
	_basket_row.add_child(basket)
	basket.setup(_data.basket_names[basket_index])
	basket.chosen.connect(_on_basket_chosen.bind(basket_index))
	basket.token_pressed.connect(_on_basket_token_pressed.bind(basket_index))
	_baskets.append(basket)


func _add_tray_token(slot: int) -> void:
	var token := CountToken.new()
	_tray.add_child(token)
	token.pressed.connect(_on_tray_token_pressed.bind(slot))
	_tray_tokens.append(token)


func _remove_nodes() -> void:
	for node: Control in _baskets + _tray_tokens:
		node.get_parent().remove_child(node)
		node.queue_free()
	_baskets.clear()
	_tray_tokens.clear()


# --- Interacción ---------------------------------------------------------------

func _on_basket_chosen(basket_index: int) -> void:
	if not _is_interactive:
		return
	_active_basket = basket_index
	_refresh()


func _on_tray_token_pressed(slot: int) -> void:
	if not _is_interactive or _active_basket == CountBaskets.NONE or not _state.take(slot, _active_basket):
		return
	if _hint_step == Step.ADD and _hinted_basket == _active_basket:
		_clear_hint()
	_refresh()


func _on_basket_token_pressed(basket_index: int) -> void:
	if not _is_interactive or not _state.give_back(basket_index):
		return
	_active_basket = basket_index
	if _hint_step == Step.REMOVE and _hinted_basket == basket_index:
		_clear_hint()
	_refresh()


func _on_ready_pressed() -> void:
	if not _is_interactive or _state.placed_count() == 0:
		return
	_is_interactive = false
	_is_checked = true
	_clear_hint()
	_refresh()
	answered.emit(_data.is_distribution_correct(_state.get_counts()))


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


func _step_for(basket_index: int) -> Step:
	if basket_index == CountBaskets.NONE:
		return Step.NONE
	return Step.REMOVE if _difference(basket_index) > 0 else Step.ADD


func _clear_hint() -> void:
	_hint_step = Step.NONE
	_hinted_basket = CountBaskets.NONE


# --- Representación ------------------------------------------------------------

func _refresh() -> void:
	for basket_index in _baskets.size():
		_show_basket(basket_index)
	var hinted_slot := _state.first_token_slot() if _hint_step == Step.ADD else CountBaskets.NONE
	for slot in _tray_tokens.size():
		_show_tray_token(slot, slot == hinted_slot)
	_tray_label.text = _tray_text()
	_ready_button.disabled = not _is_interactive or _state.placed_count() == 0


func _show_basket(basket_index: int) -> void:
	var basket := _baskets[basket_index]
	var count := _state.count_in(basket_index)
	var difference := _difference(basket_index)
	if _is_checked:
		var basket_state := CountBasket.State.CORRECT if difference == 0 else CountBasket.State.WRONG
		var status := "" if difference == 0 else _problem_word(difference)
		basket.show_basket(count, basket_state, _is_interactive, status)
	elif basket_index == _hinted_basket:
		var is_removing := _hint_step == Step.REMOVE
		basket.show_basket(count, CountBasket.State.HINTED, _is_interactive, "quita una" if is_removing else "", is_removing)
	elif basket_index == _active_basket and _data.get_basket_count() > 1:
		basket.show_basket(count, CountBasket.State.ACTIVE, _is_interactive)
	else:
		basket.show_basket(count, CountBasket.State.NORMAL, _is_interactive)


func _show_tray_token(slot: int, is_hinted: bool) -> void:
	var token := _tray_tokens[slot]
	var has_token := _state.has_token_at(slot)
	token.disabled = not _is_interactive or not has_token or _active_basket == CountBaskets.NONE
	if not has_token:
		token.show_state(CountToken.State.HOLE)
	elif is_hinted:
		token.show_state(CountToken.State.HINTED, "toca")
	else:
		token.show_state(CountToken.State.NORMAL)


func _tray_text() -> String:
	if _active_basket == CountBaskets.NONE:
		return "Toca una canasta para elegirla"
	return "Fichas: toca una para ponerla en «%s»" % _data.basket_names[_active_basket]
