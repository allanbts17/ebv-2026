class_name GameFlow
extends Control
## Recorrido del juego: portada → mapa general → vista de nivel → punto, y de vuelta. Es el
## dueño del avance (lo carga al empezar; `PointSession` lo guarda al completar cada ejercicio)
## y de los ajustes. Cada pantalla solo muestra su estado y avisa lo que se tocó; aquí se decide
## adónde ir. Tras cada cambio de pantalla se ignoran los toques un instante (`TapShield`).

enum Screen { TITLE, MAP, LEVEL, POINT }

const TITLE_SCENE: PackedScene = preload("res://scenes/title/title_screen.tscn")
const MAP_SCENE: PackedScene = preload("res://scenes/map/world_map.tscn")
const LEVEL_SCENE: PackedScene = preload("res://scenes/level/level_view.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/point/point_session.tscn")
const COMPASS_IMAGE: Texture2D = preload("res://assets/ui/rewards/compass.png")
const PADLOCK_IMAGE: Texture2D = preload("res://assets/ui/rewards/padlock.png")
const BOOK_IMAGE: Texture2D = preload("res://assets/ui/rewards/book.png")
const CHEST_IMAGE: Texture2D = preload("res://assets/ui/rewards/treasure-chest.png")
const SCROLL_IMAGE: Texture2D = preload("res://assets/ui/rewards/scroll.png")

@export var expedition: ExpeditionData
## Archivos del avance y de los ajustes. Las pruebas los cambian antes de añadir la escena.
@export var progress_path: String = ProgressStore.GAME_PATH
@export var settings_path: String = GameSettings.GAME_PATH

var _progress: ExpeditionProgress
var _store: ProgressStore
var _settings: GameSettings
var _screen: Control
var _screen_kind: Screen = Screen.TITLE
var _level_index: int = -1

@onready var _screen_host: Control = %ScreenHost
@onready var _dialog: InfoDialog = %InfoDialog
@onready var _tap_shield: TapShield = %TapShield


func _ready() -> void:
	if expedition == null or not expedition.is_valid():
		push_error("La expedición de GameFlow no es válida.")
	_store = ProgressStore.new(progress_path)
	_progress = _store.load_progress()
	_settings = GameSettings.load_from(settings_path)
	_settings.apply()
	show_title()


func show_title() -> void:
	var title := TITLE_SCENE.instantiate() as TitleScreen
	_replace_screen(title, Screen.TITLE)
	title.set_sound_enabled(_settings.sound_enabled)
	title.play_requested.connect(show_map)
	title.help_requested.connect(_show_help)
	title.sound_toggled.connect(_toggle_sound)


func show_map() -> void:
	var map := MAP_SCENE.instantiate() as WorldMap
	_replace_screen(map, Screen.MAP)
	map.set_sound_enabled(_settings.sound_enabled)
	map.show_expedition(expedition, _progress)
	map.back_requested.connect(show_title)
	map.level_requested.connect(_on_level_requested)
	map.notebook_requested.connect(_show_notebook)
	map.treasure_requested.connect(_show_treasure)
	map.sound_toggled.connect(_toggle_sound)


## Abre la vista de un nivel desbloqueado.
func show_level(level_index: int) -> void:
	_level_index = level_index
	var view := LEVEL_SCENE.instantiate() as LevelView
	_replace_screen(view, Screen.LEVEL)
	view.set_sound_enabled(_settings.sound_enabled)
	view.show_level(_current_level(), _progress)
	view.back_requested.connect(show_map)
	view.point_requested.connect(_on_point_requested)
	view.clue_requested.connect(_show_clue)
	view.sound_toggled.connect(_toggle_sound)


## Juega un punto desbloqueado del nivel abierto.
func open_point(point_index: int) -> void:
	var session := SESSION_SCENE.instantiate() as PointSession
	_replace_screen(session, Screen.POINT)
	session.point_completed.connect(_on_point_finished.unbind(1))
	session.exit_requested.connect(_on_point_finished)
	session.start(_current_level(), point_index, _progress, _store)


func get_screen() -> Control:
	return _screen


func get_screen_kind() -> Screen:
	return _screen_kind


func get_progress() -> ExpeditionProgress:
	return _progress


func get_settings() -> GameSettings:
	return _settings


func get_dialog() -> InfoDialog:
	return _dialog


func get_tap_shield() -> TapShield:
	return _tap_shield


func _current_level() -> LevelData:
	return expedition.get_level(_level_index)


func _replace_screen(screen: Control, kind: Screen) -> void:
	_dialog.dismiss()
	if _screen != null:
		_screen_host.remove_child(_screen)
		_screen.queue_free()
	_screen = screen
	_screen_kind = kind
	_screen_host.add_child(screen)
	_tap_shield.block_for()


func _on_level_requested(level_index: int) -> void:
	if _progress.is_level_unlocked(expedition, level_index):
		show_level(level_index)
		return
	var previous := expedition.get_level(level_index - 1)
	_dialog.open(expedition.get_level(level_index).title,
			"Completa el nivel %d para desbloquear esta zona." % previous.number, "Volver al mapa", PADLOCK_IMAGE)


func _on_point_requested(point_index: int) -> void:
	if _progress.is_point_unlocked(_current_level(), point_index):
		open_point(point_index)
		return
	_dialog.open("Punto %d" % (point_index + 1),
			"Completa el punto %d para desbloquear este desafío." % point_index, "Volver al nivel", PADLOCK_IMAGE)


## Al terminar o salir de un punto se vuelve a su nivel, con el avance ya guardado.
## PROVISIONAL hasta la fase 5, que muestra antes «¡Punto completado!».
func _on_point_finished() -> void:
	show_level(_level_index)


func _toggle_sound() -> void:
	_settings.sound_enabled = not _settings.sound_enabled
	_settings.apply()
	_settings.save()
	if _screen.has_method(&"set_sound_enabled"):
		_screen.call(&"set_sound_enabled", _settings.sound_enabled)


## PROVISIONAL hasta las pantallas auxiliares (fase 7): el aviso de inicio.html.
func _show_help() -> void:
	_dialog.open("¡Exploradores!",
			"Recorre cinco niveles, resuelve los desafíos y reúne las pistas para encontrar el tesoro.",
			"¡Entendido!", COMPASS_IMAGE)


## PROVISIONAL hasta el cuaderno de la fase 5.
func _show_notebook() -> void:
	var clues := _progress.count_completed_levels(expedition)
	var text := "Aún no tienes pistas. Completa un nivel para descubrir la primera."
	if clues > 0:
		text = "Has reunido %d de las %d pistas." % [clues, expedition.get_level_count()]
	_dialog.open("Mi cuaderno", text, "Volver al mapa", BOOK_IMAGE)


## PROVISIONAL hasta la búsqueda del tesoro de la fase 6.
func _show_treasure() -> void:
	var text := "Reúne las %d pistas para desbloquear el tesoro final." % expedition.get_level_count()
	if _progress.count_completed_levels(expedition) == expedition.get_level_count():
		text = "¡Ya tienes todas las pistas! Pronto podrás buscar el tesoro."
	_dialog.open("Tesoro final", text, "Volver al mapa", CHEST_IMAGE)


## PROVISIONAL hasta la entrega de la pista de la fase 5.
func _show_clue() -> void:
	var level := _current_level()
	var text := "Completa los %d puntos para descubrir la pista de %s." % [level.get_point_count(), level.title]
	if _progress.is_level_completed(level):
		text = "¡Completaste %s! Pronto podrás ver aquí la pista del nivel." % level.title
	_dialog.open("Pista del nivel", text, "Volver al nivel", SCROLL_IMAGE)
