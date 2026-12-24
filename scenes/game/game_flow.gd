class_name GameFlow
extends Control
## Recorrido del juego: portada → mapa general → vista de nivel → punto → «¡Punto completado!»,
## y al completar un nivel la entrega de su Sello de Valor → «¡Nuevo nivel!» o, con todos los
## sellos, «¡Los cinco sellos!». Con ellos, la Carta Sellada → su mensaje → «¡Expedición
## completada!»; abierta la carta, su mensaje se vuelve a ver desde el cuaderno y el mapa. El
## cuaderno se abre desde el mapa y desde las recompensas.
## Es el dueño de los ajustes y del avance de la dificultad elegida en «Opciones»: cada una tiene su
## archivo y al cambiar se carga el suyo. `PointSession` lo guarda al completar cada ejercicio;
## aquí se guardan la entrega de cada sello y la carta abierta. Cada pantalla solo muestra su
## estado y avisa lo que se tocó; aquí se decide adónde ir. La pausa y sus ajustes de audio van encima
## del punto, que conserva el ejercicio como estaba. Las escenas de Emma y Lucca aparecen una vez
## encima de su pantalla (`_play_dialogue`). Tras cada cambio de pantalla se ignoran los toques un instante (`TapShield`).

enum Screen {
	TITLE, MAP, LEVEL, POINT, POINT_DONE, LEVEL_DONE, LEVEL_UNLOCKED, NOTEBOOK, SEALS_READY,
	SEALED_LETTER, LETTER_MESSAGE, SUMMARY, HELP, OPTIONS,
	LABS, LAB,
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
const HELP_SCENE: PackedScene = preload("res://scenes/auxiliary/help_screen.tscn")
const OPTIONS_SCENE: PackedScene = preload("res://scenes/auxiliary/options_screen.tscn")
const LABS_SCENE: PackedScene = preload("res://scenes/debug/labs_screen.tscn")
const DEBUG_SKIP_SCENE: PackedScene = preload("res://scenes/debug/skip_button.tscn")
const PADLOCK_IMAGE: Texture2D = preload("res://assets/ui/rewards/padlock.png")
const SCROLL_IMAGE: Texture2D = preload("res://assets/ui/rewards/scroll.png")

@export var expedition: ExpeditionData
## Archivos del avance (uno por dificultad, en lugar del «%s») y de los ajustes. Las pruebas los
## cambian antes de añadir la escena.
@export var progress_path_format: String = ProgressStore.GAME_PATH_FORMAT
@export var settings_path: String = GameSettings.GAME_PATH

var _expedition_valid: bool = false
var _progress: ExpeditionProgress
var _store: ProgressStore
var _settings: GameSettings
var _screen: Control
var _screen_kind: Screen = Screen.TITLE
## «Ajustes de audio» sobre el punto en pausa, o nulo.
var _audio_settings: OptionsScreen
var _level_index: int = -1
var _point_index: int = -1

@onready var _screen_host: Control = %ScreenHost
@onready var _dialogue: DialogueOverlay = %DialogueOverlay
@onready var _dialog: InfoDialog = %InfoDialog
@onready var _tap_shield: TapShield = %TapShield


func _ready() -> void:
	_expedition_valid = expedition != null and expedition.is_valid()
	if not _expedition_valid:
		push_warning("La expedición de GameFlow no es válida.")
	_dialog.closed.connect(_tap_shield.block_for)
	_dialogue.dialogue_finished.connect(_on_dialogue_finished)
	_settings = GameSettings.load_from(settings_path)
	_settings.apply()
	_load_progress()
	show_title()
	if not _expedition_valid:
		_show_content_error()


func _show_content_error() -> void:
	_dialog.open("Expedición no disponible", "No se pudieron cargar los ejercicios. Avisa a un adulto. Tu avance se conserva.", "Entendido")


func show_title() -> void:
	var title := TITLE_SCENE.instantiate() as TitleScreen
	_replace_screen(title, Screen.TITLE)
	title.set_sound_enabled(_settings.sound_enabled)
	title.play_requested.connect(show_map)
	title.help_requested.connect(show_help)
	title.options_requested.connect(show_options)
	title.sound_toggled.connect(_toggle_sound)


## «Cómo jugar».
func show_help() -> void:
	if not _expedition_valid:
		_show_content_error()
		return
	var screen := _open_reward(HELP_SCENE, Screen.HELP) as HelpScreen
	screen.show_steps(expedition.map_background)
	screen.back_requested.connect(show_title)
	screen.primary_pressed.connect(show_map)


## «Opciones» desde la portada: dificultad y audio.
func show_options() -> void:
	var screen := _open_reward(OPTIONS_SCENE, Screen.OPTIONS) as OptionsScreen
	screen.show_options(_settings, true)
	screen.difficulty_selected.connect(_on_difficulty_selected)
	screen.voice_toggled.connect(_toggle_voice.bind(screen))
	screen.debug_toggled.connect(_toggle_debug.bind(screen))
	screen.secondary_pressed.connect(show_labs)
	screen.back_requested.connect(show_title)
	screen.primary_pressed.connect(show_title)


## «Laboratorios», desde «Opciones» con el modo debug activado.
func show_labs() -> void:
	var screen := _open_reward(LABS_SCENE, Screen.LABS) as LabsScreen
	screen.show_labs()
	screen.lab_requested.connect(_open_lab)
	screen.back_requested.connect(show_options)
	screen.primary_pressed.connect(show_options)


func show_map() -> void:
	if not _expedition_valid:
		_show_content_error()
		return
	var map := MAP_SCENE.instantiate() as WorldMap
	_replace_screen(map, Screen.MAP)
	map.set_sound_enabled(_settings.sound_enabled)
	map.show_expedition(expedition, _progress)
	map.back_requested.connect(show_title)
	map.level_requested.connect(_on_level_requested)
	map.notebook_requested.connect(show_notebook)
	map.letter_requested.connect(_on_letter_requested)
	map.sound_toggled.connect(_toggle_sound)
	_play_dialogue(DialogueCatalog.INTRO)


## Abre la vista de un nivel desbloqueado.
func show_level(level_index: int) -> void:
	if not _expedition_valid:
		_show_content_error()
		return
	_level_index = level_index
	var view := LEVEL_SCENE.instantiate() as LevelView
	_replace_screen(view, Screen.LEVEL)
	view.set_sound_enabled(_settings.sound_enabled)
	view.show_level(_current_level(), _progress)
	view.back_requested.connect(show_map)
	view.point_requested.connect(_on_point_requested)
	view.seal_requested.connect(_on_seal_requested)
	view.sound_toggled.connect(_toggle_sound)
	# Un avance anterior a los diálogos puede tener el nivel ya completado: no se presenta de nuevo.
	if not _progress.is_level_completed(_current_level()):
		_play_dialogue(DialogueCatalog.level_start_id(_current_level()))


## Juega un punto desbloqueado del nivel abierto.
func open_point(point_index: int) -> void:
	if not _expedition_valid:
		_show_content_error()
		return
	_point_index = point_index
	var session := SESSION_SCENE.instantiate() as PointSession
	_replace_screen(session, Screen.POINT)
	session.pause_enabled = true
	session.save_dialog = _dialog
	session.pause_requested.connect(_show_pause)
	session.point_completed.connect(show_point_complete.unbind(1))
	session.exit_requested.connect(show_level.bind(_level_index))
	session.start(_current_level(), point_index, _progress, _store)
	if ExpeditionProgress.unlock_all:
		session.add_child(DEBUG_SKIP_SCENE.instantiate())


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
	var candidate := _progress.snapshot()
	if candidate.deliver_seal(_current_level()) and not _store.commit(_progress, candidate):
		ProgressSaveDialog.open(_dialog, show_level_complete, "Volver")
		return
	var screen := _open_reward(LEVEL_DONE_SCENE, Screen.LEVEL_DONE) as LevelCompleteScreen
	screen.show_level(expedition, _level_index, _progress)
	screen.back_requested.connect(show_level.bind(_level_index))
	screen.secondary_pressed.connect(show_notebook)
	if _progress.has_all_seals(expedition):
		screen.primary_pressed.connect(show_seals_ready)
	else:
		screen.primary_pressed.connect(show_level_unlocked.bind(_level_index + 1))
	_play_dialogue(DialogueCatalog.level_end_id(_current_level()))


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
	_play_dialogue(DialogueCatalog.FINALE)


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


## La ventana de los diálogos de Emma y Lucca.
func get_dialogue() -> DialogueOverlay:
	return _dialogue


func get_dialog() -> InfoDialog:
	return _dialog


## «Ajustes de audio» abiertos desde la pausa, o nulo.
func get_audio_settings() -> OptionsScreen:
	return _audio_settings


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
	_dialogue.stop()
	_close_audio_settings()
	PromptNarrator.stop()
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
	var level := _current_level()
	match _progress.get_point_state(level, point_index):
		ExpeditionProgress.PointState.LOCKED:
			var next_point := _progress.get_next_point(level)
			var is_in_progress := _progress.get_point_state(level, next_point) == ExpeditionProgress.PointState.IN_PROGRESS
			PointDialogs.open_locked(_dialog, point_index, next_point, is_in_progress, open_point.bind(next_point))
		ExpeditionProgress.PointState.COMPLETED:
			PointDialogs.open_replay(_dialog, point_index, open_point.bind(point_index))
		_:
			open_point(point_index)


# --- Diálogos -------------------------------------------------------------------

## Muestra una escena sobre la pantalla actual si existe y aún no se ha visto.
func _play_dialogue(id: StringName) -> void:
	if expedition.dialogues == null or _progress.has_seen_dialogue(id):
		return
	var sequence := expedition.dialogues.get_sequence(id)
	if sequence == null:
		return
	_dialogue.default_style = expedition.dialogues.default_style
	_dialogue.voice_enabled = _settings.voice_enabled and _settings.sound_enabled
	_dialogue.play(sequence)


## Terminada o saltada, no vuelve a salir. Si no se puede guardar no se interrumpe al niño: vale para
## esta partida y, como mucho, reaparece al volver a abrir el juego.
func _on_dialogue_finished(sequence_id: StringName, _was_skipped: bool) -> void:
	_tap_shield.block_for()
	var candidate := _progress.snapshot()
	if candidate.mark_dialogue_seen(sequence_id) and not _store.commit(_progress, candidate):
		_progress.mark_dialogue_seen(sequence_id)


# --- Pausa ----------------------------------------------------------------------

func _show_pause() -> void:
	# No sustituir un aviso modal activo (por ejemplo, un guardado fallido).
	if _dialog.is_open():
		return
	PromptNarrator.stop()
	PointDialogs.open_pause(_dialog, _screen as PointSession, Callable(), _open_audio_settings, _confirm_exit)


func _confirm_exit() -> void:
	var session := _screen as PointSession
	PointDialogs.open_exit(_dialog, session.is_replay(), Callable(), session.leave)


## Encima del punto, sin cerrarlo: al volver sigue la misma pausa y el mismo ejercicio.
func _open_audio_settings() -> void:
	_audio_settings = OPTIONS_SCENE.instantiate() as OptionsScreen
	_screen_host.add_child(_audio_settings)
	_audio_settings.show_options(_settings, false)
	_audio_settings.set_sound_enabled(_settings.sound_enabled)
	_audio_settings.sound_toggled.connect(_toggle_sound)
	_audio_settings.voice_toggled.connect(_toggle_voice.bind(_audio_settings))
	_audio_settings.back_requested.connect(_return_to_pause)
	_audio_settings.primary_pressed.connect(_return_to_pause)


func _return_to_pause() -> void:
	_close_audio_settings()
	(_screen as PointSession).get_round().refresh_voice()
	_tap_shield.block_for()
	_show_pause()


func _close_audio_settings() -> void:
	if _audio_settings != null:
		_screen_host.remove_child(_audio_settings)
		_audio_settings.queue_free()
		_audio_settings = null


# --- Ajustes --------------------------------------------------------------------


func _toggle_sound() -> void:
	_settings.sound_enabled = not _settings.sound_enabled
	_settings.apply()
	_settings.save()
	if _audio_settings != null:
		_audio_settings.set_sound_enabled(_settings.sound_enabled)
	if _screen.has_method(&"set_sound_enabled"):
		_screen.call(&"set_sound_enabled", _settings.sound_enabled)


func _toggle_voice(screen: OptionsScreen) -> void:
	_settings.voice_enabled = not _settings.voice_enabled
	_settings.apply()
	_settings.save()
	screen.set_voice_enabled(_settings.voice_enabled)


## El modo debug tiene su propio avance, para no mezclarlo con el del niño. Al activarlo se pueden ver
## otra vez todos los diálogos.
func _toggle_debug(screen: OptionsScreen) -> void:
	_settings.debug_enabled = not _settings.debug_enabled
	_settings.apply()
	_settings.save()
	_load_progress()
	if _settings.debug_enabled and _progress != null and not _progress.get_seen_dialogues().is_empty():
		_progress.clear_seen_dialogues()
		_store.save(_progress)
	screen.set_debug_enabled(_settings.debug_enabled)


## Cambia de dificultad: carga su avance, sin tocar el de la otra.
func _on_difficulty_selected(difficulty: StringName) -> void:
	_settings.difficulty = difficulty
	_settings.save()
	_load_progress()


## Cada laboratorio ofrece `can_exit` y la señal `exit_requested` para volver al juego.
func _open_lab(scene_path: String) -> void:
	var lab := (load(scene_path) as PackedScene).instantiate() as Control
	lab.set(&"can_exit", true)
	lab.connect(&"exit_requested", show_labs)
	_replace_screen(lab, Screen.LAB)


func _load_progress() -> void:
	if not _expedition_valid:
		return
	var path_format := progress_path_format
	# Fuera del modo debug se descarta lo que no sigue el orden; en él se juega en cualquier orden.
	var levels_to_check: Array[LevelData] = expedition.levels
	if ExpeditionProgress.unlock_all:
		path_format = path_format.replace("user://", "user://debug_")
		levels_to_check = []
	_store = ProgressStore.for_difficulty(_settings.difficulty, path_format)
	_progress = _store.load_progress(levels_to_check)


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
	var candidate := _progress.snapshot()
	if candidate.open_letter(expedition) and not _store.commit(_progress, candidate):
		ProgressSaveDialog.open(_dialog, _retry_letter_save, "Volver al mapa", show_map,
				"Si vuelves al mapa, tendrás que colocar los sellos de nuevo.")


func _retry_letter_save() -> void:
	if _screen_kind != Screen.SEALED_LETTER:
		return
	_on_letter_unlocked()
	if _progress.is_letter_opened():
		_reveal_letter_message()


func _reveal_letter_message() -> void:
	if _screen_kind != Screen.SEALED_LETTER or not _progress.is_letter_opened():
		return
	show_letter_message()
	(_screen as LetterMessageScreen).play_unfold()


## PROVISIONAL como el resto del audio (`PromptNarrator`): sin voz disponible se puede leer.
func _read_message_aloud() -> void:
	if not _settings.voice_enabled:
		_dialog.open("Escuchar mensaje", "La lectura en voz alta está desactivada. Puedes activarla en «Opciones», desde el inicio.",
				"Entendido", SCROLL_IMAGE)
		return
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
