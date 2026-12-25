class_name WorldMap
extends VBoxContainer
## Mapa general (mapa.html): cabecera con el avance de zonas, el mapa original completo con un
## botón por zona que alterna de lado del camino, y un pie con el cuaderno, los puntos y la Carta Sellada.
## Solo muestra el estado y avisa lo que se tocó; las reglas viven en `ExpeditionProgress`.

signal back_requested
signal level_requested(level_index: int)
signal notebook_requested
signal score_requested
signal letter_requested
signal audio_settings_requested

const BOOK_ICON: Texture2D = preload("res://assets/ui/rewards/book.png")
const STAR_ICON: Texture2D = preload("res://assets/ui/rewards/star-pickup.png")
const SCROLL_ICON: Texture2D = preload("res://assets/ui/rewards/scroll.png")
const BACK_ICON: Texture2D = preload("res://assets/ui/icons/back.svg")
## Los botones van del 36 % al 97,6 % del ancho o, del otro lado, del 2,4 % al 64 %.
const MARKER_INNER_EDGE := 0.36
const MARKER_WIDTH := 0.616
## «Campamento», al pie del mapa.
const CAMP_ANCHOR := Vector2(0.5, 0.989)

var _expedition: ExpeditionData
var _markers: Array[LevelMarker] = []
var _sound_enabled: bool = true

@onready var _header: ScreenHeader = %Header
@onready var _board: ImageBoard = %Board
@onready var _camp: Control = %Camp
@onready var _notebook_button: FooterAction = %NotebookButton
@onready var _score_button: FooterAction = %ScoreButton
@onready var _letter_button: FooterAction = %LetterButton


func _ready() -> void:
	_header.set_left_action(BACK_ICON, "Volver al inicio")
	_header.left_pressed.connect(back_requested.emit)
	_header.right_pressed.connect(audio_settings_requested.emit)
	ScreenSound.style_progress(_header)
	_notebook_button.set_look(FooterAction.Look.BLUE)
	_notebook_button.set_icon_texture(BOOK_ICON)
	_notebook_button.pressed.connect(notebook_requested.emit)
	_score_button.set_look(FooterAction.Look.BLUE)
	_score_button.set_icon_texture(STAR_ICON)
	_score_button.pressed.connect(score_requested.emit)
	for button: FooterAction in [_notebook_button, _score_button, _letter_button]:
		button.set_compact()
	_letter_button.set_icon_texture(SCROLL_ICON)
	_letter_button.pressed.connect(letter_requested.emit)
	_board.place(_camp, CAMP_ANCHOR, Vector2(0.5, 1.0))
	set_sound_enabled(_sound_enabled)


func show_expedition(expedition: ExpeditionData, progress: ExpeditionProgress) -> void:
	_expedition = expedition
	_board.texture = expedition.map_background
	_rebuild_markers()
	var level_count := expedition.get_level_count()
	var completed := progress.count_completed_levels(expedition)
	_header.set_texts(Difficulty.get_caption(progress.difficulty).to_upper(), "Mapa de la aventura")
	_header.set_progress("%d de %d zonas" % [completed, level_count], completed, level_count)
	for level_index in level_count:
		_markers[level_index].show_level(expedition.get_level(level_index), progress.get_level_state(expedition, level_index))
	var seals := progress.count_seals(expedition)
	_notebook_button.set_texts("Mi cuaderno", "%d de %d sellos" % [seals, level_count])
	_score_button.set_texts("Mis puntos", "%d puntos" % progress.get_total_score(expedition))
	var letter_ready := progress.has_all_seals(expedition)
	_letter_button.set_look(FooterAction.Look.GOLD if letter_ready else FooterAction.Look.NEUTRAL)
	var detail := "Bloqueada"
	if progress.is_letter_opened():
		detail = "Abierta"
	elif letter_ready:
		detail = "Disponible"
	_letter_button.set_texts("Carta Sellada", detail)


## Entrada de los medallones y, si se acaba de abrir una zona, su celebración.
func play_entrance(unlocked_level: int = -1) -> void:
	JuiceFx.stagger_in(_markers.map(func(marker: LevelMarker) -> Control: return marker.get_medal()), 0.06)
	if _letter_button.look == FooterAction.Look.GOLD:
		JuiceFx.add_sheen(_letter_button)
	if unlocked_level != -1:
		create_tween().tween_callback(_markers[unlocked_level].play_unlock).set_delay(0.6)


func set_sound_enabled(is_enabled: bool) -> void:
	_sound_enabled = is_enabled
	if is_node_ready():
		ScreenSound.show_on_header(_header, is_enabled)


func get_marker(level_index: int) -> LevelMarker:
	return _markers[level_index]


func get_markers() -> Array[LevelMarker]:
	return _markers


func get_board() -> ImageBoard:
	return _board


func get_header() -> ScreenHeader:
	return _header


func get_notebook_button() -> FooterAction:
	return _notebook_button


func get_score_button() -> FooterAction:
	return _score_button


func get_letter_button() -> FooterAction:
	return _letter_button


func _rebuild_markers() -> void:
	for marker in _markers:
		_board.remove_child(marker)
		marker.queue_free()
	_markers.clear()
	for level_index in _expedition.get_level_count():
		var height := _expedition.map_heights[level_index]
		# La zona 1 tiene su zona a la izquierda del camino, así que su botón va a la derecha.
		var on_right := level_index % 2 == 0
		var marker := LevelMarker.new(on_right)
		if on_right:
			_board.place(marker, Vector2(MARKER_INNER_EDGE, height), Vector2(0.0, 0.5), MARKER_WIDTH)
		else:
			_board.place(marker, Vector2(1.0 - MARKER_INNER_EDGE, height), Vector2(1.0, 0.5), MARKER_WIDTH)
		marker.pressed.connect(level_requested.emit.bind(level_index))
		_markers.append(marker)
	# «Campamento» queda debajo de los botones.
	_board.move_child(_camp, 0)
