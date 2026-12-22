class_name GameFlow
extends Control
## Recorrido del juego: portada → mapa general → vista de nivel → punto → «¡Punto completado!»,
## y al completar un nivel la entrega de su Sello de Valor → «¡Nuevo nivel!» o, con todos los
## sellos, «¡Los cinco sellos!». Con ellos, la Carta Sellada → su mensaje → «¡Expedición
## completada!»; abierta la carta, su mensaje se vuelve a ver desde el cuaderno y el mapa. El
## cuaderno se abre desde el mapa y desde las recompensas.
## Es el dueño de los ajustes y del avance de la dificultad elegida en la portada: cada una tiene su
## archivo y al cambiar se carga el suyo. `PointSession` lo guarda al completar cada ejercicio;
## aquí se guardan la entrega de cada sello y la carta abierta. Cada pantalla solo muestra su
## estado y avisa lo que se tocó; aquí se decide adónde ir. Tras cada cambio de pantalla se ignoran los toques un instante (`TapShield`).

enum Screen {
	TITLE, MAP, LEVEL, POINT, POINT_DONE, LEVEL_DONE, LEVEL_UNLOCKED, NOTEBOOK, SEALS_READY,
	SEALED_LETTER, LETTER_MESSAGE, SUMMARY,
}

const TITLE_SCENE: PackedScene = preload("res://scenes/title/title_screen.tscn")
const MAP_SCENE: PackedScene = preload("res://scenes/map/world_map.tscn")
const LEVEL_SCENE: PackedScene = preload("res://scenes/level/level_view.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/point/point_session.tscn")
const POINT_DONE_SCENE: PackedScene = preload("res://scenes/rewards/point_complete_screen.tscn")
const LEVEL_DONE_SCENE: PackedScene = preload("res://scenes/rewards/level_complete_screen.tscn")
const LEVEL_UNLOCKED_SCENE: PackedScene = preload("res://scenes/rewards/level_unlocked_screen.tscn")
const NOTEBOOK_SCENE: PackedScene = preload("res://scenes/rewards/notebook_screen.tscn")
const SEALS_READY_SCENE: PackedScene = preload("res://scenes/rewards/seals_ready_screen.tscn")
const LETTER_SCENE: PackedScene = preload("res://scenes/letter/sealed_letter_screen.tscn")
const MESSAGE_SCENE: PackedScene = preload("res://scenes/letter/letter_message_screen.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/letter/expedition_summary_screen.tscn")
const COMPASS_IMAGE: Texture2D = preload("res://assets/ui/rewards/compass.png")
const PADLOCK_IMAGE: Texture2D = preload("res://assets/ui/rewards/padlock.png")
const SCROLL_IMAGE: Texture2D = preload("res://assets/ui/rewards/scroll.png")

@export var expedition: ExpeditionData
## Archivos del avance (uno por dificultad, en lugar del «%s») y de los ajustes. Las pruebas los
## cambian antes de añadir la escena.
@export var progress_path_format: String = ProgressStore.GAME_PATH_FORMAT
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
	_settings = GameSettings.load_from(settings_path)
	_settings.apply()
	_load_progress()
	show_title()


func show_title() -> void:
	var title := TITLE_SCENE.instantiate() as TitleScreen
	_replace_screen(title, Screen.TITLE)
	title.set_sound_enabled(_settings.sound_enabled)
	title.show_difficulty(_settings.difficulty)
	title.difficulty_selected.connect(_on_difficulty_selected)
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
	map.letter_requested.connect(_on_letter_requested)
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
	view.seal_requested.connect(_on_seal_requested)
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
	if _progress.is_seal_pending(level):
		next_step = PointCompleteScreen.NextStep.SEAL
	elif _progress.get_next_point(level) != -1:
		next_step = PointCompleteScreen.NextStep.NEXT_POINT
	var screen := _open_reward(POINT_DONE_SCENE, Screen.POINT_DONE) as PointCompleteScreen
	screen.show_result(level, _point_index, _progress, next_step)
	screen.back_requested.connect(show_level.bind(_level_index))
	screen.secondary_pressed.connect(show_level.bind(_level_index))
	match next_step:
		PointCompleteScreen.NextStep.SEAL:
			screen.primary_pressed.connect(show_level_complete)
		PointCompleteScreen.NextStep.NEXT_POINT:
			screen.primary_pressed.connect(open_point.bind(_progress.get_next_point(level)))
		PointCompleteScreen.NextStep.LEVEL:
			screen.primary_pressed.connect(show_level.bind(_level_index))


## «¡Nivel completado!»: entrega el sello del nivel abierto y guarda que ya se entregó.
func show_level_complete() -> void:
	if _progress.deliver_seal(_current_level()):
		_store.save(_progress)
	var screen := _open_reward(LEVEL_DONE_SCENE, Screen.LEVEL_DONE) as LevelCompleteScreen
	screen.show_level(expedition, _level_index, _progress)
	screen.back_requested.connect(show_level.bind(_level_index))
	screen.secondary_pressed.connect(show_notebook)
	if _progress.has_all_seals(expedition):
		screen.primary_pressed.connect(show_seals_ready)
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
	screen.primary_pressed.connect(_open_letter)
	screen.seal_selected.connect(_show_seal_details)


## La Carta Sellada: colocar cada sello en su frase.
func show_sealed_letter() -> void:
	var screen := _open_reward(LETTER_SCENE, Screen.SEALED_LETTER) as SealedLetterScreen
	screen.show_letter(expedition, _progress.difficulty)
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_notebook)
	screen.letter_unlocked.connect(_on_letter_unlocked)
	screen.letter_opened.connect(_reveal_letter_message)


## La carta desplegada con el mensaje final.
func show_letter_message() -> void:
	var screen := _open_reward(MESSAGE_SCENE, Screen.LETTER_MESSAGE) as LetterMessageScreen
	screen.show_message(expedition, _progress.difficulty)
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


## «¡Los cinco sellos!»: la Carta Sellada se puede abrir.
func show_seals_ready() -> void:
	var screen := _open_reward(SEALS_READY_SCENE, Screen.SEALS_READY) as SealsReadyScreen
	screen.show_seals(expedition, _progress)
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_notebook)
	screen.primary_pressed.connect(_open_letter)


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
			"Recorre cinco niveles, resuelve los desafíos y reúne los cinco sellos para abrir la Carta Sellada.",
			"¡Entendido!", COMPASS_IMAGE)


## Cambia de dificultad: carga su avance, sin tocar el de la otra.
func _on_difficulty_selected(difficulty: StringName) -> void:
	_settings.difficulty = difficulty
	_settings.save()
	_load_progress()


func _load_progress() -> void:
	_store = ProgressStore.for_difficulty(_settings.difficulty, progress_path_format)
	_progress = _store.load_progress()


## Sin todos los sellos la carta explica qué falta; con ellos se abre.
func _on_letter_requested() -> void:
	if _progress.has_all_seals(expedition):
		_open_letter()
		return
	var missing := expedition.get_level_count() - _progress.count_seals(expedition)
	_dialog.open("Carta Sellada",
			"Reúne los %d Sellos de Valor para abrirla. Te falta%s %d." % [
				expedition.get_level_count(), "" if missing == 1 else "n", missing],
			"Volver al mapa", SCROLL_IMAGE)


## «¡Abrir la carta!» y «Ver mensaje»: la carta por resolver, o su mensaje si ya se abrió.
func _open_letter() -> void:
	if not _progress.has_all_seals(expedition):
		return
	if _progress.is_letter_opened():
		show_letter_message()
	else:
		show_sealed_letter()


## Se guarda al encajar el último sello: si el juego se cierra antes de ver el mensaje, no hay que
## volver a colocarlos.
func _on_letter_unlocked() -> void:
	if _progress.open_letter(expedition):
		_store.save(_progress)


func _reveal_letter_message() -> void:
	show_letter_message()
	(_screen as LetterMessageScreen).play_unfold()


## PROVISIONAL como el resto del audio (`PromptNarrator`): sin voz disponible se puede leer.
func _read_message_aloud() -> void:
	var letter := expedition.letter
	if not PromptNarrator.speak("%s. %s" % [letter.message_title, letter.get_message_for(_progress.difficulty)]):
		_dialog.open("Escuchar mensaje", "El audio no está disponible en este equipo. Puedes leer el mensaje.",
				"Entendido", SCROLL_IMAGE)


## «Sello del nivel» y «¡Ver sello!» de la vista del nivel: sin completar el nivel explica qué
## falta; con el sello sin entregar, lo entrega; ya entregado, lo muestra.
func _on_seal_requested() -> void:
	var level := _current_level()
	if _progress.is_seal_pending(level):
		show_level_complete()
	elif _progress.has_seal(level):
		_show_seal_details(_level_index)
	else:
		_dialog.open("Sello del nivel",
				"Completa los %d puntos para ganar el sello de %s." % [level.get_point_count(), level.title],
				"Volver al nivel", PADLOCK_IMAGE)


## El sello de un nivel, o cómo conseguirlo si aún falta.
func _show_seal_details(level_index: int) -> void:
	var level := expedition.get_level(level_index)
	if not _progress.has_seal(level):
		_dialog.open("Sello bloqueado", "Completa %s para ganarlo." % level.title, "Entendido", PADLOCK_IMAGE)
		return
	var badge := SealBadge.new()
	badge.show_seal(level)
	badge.custom_minimum_size = Vector2(170, 170)
	_dialog.open("Sello de %s" % level.seal_name,
			"Lo ganaste en %s. Úsalo para abrir la Carta Sellada." % level.title, "Entendido", null, badge)
