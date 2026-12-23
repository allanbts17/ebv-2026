class_name SelectAllExerciseView
extends TriviaExerciseView
## «Elige todas las que encajan»: tocar una tarjeta la marca o la desmarca y «Listo» (en el pie
## común) comprueba la selección. Tras un error, el panel dice cuántas tarjetas faltan o sobran, sin señalar cuáles,
## y la selección se conserva para corregirla. La ayuda resuelve el siguiente paso: señala una
## tarjeta que sobra («Quita esta») o, si no sobra ninguna, una que falta («Elige esta»).

const CARD_SCENE: PackedScene = preload("res://scenes/trivia/choice/choice_card.tscn")
const CARD_HEIGHT := 112.0
const CARD_TEXT_SIZE := 28
## Con alguna opción más larga que esto, todas usan la letra pequeña.
const LONG_TEXT_CHARS := 32
const LONG_TEXT_SIZE := 24
## Un segundo toque sobre la misma tarjeta dentro de este tiempo se ignora: un doble toque no
## debe dejarla como estaba.
const TOGGLE_GUARD_MSEC := 300
const NO_CARD := -1

var _data: SelectAllExerciseData
var _cards: Array[ChoiceCard] = []
var _selected: Array[int] = []
var _last_toggle_msec: Dictionary[int, int] = {}
var _is_interactive: bool = false
var _is_solved: bool = false
var _hinted_card: int = NO_CARD

@onready var _card_grid: GridContainer = %Cards
@onready var _count_label: Label = %CountLabel


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as SelectAllExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	_remove_cards()
	_selected.clear()
	_last_toggle_msec.clear()
	_is_solved = false
	_hinted_card = NO_CARD
	for option_index in _data.options.size():
		_add_card(option_index)
	_refresh()


func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled
	_refresh()


func clear_marks() -> void:
	_hinted_card = NO_CARD
	_refresh()


func reveal_help() -> void:
	_hinted_card = _find_next_step()
	set_interactive(true)


func get_intro_message() -> String:
	return "Marca todas las tarjetas que encajan y pulsa «Listo»."


func needs_confirmation() -> bool:
	return true


func is_ready_to_confirm() -> bool:
	return _is_interactive and not _selected.is_empty()


func confirm() -> void:
	if not is_ready_to_confirm():
		return
	_is_interactive = false
	_is_solved = _data.is_selection_correct(_selected)
	_refresh()
	answered.emit(_is_solved)


func get_selected() -> Array[int]:
	return _selected.duplicate()


func get_error_detail() -> String:
	return describe_problem(_data.count_missing(_selected), _data.count_extra(_selected))


func get_help_message() -> String:
	if _selected.has(_find_next_step()):
		return "Esa tarjeta no encaja. Tócala para quitarla y luego pulsa «Listo»."
	return "Esa tarjeta también encaja. Tócala para elegirla y luego pulsa «Listo»."


## Qué revisar según cuántas tarjetas faltan y cuántas sobran.
static func describe_problem(missing: int, extra: int) -> String:
	var parts: PackedStringArray = []
	if extra > 0:
		parts.append(("Sobra %d tarjeta" if extra == 1 else "Sobran %d tarjetas") % extra)
	if missing > 0:
		parts.append(("falta %d por elegir" if missing == 1 else "faltan %d por elegir") % missing)
	if parts.is_empty():
		return ""
	var sentence := " y ".join(parts) + "."
	return sentence.left(1).to_upper() + sentence.substr(1)


# --- Construcción --------------------------------------------------------------

func _add_card(option_index: int) -> void:
	var card := CARD_SCENE.instantiate() as ChoiceCard
	_card_grid.add_child(card)
	card.setup(_data.options[option_index])
	card.custom_minimum_size.y = CARD_HEIGHT
	card.set_text_size(LONG_TEXT_SIZE if _has_long_text() else CARD_TEXT_SIZE)
	card.fit_height_to_content()
	card.pressed.connect(_on_card_pressed.bind(option_index))
	_cards.append(card)


func _has_long_text() -> bool:
	for option in _data.options:
		if option.length() > LONG_TEXT_CHARS:
			return true
	return false


func _remove_cards() -> void:
	for card in _cards:
		_card_grid.remove_child(card)
		card.queue_free()
	_cards.clear()


# --- Interacción ---------------------------------------------------------------

func _on_card_pressed(option_index: int) -> void:
	if not _is_interactive or _is_toggle_guarded(option_index):
		return
	_last_toggle_msec[option_index] = Time.get_ticks_msec()
	if _selected.has(option_index):
		_selected.erase(option_index)
	else:
		_selected.append(option_index)
	if option_index == _hinted_card:
		_hinted_card = NO_CARD
	_refresh()
	interacted.emit()


func _is_toggle_guarded(option_index: int) -> bool:
	return Time.get_ticks_msec() - _last_toggle_msec.get(option_index, -TOGGLE_GUARD_MSEC) < TOGGLE_GUARD_MSEC


## Primero una tarjeta que sobra; si no hay, una que falta.
func _find_next_step() -> int:
	for option_index in _selected:
		if not _data.is_option_correct(option_index):
			return option_index
	for option_index in _data.correct_indices:
		if not _selected.has(option_index):
			return option_index
	return NO_CARD


# --- Representación ------------------------------------------------------------

func _refresh() -> void:
	for option_index in _cards.size():
		_show_card(option_index)
	_count_label.text = _count_text()


func _show_card(option_index: int) -> void:
	var card := _cards[option_index]
	var is_selected := _selected.has(option_index)
	card.disabled = not _is_interactive
	if _is_solved and is_selected:
		card.set_state(ChoiceCard.State.CORRECT, "Encaja")
	elif option_index == _hinted_card:
		card.set_state(ChoiceCard.State.HINTED, "Quita esta" if is_selected else "Elige esta")
	elif is_selected:
		card.set_state(ChoiceCard.State.SELECTED)
	else:
		card.set_state(ChoiceCard.State.NORMAL)


func _count_text() -> String:
	if _data.announce_count:
		return "Elegidas: %d de %d" % [_selected.size(), _data.get_correct_count()]
	return "Elegidas: %d" % _selected.size()
