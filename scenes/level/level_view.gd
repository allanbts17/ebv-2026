class_name LevelView
extends VBoxContainer
## Vista ampliada de una zona (nivel-1.html y principales.html): cabecera con zona, tema y
## avance de desafíos; la ilustración completa con un medallón por desafío; y un pie con el sello
## de la zona y la acción principal («¡A explorar!», «¡Continuar!» o «¡Ver sello!»).

signal back_requested
signal point_requested(point_index: int)
signal seal_requested
signal audio_settings_requested

const BACK_ICON: Texture2D = preload("res://assets/ui/icons/back.svg")
const PADLOCK_ICON: Texture2D = preload("res://assets/ui/rewards/padlock.png")

var _level: LevelData
var _markers: Array[PointMarker] = []
var _next_point: int = 0
var _sound_enabled: bool = true
var _ambience: ZoneAmbience

@onready var _header: ScreenHeader = %Header
@onready var _board: ImageBoard = %Board
@onready var _seal_button: FooterAction = %SealButton
@onready var _play_button: FooterAction = %PlayButton


func _ready() -> void:
	_header.set_left_action(BACK_ICON, "Volver al mapa")
	_header.left_pressed.connect(back_requested.emit)
	_header.right_pressed.connect(audio_settings_requested.emit)
	ScreenSound.style_progress(_header)
	_seal_button.pressed.connect(seal_requested.emit)
	_play_button.set_look(FooterAction.Look.GOLD)
	_play_button.set_display_title(true)
	_play_button.pressed.connect(_on_play_pressed)
	_board.resized.connect(_layout_ambience)
	set_sound_enabled(_sound_enabled)


func show_level(level: LevelData, progress: ExpeditionProgress) -> void:
	if _level != level:
		_level = level
		_board.texture = level.get_background()
		_rebuild_markers()
		_rebuild_ambience()
	var point_count := level.get_point_count()
	var completed := progress.count_completed_points(level)
	_header.set_texts(level.get_caption(), level.title)
	_header.set_progress("%d de %d desafíos" % [completed, point_count], completed, point_count)
	for point_index in point_count:
		_markers[point_index].show_point(point_index, progress.get_point_state(level, point_index),
				progress.get_point_stars(level, point_index))
	_next_point = progress.get_next_point(level)
	_show_seal(_next_point == -1)
	_show_play_action(progress)


## Entrada de los medallones y, si se acaba de abrir un desafío, su celebración.
func play_entrance(unlocked_point: int = -1) -> void:
	JuiceFx.stagger_in(_markers.map(func(marker: PointMarker) -> Control: return marker.get_medal()), 0.06)
	JuiceFx.add_sheen(_play_button)
	if unlocked_point != -1:
		create_tween().tween_callback(_markers[unlocked_point].play_unlock).set_delay(0.6)


## Debajo de los medallones, para no taparlos.
func _rebuild_ambience() -> void:
	if _ambience != null:
		_ambience.queue_free()
		_ambience = null
	if JuiceFx.reduce_motion:
		return
	_ambience = ZoneAmbience.new(_level.number)
	_board.add_child(_ambience)
	_board.move_child(_ambience, _markers[0].get_index())
	_layout_ambience()


func _layout_ambience() -> void:
	if _ambience != null:
		_ambience.cover(_board.get_shown_rect())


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


func get_seal_button() -> FooterAction:
	return _seal_button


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


func _show_seal(is_available: bool) -> void:
	_seal_button.set_look(FooterAction.Look.GREEN if is_available else FooterAction.Look.NEUTRAL)
	_seal_button.set_icon_texture(_level.seal_icon, null if is_available else PADLOCK_ICON)
	_seal_button.set_texts("Sello de la zona", "Disponible" if is_available else "Bloqueado")


func _show_play_action(progress: ExpeditionProgress) -> void:
	if _next_point == -1:
		_play_button.set_texts("¡Ver sello!", "Zona completada")
		return
	var in_progress := progress.get_point_state(_level, _next_point) == ExpeditionProgress.PointState.IN_PROGRESS
	_play_button.set_texts("¡Continuar!" if in_progress else "¡A explorar!", "Desafío %d" % (_next_point + 1))


func _on_play_pressed() -> void:
	if _next_point == -1:
		seal_requested.emit()
	else:
		point_requested.emit(_next_point)
