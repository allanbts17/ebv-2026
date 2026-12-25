class_name MemoryExerciseView
extends TriviaExerciseView
## «Memorama»: voltear dos cartas; si son pareja quedan a la vista y, si no, se tapan tras un
## momento. Con pistas, todas se muestran dos segundos al empezar.

const SHOW_SECONDS := 0.9
const PEEK_SECONDS := 2.0
const GAP := 14.0
## Tras tantos intentos sin pareja se ofrece ayuda, aunque ninguno sea un descuido.
const MISSES_BEFORE_HELP := 6

var _data: MemoryExerciseData
var _board: MemoryBoard
var _cards: Array[MemoryCard] = []
var _is_interactive: bool = false
## Mientras se ven dos cartas distintas o el vistazo inicial, no se voltean más.
var _is_showing: bool = false
var _misses: int = 0
var _wait: Tween

@onready var _stage: Control = %Stage
@onready var _progress_label: Label = %ProgressLabel


func _ready() -> void:
	_stage.resized.connect(_layout)


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as MemoryExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	if _wait != null:
		_wait.kill()
	for card in _cards:
		_stage.remove_child(card)
		card.queue_free()
	_cards.clear()
	_board = MemoryBoard.new(_data.get_pair_count())
	for slot in _board.layout.size():
		var card_id := _board.layout[slot]
		var card := MemoryCard.new(slot, _data.get_card_text(card_id), _data.get_card_image(card_id))
		card.pressed.connect(_on_card_pressed.bind(slot))
		_stage.add_child(card)
		_cards.append(card)
	_misses = 0
	_is_showing = false
	_layout()
	_refresh_progress()
	if with_clues:
		_peek()


func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled


func clear_marks() -> void:
	pass


func reveal_help() -> void:
	_close_missed()
	var pair := _board.next_pair()
	for card in _cards:
		HintOutline.mark(card, pair.has(card.slot))


func offers_help() -> bool:
	return _misses >= MISSES_BEFORE_HELP


func get_error_detail() -> String:
	return "Ya habías visto la pareja de esa carta. ¿Dónde estaba?"


func get_help_message() -> String:
	return "Las cartas con contorno azul son pareja. Voltéalas."


func get_intro_message() -> String:
	return "Voltea dos cartas y recuerda dónde está cada una."


func get_board() -> MemoryBoard:
	return _board


func is_showing() -> bool:
	return _is_showing


func _on_card_pressed(slot: int) -> void:
	if not _is_interactive or _is_showing:
		return
	var result := _board.flip(slot)
	if result == MemoryBoard.Flip.IGNORED:
		return
	AudioManager.play_sfx(&"card_flip")
	_cards[slot].turn(true)
	match result:
		MemoryBoard.Flip.FIRST:
			interacted.emit()
		MemoryBoard.Flip.MATCH:
			_show_match(slot)
		MemoryBoard.Flip.MISS, MemoryBoard.Flip.MISTAKE:
			_misses += 1
			_wait_then(SHOW_SECONDS, _close_missed)
			if result == MemoryBoard.Flip.MISTAKE:
				answered.emit(false)
			else:
				interacted.emit()


func _show_match(slot: int) -> void:
	AudioManager.play_sfx(&"pair_match")
	for matched: int in [slot, _board.get_partner(slot)]:
		var card := _cards[matched]
		card.is_matched = true
		HintOutline.mark(card, false)
		card.play_match()
	_refresh_progress()
	if _board.is_complete():
		answered.emit(true)
	else:
		interacted.emit()


func _close_missed() -> void:
	if _board.open_slots.size() < 2:
		return
	if _wait != null:
		_wait.kill()
	for slot in _board.open_slots:
		_cards[slot].turn(false)
	_board.close_open()
	_is_showing = false


func _peek() -> void:
	for card in _cards:
		card.turn(true)
	_wait_then(PEEK_SECONDS, func() -> void:
		for card in _cards:
			card.turn(false)
		_is_showing = false)


func _wait_then(seconds: float, action: Callable) -> void:
	_is_showing = true
	_wait = create_tween()
	_wait.tween_interval(seconds)
	_wait.tween_callback(action)


func _refresh_progress() -> void:
	_progress_label.text = "Parejas: %d de %d" % [_board.matched_pairs(), _board.pair_count]


## Dos filas: 3 × 2 o 4 × 2. Ocho cartas de solo texto van en dos columnas, más anchas para leerlas.
func _layout() -> void:
	if _cards.is_empty():
		return
	var is_text_only := _data.first_images.is_empty() and _data.second_images.is_empty()
	var columns := 2 if is_text_only and _board.pair_count == 4 else _board.pair_count
	var rows := _cards.size() / columns
	var card_size := Vector2((_stage.size.x - GAP * (columns - 1)) / columns, (_stage.size.y - GAP * (rows - 1)) / rows)
	card_size.y = minf(card_size.y, card_size.x * 1.7)
	var top := (_stage.size.y - card_size.y * rows - GAP * (rows - 1)) / 2.0
	for card in _cards:
		card.size = card_size
		card.position = Vector2(card.slot % columns * (card_size.x + GAP), top + card.slot / columns * (card_size.y + GAP))
