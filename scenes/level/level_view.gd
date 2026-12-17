class_name LevelView
extends VBoxContainer
## Vista ampliada de un nivel (nivel-1.html y principales.html): cabecera con nivel, tema y
## avance de puntos; la ilustración completa con un medallón por punto; y un pie con la pista
## del nivel y la acción principal («¡A explorar!», «¡Continuar!» o «¡Ver pista!»).

signal back_requested
signal point_requested(point_index: int)
signal clue_requested
signal sound_toggled

const BACK_ICON: Texture2D = preload("res://assets/ui/icons/back.svg")
const SCROLL_ICON: Texture2D = preload("res://assets/ui/rewards/scroll.png")
const PADLOCK_ICON: Texture2D = preload("res://assets/ui/rewards/padlock.png")

var _level: LevelData
var _markers: Array[PointMarker] = []
var _next_point: int = 0
var _sound_enabled: bool = true

@onready var _header: ScreenHeader = %Header
@onready var _board: ImageBoard = %Board
@onready var _clue_button: FooterAction = %ClueButton
@onready var _play_button: FooterAction = %PlayButton


func _ready() -> void:
	_header.set_left_action(BACK_ICON, "Volver al mapa")
	_header.left_pressed.connect(back_requested.emit)
	_header.right_pressed.connect(sound_toggled.emit)
	ScreenSound.style_progress(_header)
	_clue_button.pressed.connect(clue_requested.emit)
	_play_button.set_look(FooterAction.Look.GOLD)
	_play_button.set_display_title(true)
	_play_button.pressed.connect(_on_play_pressed)
	set_sound_enabled(_sound_enabled)


func show_level(level: LevelData, progress: ExpeditionProgress) -> void:
	if _level != level:
		_level = level
		_board.texture = level.background
		_rebuild_markers()
	var point_count := level.get_point_count()
	var completed := progress.count_completed_points(level)
	_header.set_texts(level.get_caption(), level.title)
	_header.set_progress("%d de %d puntos" % [completed, point_count], completed, point_count)
	for point_index in point_count:
		_markers[point_index].show_point(point_index, progress.get_point_state(level, point_index))
	_next_point = progress.get_next_point(level)
	_show_clue(_next_point == -1)
	_show_play_action(progress)


func set_sound_enabled(is_enabled: bool) -> void:
	_sound_enabled = is_enabled
	if is_node_ready():
		ScreenSound.show_on_header(_header, is_enabled)


func get_level() -> LevelData:
	return _level


func get_marker(point_index: int) -> PointMarker:
	return _markers[point_index]


func get_markers() -> Array[PointMarker]:
	return _markers


func get_board() -> ImageBoard:
	return _board


func get_header() -> ScreenHeader:
	return _header


func get_clue_button() -> FooterAction:
	return _clue_button


func get_play_button() -> FooterAction:
	return _play_button


func _rebuild_markers() -> void:
	for marker in _markers:
		_board.remove_child(marker)
		marker.queue_free()
	_markers.clear()
	for point_index in _level.get_point_count():
		var marker := PointMarker.new()
		_board.place(marker, _level.point_positions[point_index])
		marker.pressed.connect(point_requested.emit.bind(point_index))
		_markers.append(marker)


func _show_clue(is_available: bool) -> void:
	_clue_button.set_look(FooterAction.Look.GREEN if is_available else FooterAction.Look.NEUTRAL)
	_clue_button.set_icon_texture(SCROLL_ICON, null if is_available else PADLOCK_ICON)
	_clue_button.set_texts("Pista del nivel", "Disponible" if is_available else "Bloqueada")


func _show_play_action(progress: ExpeditionProgress) -> void:
	if _next_point == -1:
		_play_button.set_texts("¡Ver pista!", "Nivel completado")
		return
	var in_progress := progress.get_point_state(_level, _next_point) == ExpeditionProgress.PointState.IN_PROGRESS
	_play_button.set_texts("¡Continuar!" if in_progress else "¡A explorar!", "Punto %d" % (_next_point + 1))


func _on_play_pressed() -> void:
	if _next_point == -1:
		clue_requested.emit()
	else:
		point_requested.emit(_next_point)
