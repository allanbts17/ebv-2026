class_name GameFlow
extends Control
## Recorrido del juego: portada → mapa general → vista de nivel → punto → «¡Punto completado!»,
## y al completar un nivel la entrega de su pista → «¡Nuevo nivel!» o, con todas las pistas,
## «¡Las cinco pistas!». Con ellas, la búsqueda del tesoro → «¡Encontraste el cofre!» → el
## mensaje del cofre → «¡Expedición completada!»; encontrado el tesoro, su mensaje se vuelve a
## ver desde el cuaderno y el mapa. El cuaderno se abre desde el mapa y desde las recompensas. Es el
## dueño del avance (lo carga al empezar; `PointSession` lo guarda al completar cada ejercicio;
## aquí se guardan la entrega de cada pista y el tesoro encontrado) y de los ajustes. Cada pantalla solo muestra su estado y avisa lo que se tocó; aquí se decide
## adónde ir. Tras cada cambio de pantalla se ignoran los toques un instante (`TapShield`).

enum Screen {
	TITLE, MAP, LEVEL, POINT, POINT_DONE, LEVEL_DONE, LEVEL_UNLOCKED, NOTEBOOK, CLUES_READY,
	TREASURE_SEARCH, CHEST, TREASURE_MESSAGE, SUMMARY,
}

const TITLE_SCENE: PackedScene = preload("res://scenes/title/title_screen.tscn")
const MAP_SCENE: PackedScene = preload("res://scenes/map/world_map.tscn")
const LEVEL_SCENE: PackedScene = preload("res://scenes/level/level_view.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/point/point_session.tscn")
const POINT_DONE_SCENE: PackedScene = preload("res://scenes/rewards/point_complete_screen.tscn")
const LEVEL_DONE_SCENE: PackedScene = preload("res://scenes/rewards/level_complete_screen.tscn")
const LEVEL_UNLOCKED_SCENE: PackedScene = preload("res://scenes/rewards/level_unlocked_screen.tscn")
const NOTEBOOK_SCENE: PackedScene = preload("res://scenes/rewards/notebook_screen.tscn")
const CLUES_READY_SCENE: PackedScene = preload("res://scenes/rewards/clues_ready_screen.tscn")
const SEARCH_SCENE: PackedScene = preload("res://scenes/treasure/treasure_search_screen.tscn")
const CHEST_SCENE: PackedScene = preload("res://scenes/treasure/chest_screen.tscn")
const MESSAGE_SCENE: PackedScene = preload("res://scenes/treasure/treasure_message_screen.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/treasure/expedition_summary_screen.tscn")
const COMPASS_IMAGE: Texture2D = preload("res://assets/ui/rewards/compass.png")
const PADLOCK_IMAGE: Texture2D = preload("res://assets/ui/rewards/padlock.png")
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
var _point_index: int = -1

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
	map.notebook_requested.connect(show_notebook)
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
	view.clue_requested.connect(_on_clue_requested)
	view.sound_toggled.connect(_toggle_sound)


## Juega un punto desbloqueado del nivel abierto.
func open_point(point_index: int) -> void:
	_point_index = point_index
	var session := SESSION_SCENE.instantiate() as PointSession
	_replace_screen(session, Screen.POINT)
	session.point_completed.connect(show_point_complete.unbind(1))
	session.exit_requested.connect(show_level.bind(_level_index))
	session.start(_current_level(), point_index, _progress, _store)


## «¡Punto completado!» tras el último ejercicio del punto abierto, también al repetirlo.
func show_point_complete() -> void:
	var level := _current_level()
	var next_step := PointCompleteScreen.NextStep.LEVEL
	if _progress.is_clue_pending(level):
		next_step = PointCompleteScreen.NextStep.CLUE
	elif _progress.get_next_point(level) != -1:
		next_step = PointCompleteScreen.NextStep.NEXT_POINT
	var screen := _open_reward(POINT_DONE_SCENE, Screen.POINT_DONE) as PointCompleteScreen
	screen.show_result(level, _point_index, _progress, next_step)
	screen.back_requested.connect(show_level.bind(_level_index))
	screen.secondary_pressed.connect(show_level.bind(_level_index))
	match next_step:
		PointCompleteScreen.NextStep.CLUE:
			screen.primary_pressed.connect(show_level_complete)
		PointCompleteScreen.NextStep.NEXT_POINT:
			screen.primary_pressed.connect(open_point.bind(_progress.get_next_point(level)))
		PointCompleteScreen.NextStep.LEVEL:
			screen.primary_pressed.connect(show_level.bind(_level_index))


## «¡Nivel completado!»: entrega la pista del nivel abierto y guarda que ya se entregó.
func show_level_complete() -> void:
	if _progress.reveal_clue(_current_level()):
		_store.save(_progress)
	var screen := _open_reward(LEVEL_DONE_SCENE, Screen.LEVEL_DONE) as LevelCompleteScreen
	screen.show_level(expedition, _level_index, _progress)
	screen.back_requested.connect(show_level.bind(_level_index))
	screen.secondary_pressed.connect(show_notebook)
	if _progress.has_all_clues(expedition):
		screen.primary_pressed.connect(show_clues_ready)
	else:
		screen.primary_pressed.connect(show_level_unlocked.bind(_level_index + 1))


## «¡Nuevo nivel!»: anuncia el nivel que se acaba de desbloquear.
func show_level_unlocked(level_index: int) -> void:
	var screen := _open_reward(LEVEL_UNLOCKED_SCENE, Screen.LEVEL_UNLOCKED) as LevelUnlockedScreen
	screen.show_unlocked(expedition, level_index, _progress)
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_notebook)
	screen.primary_pressed.connect(show_level.bind(level_index))


func show_notebook() -> void:
	var screen := _open_reward(NOTEBOOK_SCENE, Screen.NOTEBOOK) as NotebookScreen
	screen.show_notebook(expedition, _progress)
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_map)
	screen.primary_pressed.connect(_start_treasure_search)
	screen.clue_selected.connect(_show_clue_details)


## La búsqueda del tesoro: unir los fragmentos y tocar el lugar del cofre.
func show_treasure_search() -> void:
	var screen := _open_reward(SEARCH_SCENE, Screen.TREASURE_SEARCH) as TreasureSearchScreen
	screen.show_search(expedition)
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_notebook)
	screen.place_hint_requested.connect(_show_place_hint)
	screen.treasure_found.connect(_on_treasure_found)


## «¡Encontraste el cofre!», con el cofre aún cerrado.
func show_chest() -> void:
	var screen := _open_reward(CHEST_SCENE, Screen.CHEST) as ChestScreen
	screen.show_chest(expedition, _progress)
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_map)
	screen.primary_pressed.connect(show_treasure_message)


## El cofre abierto con el mensaje final.
func show_treasure_message() -> void:
	var screen := _open_reward(MESSAGE_SCENE, Screen.TREASURE_MESSAGE) as TreasureMessageScreen
	screen.show_message(expedition.treasure)
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_notebook)
	screen.primary_pressed.connect(show_summary)
	screen.listen_requested.connect(_read_message_aloud)


## «¡Expedición completada!».
func show_summary() -> void:
	var screen := _open_reward(SUMMARY_SCENE, Screen.SUMMARY) as ExpeditionSummaryScreen
	screen.show_summary(expedition, _progress)
	screen.back_requested.connect(show_title)
	screen.secondary_pressed.connect(show_notebook)
	screen.primary_pressed.connect(show_title)


## «¡Las cinco pistas!»: la búsqueda del tesoro queda desbloqueada.
func show_clues_ready() -> void:
	var screen := _open_reward(CLUES_READY_SCENE, Screen.CLUES_READY) as CluesReadyScreen
	screen.show_clues(expedition, _progress)
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_notebook)
	screen.primary_pressed.connect(_start_treasure_search)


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


func _open_reward(scene: PackedScene, kind: Screen) -> RewardScreen:
	var screen := scene.instantiate() as RewardScreen
	_replace_screen(screen, kind)
	screen.set_sound_enabled(_settings.sound_enabled)
	screen.sound_toggled.connect(_toggle_sound)
	return screen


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


## Sin todas las pistas el tesoro explica qué falta; con ellas lleva a la búsqueda o, si ya se
## encontró, al mensaje.
func _show_treasure() -> void:
	if _progress.has_all_clues(expedition):
		_start_treasure_search()
		return
	var missing := expedition.get_level_count() - _progress.count_clues(expedition)
	_dialog.open("Tesoro final",
			"Reúne las %d pistas para desbloquear el tesoro final. Te falta%s %d." % [
				expedition.get_level_count(), "" if missing == 1 else "n", missing],
			"Volver al mapa", CHEST_IMAGE)


## «¡Buscar tesoro!» y «Ver mensaje»: la búsqueda, o el mensaje si el tesoro ya se encontró.
func _start_treasure_search() -> void:
	if not _progress.has_all_clues(expedition):
		return
	if _progress.is_treasure_found():
		show_treasure_message()
	else:
		show_treasure_search()


## Guarda el hallazgo antes de mostrar el cofre: si el juego se cierra, no hay que repetir la búsqueda.
func _on_treasure_found() -> void:
	if _progress.find_treasure(expedition):
		_store.save(_progress)
	show_chest()


func _show_place_hint() -> void:
	var treasure := expedition.treasure
	_dialog.open(treasure.get_place_title(), treasure.place_hint, "Entendido", COMPASS_IMAGE)


## PROVISIONAL como el resto del audio (`PromptNarrator`): sin voz disponible se puede leer.
func _read_message_aloud() -> void:
	var treasure := expedition.treasure
	if not PromptNarrator.speak("%s. %s" % [treasure.message_title, treasure.message_text]):
		_dialog.open("Escuchar mensaje", "El audio no está disponible en este equipo. Puedes leer el mensaje.",
				"Entendido", SCROLL_IMAGE)


## «Pista del nivel» y «¡Ver pista!» de la vista del nivel: sin completar el nivel explica qué
## falta; con la pista sin entregar, la entrega; ya entregada, la muestra.
func _on_clue_requested() -> void:
	var level := _current_level()
	if _progress.is_clue_pending(level):
		show_level_complete()
	elif _progress.has_clue(level):
		_show_clue_details(_level_index)
	else:
		_dialog.open("Pista del nivel",
				"Completa los %d puntos para descubrir la pista de %s." % [level.get_point_count(), level.title],
				"Volver al nivel", SCROLL_IMAGE)


## La pista de un nivel con su fragmento, o cómo conseguirla si aún falta.
func _show_clue_details(level_index: int) -> void:
	var level := expedition.get_level(level_index)
	if not _progress.has_clue(level):
		_dialog.open("Pista bloqueada", "Completa %s para encontrarla." % level.title, "Entendido", PADLOCK_IMAGE)
		return
	var fragment := ClueFragment.new()
	fragment.show_clue(expedition, level_index)
	fragment.custom_minimum_size = Vector2(440, 140)
	fragment.symbol_size = 62.0
	_dialog.open(level.clue_name, "Pista obtenida en %s. Puedes usarla en la búsqueda final." % level.title,
			"Entendido", null, fragment)
