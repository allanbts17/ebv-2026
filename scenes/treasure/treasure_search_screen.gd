class_name TreasureSearchScreen
extends RewardScreen
## «Búsqueda del tesoro» (recompensas.html, armar el mapa y localizar el tesoro; GDD, «Búsqueda
## final»). Primero el niño une los fragmentos: toca una pieza de la bandeja y luego su espacio
## en el mapa, y puede recolocarla. «Listo» se activa con todas las piezas puestas; si alguna no
## encaja, marca el primer espacio equivocado. Con el mapa unido aparecen los lugares que se
## pueden tocar: el correcto avisa `treasure_found` una sola vez; los demás dicen «¡Casi!».
## Pie: «Cuaderno» y «Listo», que pasa a «Ver pista» (`place_hint_requested`) con el mapa unido.
## La búsqueda no se guarda a medias: al volver empieza de nuevo.

signal treasure_found
signal place_hint_requested

enum Stage { ASSEMBLE, LOCATE, FOUND }

## Tras un cambio de etapa o un toque se ignora un segundo toque del mismo control durante este
## tiempo: un doble toque no levanta la pieza que acaba de ponerse ni abre la pista sin querer.
const PRESS_GUARD_MSEC := 350
const PROMPT_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const PUZZLE_MIN_HEIGHT := 380.0

var _expedition: ExpeditionData
var _treasure: TreasureData
var _puzzle: MapPuzzle
var _stage: Stage = Stage.ASSEMBLE
var _wrong_slot: int = MapPuzzle.EMPTY
var _notice: String = ""
var _board: MapPuzzleBoard
var _prompt: Label
var _tray: HBoxContainer
var _pieces: Array[PuzzlePiece] = []
var _status_panel: RewardPanel
var _last_press_target: Object
var _last_press_msec: int = -PRESS_GUARD_MSEC
var _primary_guard_until_msec: int = 0


func show_search(expedition: ExpeditionData) -> void:
	_expedition = expedition
	_treasure = expedition.treasure
	_puzzle = MapPuzzle.for_expedition(expedition)
	_set_heading("Expedición final", "Búsqueda del tesoro", "Volver al mapa")
	_content.alignment = BoxContainer.ALIGNMENT_BEGIN
	_content.add_theme_constant_override(&"separation", 16)

	_prompt = Label.new()
	_prompt.name = "Prompt"
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prompt.add_theme_font_override(&"font", PROMPT_FONT)
	_prompt.add_theme_font_size_override(&"font_size", 29)
	_prompt.add_theme_color_override(&"font_color", UiPalette.INK)
	_content.add_child(_prompt)

	var frame := AspectRatioContainer.new()
	frame.name = "PuzzleFrame"
	var map_size := expedition.map_background.get_size()
	frame.ratio = map_size.x / map_size.y
	frame.custom_minimum_size.y = PUZZLE_MIN_HEIGHT
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_board = MapPuzzleBoard.new()
	_board.name = "Board"
	_board.setup(expedition)
	_board.slot_pressed.connect(_on_slot_pressed)
	_board.spot_pressed.connect(_on_spot_pressed)
	frame.add_child(_board)
	_content.add_child(frame)

	_tray = HBoxContainer.new()
	_tray.name = "Tray"
	_tray.add_theme_constant_override(&"separation", 10)
	for piece in _treasure.tray_order:
		var piece_button := PuzzlePiece.new()
		piece_button.pressed.connect(_on_piece_pressed.bind(piece))
		_tray.add_child(piece_button)
		_pieces.append(piece_button)
	_content.add_child(_tray)

	_status_panel = _add_panel(RewardPanel.Look.PAPER, "", "")
	_status_panel.name = "Status"
	_status_panel.set_centered(true)
	primary_pressed.connect(_on_primary_pressed)
	_refresh()


func get_stage() -> Stage:
	return _stage


func get_puzzle() -> MapPuzzle:
	return _puzzle


func get_board() -> MapPuzzleBoard:
	return _board


func get_prompt() -> String:
	return _prompt.text


func get_status_panel() -> RewardPanel:
	return _status_panel


func get_wrong_slot() -> int:
	return _wrong_slot


## El botón de la bandeja con el fragmento del nivel.
func get_piece_button(piece: int) -> PuzzlePiece:
	for piece_button in _pieces:
		if piece_button.piece == piece:
			return piece_button
	return null


func get_pieces() -> Array[PuzzlePiece]:
	return _pieces


func _on_piece_pressed(piece: int) -> void:
	if _stage != Stage.ASSEMBLE or _is_repeated_press(get_piece_button(piece)):
		return
	_puzzle.select_piece(piece)
	_clear_marks()
	_refresh()


func _on_slot_pressed(slot_index: int) -> void:
	if _stage != Stage.ASSEMBLE or _is_repeated_press(_board.get_slots()[slot_index]):
		return
	if _puzzle.touch_slot(slot_index):
		_clear_marks()
		_refresh()


func _on_primary_pressed() -> void:
	if Time.get_ticks_msec() < _primary_guard_until_msec:
		return
	match _stage:
		Stage.ASSEMBLE:
			_check_puzzle()
		Stage.LOCATE:
			place_hint_requested.emit()


func _check_puzzle() -> void:
	if not _puzzle.is_full():
		return
	_wrong_slot = _puzzle.find_wrong_slot()
	if _wrong_slot == MapPuzzle.EMPTY:
		_stage = Stage.LOCATE
		_notice = "¡El camino está completo! Busca %s." % _treasure.place_name
		_board.show_spots(_treasure)
	else:
		_notice = "Todavía hay piezas fuera de lugar. Revisa el espacio marcado."
	_primary_guard_until_msec = Time.get_ticks_msec() + PRESS_GUARD_MSEC
	_refresh()


func _on_spot_pressed(spot_index: int) -> void:
	if _stage != Stage.LOCATE:
		return
	if spot_index != _treasure.treasure_spot:
		_notice = _treasure.near_miss_text
		_refresh()
		return
	_stage = Stage.FOUND
	treasure_found.emit()


func _clear_marks() -> void:
	_wrong_slot = MapPuzzle.EMPTY
	_notice = ""


## Un segundo toque del mismo control muy seguido se ignora.
func _is_repeated_press(target: Object) -> bool:
	var now := Time.get_ticks_msec()
	var is_repeated := target == _last_press_target and now - _last_press_msec < PRESS_GUARD_MSEC
	_last_press_target = target
	_last_press_msec = now
	return is_repeated


func _refresh() -> void:
	var is_assembled := _stage != Stage.ASSEMBLE
	var placed := _puzzle.count_placed()
	var total := _puzzle.get_slot_count()
	_header.set_progress("%d de %d fragmentos" % [placed, total], placed, total)
	_board.show_puzzle(_puzzle, _wrong_slot, is_assembled)
	for tray_index in _pieces.size():
		var piece := _treasure.tray_order[tray_index]
		_pieces[tray_index].show_piece(_expedition, piece, _puzzle.get_selected_piece() == piece, _puzzle.is_piece_placed(piece))
	_tray.visible = not is_assembled
	if is_assembled:
		_prompt.text = "¡Mapa unido! Busca %s." % _treasure.place_name
	else:
		_prompt.text = "Toca una pieza y después su lugar en el mapa."
	_status_panel.set_texts("", _status_text())
	_status_panel.set_look(RewardPanel.Look.GREEN if is_assembled else RewardPanel.Look.PAPER)
	if is_assembled:
		_set_actions("Cuaderno", "Ver pista")
	else:
		_set_actions("Cuaderno", "Listo", _puzzle.is_full())


func _status_text() -> String:
	if not _notice.is_empty():
		return _notice
	if _stage != Stage.ASSEMBLE:
		return "La pista indica %s. Toca ese lugar." % _treasure.place_name
	if _puzzle.get_selected_piece() != MapPuzzle.EMPTY:
		return "Fragmento elegido. Ahora toca un espacio del mapa."
	return "Arma el camino desde las dunas hasta el campamento."
