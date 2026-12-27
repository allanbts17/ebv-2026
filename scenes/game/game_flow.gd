class_name GameFlow
extends Control
## Recorrido del juego: (la primera vez, configuración inicial →) portada → mapa general → vista de zona → desafío → «¡Desafío completado!»,
## y al completar una zona la entrega de su Sello de Valor → «¡Nueva zona!» o, con todos los
## sellos, «¡Los cinco sellos!». Con ellos, la Carta Sellada → su mensaje → «¡Expedición
## completada!»; abierta la carta, su mensaje se vuelve a ver desde el cuaderno y el mapa. El
## cuaderno se abre desde el mapa y desde las recompensas.
## GameProfile gestiona los ajustes y el avance separado por dificultad y modo debug.
## PointSession confirma cada reto; GameProfile confirma los sellos y la carta. Cada pantalla solo muestra su
## estado y avisa lo que se tocó; aquí se decide adónde ir. La pausa y sus ajustes de audio van encima
## del desafío, que conserva el reto como estaba. Las escenas de Sofía y Mateo aparecen una vez
## encima de su pantalla (`_play_dialogue`) y se repiten desde «Diálogos», en la portada. Tras cada cambio de pantalla se ignoran los toques un instante (`TapShield`).

enum Screen {
	TITLE, MAP, LEVEL, POINT, POINT_DONE, LEVEL_DONE, LEVEL_UNLOCKED, NOTEBOOK, SEALS_READY,
	SEALED_LETTER, LETTER_MESSAGE, SUMMARY, HELP, OPTIONS, SCORE,
	LABS, LAB, SETUP, DIALOGUES,
}

## Las pantallas se cargan la primera vez que se abren (`_instantiate`): el juego arranca solo con la portada.
const TITLE_SCENE := "res://scenes/title/title_screen.tscn"
const MAP_SCENE := "res://scenes/map/world_map.tscn"
const LEVEL_SCENE := "res://scenes/level/level_view.tscn"
const SESSION_SCENE := "res://scenes/point/point_session.tscn"
const POINT_DONE_SCENE := "res://scenes/rewards/point_complete_screen.tscn"
const LEVEL_DONE_SCENE := "res://scenes/rewards/level_complete_screen.tscn"
const LEVEL_UNLOCKED_SCENE := "res://scenes/rewards/level_unlocked_screen.tscn"
const NOTEBOOK_SCENE := "res://scenes/rewards/notebook_screen.tscn"
const SEALS_READY_SCENE := "res://scenes/rewards/seals_ready_screen.tscn"
const LETTER_SCENE := "res://scenes/letter/sealed_letter_screen.tscn"
const MESSAGE_SCENE := "res://scenes/letter/letter_message_screen.tscn"
const SUMMARY_SCENE := "res://scenes/letter/expedition_summary_screen.tscn"
const HELP_SCENE := "res://scenes/auxiliary/help_screen.tscn"
const OPTIONS_SCENE := "res://scenes/auxiliary/options_screen.tscn"
const DIALOGUES_SCENE := "res://scenes/auxiliary/dialogues_screen.tscn"
const SCORE_SCENE := "res://scenes/score/score_screen.tscn"
const LABS_SCENE := "res://scenes/debug/labs_screen.tscn"
const DEBUG_SKIP_SCENE := "res://scenes/debug/skip_button.tscn"
## Música de cada pantalla; las que no aparecen conservan la que suena.
## Las zonas (`LEVEL` y `POINT`) pueden definir su propia música en `LevelData.music_id`.
const MUSIC: Dictionary[Screen, StringName] = {
	Screen.SETUP: &"bgm_title", Screen.TITLE: &"bgm_title", Screen.MAP: &"bgm_map",
	Screen.LEVEL: &"bgm_explore", Screen.POINT: &"bgm_explore",
	Screen.SEALS_READY: &"bgm_finale", Screen.SEALED_LETTER: &"bgm_finale",
	Screen.LETTER_MESSAGE: &"bgm_finale", Screen.SUMMARY: &"bgm_finale",
}
const VEIL_SECONDS := 0.22
const VEIL_ALPHA := 0.85
const PADLOCK_IMAGE: Texture2D = preload("res://assets/ui/rewards/padlock.png")
const SCROLL_IMAGE: Texture2D = preload("res://assets/ui/rewards/scroll.png")

@export var expedition: ExpeditionData
## Archivos del avance (uno por dificultad, en lugar del «%s») y de los ajustes. Las pruebas los
## cambian antes de añadir la escena.
@export var progress_path_format: String = ProgressStore.GAME_PATH_FORMAT
@export var settings_path: String = GameSettings.GAME_PATH

var _expedition_valid: bool = false
var _scenes: Dictionary[String, PackedScene] = {}
var _profile: GameProfile
var _screen: Control
var _screen_kind: Screen = Screen.TITLE
var _point_pause := PointPause.new()
var _veil_tween: Tween
## Zonas abiertas y siguiente desafío de cada zona la última vez que se vieron, para celebrar lo que
## se acaba de desbloquear. Se olvida al cambiar de avance.
var _seen_open_levels: int = -1
var _seen_next_points: Dictionary[int, int] = {}
var _level_index: int = -1
var _point_index: int = -1
## El último desafío abierto, cuyos retos siguen en memoria.
var _loaded_point: PointData

@onready var _screen_host: Control = %ScreenHost
@onready var _column: Panel = %Column
@onready var _veil: ColorRect = %TransitionVeil
@onready var _paper_style: StyleBox = _column.get_theme_stylebox(&"panel")
@onready var _dialogue: DialogueOverlay = %DialogueOverlay
@onready var _dialog: InfoDialog = %InfoDialog
@onready var _audio_modal: AudioSettingsModal = %AudioSettingsModal
@onready var _tap_shield: TapShield = %TapShield


func _ready() -> void:
	_expedition_valid = expedition != null and expedition.is_valid()
	if not _expedition_valid:
		push_warning("La expedición de GameFlow no es válida.")
	_dialog.closed.connect(_tap_shield.block_for)
	_audio_modal.sound_toggled.connect(_on_modal_sound_toggled)
	_audio_modal.music_toggled.connect(_on_modal_music_toggled)
	_audio_modal.voice_toggled.connect(_on_modal_voice_toggled)
	_audio_modal.closed.connect(_on_audio_modal_closed)
	_dialogue.dialogue_finished.connect(_on_dialogue_finished)
	var levels: Array[LevelData] = []
	if _expedition_valid:
		levels = expedition.levels
	_profile = GameProfile.new(settings_path, progress_path_format, levels)
	_point_pause.setup(_profile, _dialog, _tap_shield, _screen_host)
	_point_pause.shown_screen_changed.connect(%Letterbox.show_screen)
	add_child(_point_pause)
	if _expedition_valid and not _profile.settings.setup_done:
		show_setup()
	else:
		show_title()
	if not _expedition_valid:
		_show_content_error()


func _show_content_error() -> void:
	_dialog.open("Expedición no disponible", "No se pudieron cargar los retos. Avisa a un adulto. Tu avance se conserva.", "Entendido")


func show_title() -> void:
	var title := _instantiate(TITLE_SCENE) as TitleScreen
	_replace_screen(title, Screen.TITLE)
	title.set_sound_enabled(_profile.settings.is_any_audio_enabled())
	title.play_requested.connect(show_map)
	title.help_requested.connect(show_help)
	title.options_requested.connect(show_options)
	title.dialogues_requested.connect(show_dialogues)
	title.set_dialogues_available(_expedition_valid and expedition.dialogues != null)
	title.audio_settings_requested.connect(_open_audio_modal)


## Configuración inicial, solo la primera vez que se abre el juego. Cada ajuste se guarda al tocarlo;
## si se cierra sin pulsar «¡Listo!», vuelve a salir.
func show_setup() -> void:
	var screen := _open_reward(OPTIONS_SCENE, Screen.SETUP) as OptionsScreen
	screen.show_setup(_profile.settings)
	_connect_settings(screen)
	screen.primary_pressed.connect(_finish_setup)


func _finish_setup() -> void:
	_profile.finish_setup()
	show_title()


## «Cómo jugar».
func show_help() -> void:
	if not _expedition_valid:
		_show_content_error()
		return
	var screen := _open_reward(HELP_SCENE, Screen.HELP) as HelpScreen
	screen.show_steps(expedition.map_background, expedition.dialogues != null)
	screen.back_requested.connect(show_title)
	screen.primary_pressed.connect(show_map)


## «Diálogos» desde la portada: repetir las escenas de Sofía y Mateo.
func show_dialogues() -> void:
	if not _expedition_valid or expedition.dialogues == null:
		return
	var screen := _open_reward(DIALOGUES_SCENE, Screen.DIALOGUES) as DialoguesScreen
	screen.show_dialogues(expedition, _profile.get_unlocked_dialogues(expedition), _profile.settings.voice_enabled)
	screen.dialogue_selected.connect(_replay_dialogue)
	screen.locked_selected.connect(_explain_locked_dialogue)
	screen.back_requested.connect(show_title)
	screen.primary_pressed.connect(show_title)


## «Opciones» desde la portada: dificultad y audio.
func show_options() -> void:
	var screen := _open_reward(OPTIONS_SCENE, Screen.OPTIONS) as OptionsScreen
	screen.show_options(_profile.settings, true)
	_connect_settings(screen)
	screen.reset_requested.connect(_ask_reset)
	screen.debug_toggled.connect(_toggle_debug.bind(screen))
	screen.secondary_pressed.connect(show_labs)
	screen.back_requested.connect(show_title)
	screen.primary_pressed.connect(show_title)


func _connect_settings(screen: OptionsScreen) -> void:
	screen.difficulty_selected.connect(_on_difficulty_selected)
	screen.sound_toggled.connect(_toggle_sound.bind(screen))
	screen.music_toggled.connect(_toggle_music.bind(screen))
	screen.voice_toggled.connect(_toggle_voice.bind(screen))
	screen.timer_toggled.connect(_toggle_timer.bind(screen))
	screen.reduce_motion_toggled.connect(_toggle_reduce_motion.bind(screen))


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
	var map := _instantiate(MAP_SCENE) as WorldMap
	_replace_screen(map, Screen.MAP)
	map.set_sound_enabled(_profile.settings.is_any_audio_enabled())
	map.show_expedition(expedition, _profile.progress)
	map.back_requested.connect(show_title)
	map.level_requested.connect(_on_level_requested)
	map.notebook_requested.connect(show_notebook)
	map.score_requested.connect(show_score)
	map.letter_requested.connect(_on_letter_requested)
	map.audio_settings_requested.connect(_open_audio_modal)
	_play_dialogue(DialogueCatalog.INTRO)
	map.play_entrance(_take_unlocked_level())


## Abre la vista de una zona desbloqueada.
func show_level(level_index: int) -> void:
	if not _expedition_valid:
		_show_content_error()
		return
	_level_index = level_index
	var view := _instantiate(LEVEL_SCENE) as LevelView
	_replace_screen(view, Screen.LEVEL)
	view.set_sound_enabled(_profile.settings.is_any_audio_enabled())
	view.show_level(_current_level(), _profile.progress)
	view.back_requested.connect(show_map)
	view.point_requested.connect(_on_point_requested)
	view.seal_requested.connect(_on_seal_requested)
	view.audio_settings_requested.connect(_open_audio_modal)
	# Un avance anterior a los diálogos puede tener la zona ya completada: no se presenta de nuevo.
	if not _profile.progress.is_level_completed(_current_level()):
		_play_dialogue(DialogueCatalog.level_start_id(_current_level()))
	view.play_entrance(_take_unlocked_point())


## Juega un desafío desbloqueado de la zona abierta.
func open_point(point_index: int) -> void:
	if not _expedition_valid:
		_show_content_error()
		return
	var point := _current_level().get_point_for(point_index, _profile.progress.difficulty)
	if _loaded_point != null and _loaded_point != point:
		_loaded_point.release()
	_loaded_point = point
	if not point.prepare():
		push_warning("El desafío %d de la zona «%s» no es válido." % [point_index + 1, _current_level().title])
		_show_content_error()
		return
	_point_index = point_index
	var session := _instantiate(SESSION_SCENE) as PointSession
	_replace_screen(session, Screen.POINT)
	session.timer_enabled = _profile.settings.timer_enabled
	session.enable_audio_action(_profile.settings.is_any_audio_enabled())
	session.audio_settings_requested.connect(_open_audio_modal)
	_point_pause.watch(session)
	session.point_completed.connect(_on_point_completed.unbind(1))
	session.exit_requested.connect(show_level.bind(_level_index))
	session.start(_current_level(), point_index, _profile.progress, _profile.store)
	if ExpeditionProgress.unlock_all:
		session.add_child(_instantiate(DEBUG_SKIP_SCENE))


## «¡Desafío completado!» tras el último reto del desafío abierto, también al repetirlo.
## Sin `result` no muestra el puntaje.
func show_point_complete(result: PointResult = null) -> void:
	var level := _current_level()
	var next_step := PointCompleteScreen.NextStep.LEVEL
	if _profile.progress.is_seal_pending(level):
		next_step = PointCompleteScreen.NextStep.SEAL
	var screen := _open_reward(POINT_DONE_SCENE, Screen.POINT_DONE) as PointCompleteScreen
	screen.show_result(level, _point_index, _profile.progress, next_step, result)
	_celebrate(screen)
	screen.back_requested.connect(show_level.bind(_level_index))
	screen.secondary_pressed.connect(show_level.bind(_level_index))
	if next_step == PointCompleteScreen.NextStep.SEAL:
		screen.primary_pressed.connect(show_level_complete)
	else:
		screen.primary_pressed.connect(show_level.bind(_level_index))


## «¡Zona completada!»: entrega el sello de la zona abierta y guarda que ya se entregó.
func show_level_complete() -> void:
	if not _profile.deliver_seal(_current_level()):
		ProgressSaveDialog.open(_dialog, show_level_complete, "Volver")
		return
	var screen := _open_reward(LEVEL_DONE_SCENE, Screen.LEVEL_DONE) as LevelCompleteScreen
	screen.show_level(expedition, _level_index, _profile.progress)
	screen.back_requested.connect(show_level.bind(_level_index))
	screen.secondary_pressed.connect(show_notebook)
	if _profile.progress.has_all_seals(expedition):
		screen.primary_pressed.connect(show_seals_ready)
	else:
		screen.primary_pressed.connect(show_level_unlocked.bind(_level_index + 1))
	_play_dialogue(DialogueCatalog.level_end_id(_current_level()))
	if _dialogue.is_open():
		screen.hold_stamp()
	_celebrate(screen)


## «¡Nueva zona!»: anuncia la zona que se acaba de desbloquear.
func show_level_unlocked(level_index: int) -> void:
	var screen := _open_reward(LEVEL_UNLOCKED_SCENE, Screen.LEVEL_UNLOCKED) as LevelUnlockedScreen
	screen.show_unlocked(expedition, level_index, _profile.progress)
	_celebrate(screen)
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_notebook)
	screen.primary_pressed.connect(show_level.bind(level_index))


func show_notebook() -> void:
	var screen := _open_reward(NOTEBOOK_SCENE, Screen.NOTEBOOK) as NotebookScreen
	screen.show_notebook(expedition, _profile.progress)
	AudioManager.play_sfx(&"page_turn")
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_map)
	screen.primary_pressed.connect(_open_letter)
	screen.seal_selected.connect(_show_seal_details)


## «Mis puntos», desde el mapa.
func show_score() -> void:
	var screen := _open_reward(SCORE_SCENE, Screen.SCORE) as ScoreScreen
	screen.show_score(expedition, _profile.progress)
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_notebook)
	screen.primary_pressed.connect(show_map)


## La Carta Sellada: colocar cada sello en su frase.
func show_sealed_letter() -> void:
	var screen := _open_reward(LETTER_SCENE, Screen.SEALED_LETTER) as SealedLetterScreen
	screen.show_letter(expedition, Difficulty.shows_guides(_profile.progress.difficulty))
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_notebook)
	screen.letter_unlocked.connect(_on_letter_unlocked)
	screen.letter_opened.connect(_reveal_letter_message)


## La carta desplegada con el mensaje final.
func show_letter_message() -> void:
	var screen := _open_reward(MESSAGE_SCENE, Screen.LETTER_MESSAGE) as LetterMessageScreen
	screen.show_message(expedition)
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_notebook)
	screen.primary_pressed.connect(show_summary)
	screen.listen_requested.connect(_read_message_aloud)


## «¡Expedición completada!».
func show_summary() -> void:
	var screen := _open_reward(SUMMARY_SCENE, Screen.SUMMARY) as ExpeditionSummaryScreen
	screen.show_summary(expedition, _profile.progress)
	screen.back_requested.connect(show_title)
	screen.secondary_pressed.connect(show_notebook)
	screen.primary_pressed.connect(show_title)
	_play_dialogue(DialogueCatalog.FINALE)
	_celebrate(screen)


## «¡Los cinco sellos!»: la Carta Sellada se puede abrir.
func show_seals_ready() -> void:
	var screen := _open_reward(SEALS_READY_SCENE, Screen.SEALS_READY) as SealsReadyScreen
	screen.show_seals(expedition, _profile.progress)
	_celebrate(screen)
	screen.back_requested.connect(show_map)
	screen.secondary_pressed.connect(show_notebook)
	screen.primary_pressed.connect(_open_letter)


func get_screen() -> Control:
	return _screen


func get_screen_kind() -> Screen:
	return _screen_kind


func get_progress() -> ExpeditionProgress:
	return _profile.progress


func get_settings() -> GameSettings:
	return _profile.settings


## La ventana de los diálogos de Sofía y Mateo.
func get_dialogue() -> DialogueOverlay:
	return _dialogue


func get_dialog() -> InfoDialog:
	return _dialog


## «Ajustes de audio» abiertos desde la pausa, o nulo.
func get_audio_settings() -> OptionsScreen:
	return _point_pause.get_audio_settings()


## Modal rápido de «Ajustes de audio», abierto desde el botón de bocina.
func get_audio_modal() -> AudioSettingsModal:
	return _audio_modal


func get_tap_shield() -> TapShield:
	return _tap_shield


func _current_level() -> LevelData:
	return expedition.get_level(_level_index)


## Una pantalla nueva. Su escena queda en memoria para la próxima vez.
func _instantiate(path: String) -> Node:
	if not _scenes.has(path):
		_scenes[path] = load(path) as PackedScene
	return _scenes[path].instantiate()


func _open_reward(path: String, kind: Screen) -> RewardScreen:
	var screen := _instantiate(path) as RewardScreen
	_replace_screen(screen, kind)
	screen.set_sound_enabled(_profile.settings.is_any_audio_enabled())
	screen.audio_settings_requested.connect(_open_audio_modal)
	return screen


## Con Sofía y Mateo en pantalla no se vería: la celebración espera a que terminen de hablar.
func _celebrate(screen: RewardScreen) -> void:
	if _dialogue.is_open():
		_dialogue.dialogue_finished.connect(screen.play_celebration.unbind(2), CONNECT_ONE_SHOT)
	else:
		screen.play_celebration()


## La zona abierta desde la última vez que se vio el mapa, o -1.
func _take_unlocked_level() -> int:
	var open_levels := 0
	while open_levels < expedition.get_level_count() and _profile.progress.is_level_unlocked(expedition, open_levels):
		open_levels += 1
	var is_new := _seen_open_levels != -1 and open_levels > _seen_open_levels
	_seen_open_levels = open_levels
	return open_levels - 1 if is_new else -1


## El desafío abierto desde la última vez que se vio la zona, o -1.
func _take_unlocked_point() -> int:
	var next_point := _profile.progress.get_next_point(_current_level())
	var before: int = _seen_next_points.get(_level_index, next_point)
	_seen_next_points[_level_index] = next_point
	return next_point if next_point > before else -1


func _forget_seen() -> void:
	_seen_open_levels = -1
	_seen_next_points.clear()


func _replace_screen(screen: Control, kind: Screen) -> void:
	_dialog.dismiss()
	_audio_modal.dismiss()
	_dialogue.stop()
	_point_pause.close_audio_settings()
	PromptNarrator.stop()
	if _screen != null:
		_play_veil()
		_screen_host.remove_child(_screen)
		_screen.queue_free()
	_screen = screen
	_screen_kind = kind
	_screen_host.add_child(screen)
	_column.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new() if kind in [Screen.TITLE, Screen.MAP, Screen.LEVEL] else _paper_style)
	%Letterbox.show_screen(screen)
	_tap_shield.block_for()
	var music_id := _music_for(kind)
	if not String(music_id).is_empty():
		AudioManager.play_music(music_id)


func _music_for(kind: Screen) -> StringName:
	if kind in [Screen.LEVEL, Screen.POINT] and _expedition_valid and _level_index >= 0:
		var level := _current_level()
		if level != null and not String(level.music_id).is_empty():
			return level.music_id
	return MUSIC.get(kind, &"")


## La pantalla nueva ya está puesta: el velo crema solo se desvanece sobre ella, sin retrasar nada.
func _play_veil() -> void:
	if _veil_tween != null:
		_veil_tween.kill()
	_veil.modulate.a = VEIL_ALPHA
	_veil_tween = _veil.create_tween()
	_veil_tween.tween_property(_veil, ^"modulate:a", 0.0,
			JuiceFx.REDUCED_FADE_SECONDS if JuiceFx.reduce_motion else VEIL_SECONDS)


func _on_level_requested(level_index: int) -> void:
	if _profile.progress.is_level_unlocked(expedition, level_index):
		show_level(level_index)
		return
	var previous := expedition.get_level(level_index - 1)
	_dialog.open(expedition.get_level(level_index).title,
			"Completa la zona %d para desbloquear esta zona." % previous.number, "Volver al mapa", PADLOCK_IMAGE)


func _on_point_requested(point_index: int) -> void:
	var level := _current_level()
	match _profile.progress.get_point_state(level, point_index):
		ExpeditionProgress.PointState.LOCKED:
			var next_point := _profile.progress.get_next_point(level)
			var is_in_progress := _profile.progress.get_point_state(level, next_point) == ExpeditionProgress.PointState.IN_PROGRESS
			PointDialogs.open_locked(_dialog, point_index, next_point, is_in_progress, open_point.bind(next_point))
		ExpeditionProgress.PointState.COMPLETED:
			PointDialogs.open_replay(_dialog, point_index, open_point.bind(point_index))
		_:
			open_point(point_index)


func _on_point_completed() -> void:
	show_point_complete((_screen as PointSession).get_result())


# --- Diálogos -------------------------------------------------------------------

## Muestra una escena sobre la pantalla actual si existe y aún no se ha visto.
func _play_dialogue(id: StringName) -> void:
	if expedition.dialogues == null or _profile.progress.has_seen_dialogue(id):
		return
	_open_dialogue(id)


func _open_dialogue(id: StringName) -> void:
	var sequence := expedition.dialogues.get_sequence(id)
	if sequence == null:
		return
	_dialogue.default_style = expedition.dialogues.default_style
	_dialogue.voice_enabled = _profile.settings.voice_enabled
	_dialogue.play(sequence)


func _replay_dialogue(id: StringName) -> void:
	if not _dialogue.is_open():
		_open_dialogue(id)


func _explain_locked_dialogue(id: StringName) -> void:
	var text := "Empieza la expedición para conocer a Sofía y Mateo."
	if id == DialogueCatalog.FINALE:
		text = "Abre la Carta Sellada y termina la expedición para escucharlo."
	for level in expedition.levels:
		if id == DialogueCatalog.level_start_id(level):
			text = "Llega a %s para escucharlo." % level.title
		elif id == DialogueCatalog.level_end_id(level):
			text = "Gana el sello de %s para escucharlo." % level.title
	AudioManager.play_sfx(&"ui_locked")
	_dialog.open("Diálogo por descubrir", text, "Entendido", PADLOCK_IMAGE)


## Terminada o saltada, no vuelve a salir. Repetirla desde «Diálogos» no cambia el avance: pudo verse
## solo en el otro modo.
func _on_dialogue_finished(sequence_id: StringName, _was_skipped: bool) -> void:
	_tap_shield.block_for()
	if _screen_kind == Screen.DIALOGUES:
		return
	_profile.mark_dialogue_seen(sequence_id)


# --- Ajustes --------------------------------------------------------------------


func _open_audio_modal() -> void:
	if _dialog.is_open() or _audio_modal.is_open() or _screen_kind == Screen.OPTIONS:
		return
	if _screen is PointSession:
		PromptNarrator.stop()
		(_screen as PointSession).process_mode = Node.PROCESS_MODE_DISABLED
	_audio_modal.open(_profile.settings)


func _on_audio_modal_closed() -> void:
	_tap_shield.block_for()
	if _screen is PointSession:
		var session := _screen as PointSession
		session.process_mode = Node.PROCESS_MODE_INHERIT
		if session.get_round() != null:
			session.get_round().refresh_voice()


func _on_modal_sound_toggled() -> void:
	_profile.toggle_sound()
	_audio_modal.sync(_profile.settings)
	_refresh_screen_sound()


func _on_modal_music_toggled() -> void:
	_profile.toggle_music()
	_audio_modal.sync(_profile.settings)
	_refresh_screen_sound()


func _on_modal_voice_toggled() -> void:
	_profile.toggle_voice()
	_audio_modal.sync(_profile.settings)
	_refresh_screen_sound()
	if _screen is DialoguesScreen:
		(_screen as DialoguesScreen).set_voice_enabled(_profile.settings.voice_enabled)
	if _screen is PointSession:
		var session := _screen as PointSession
		if session.get_round() != null:
			session.get_round().refresh_voice()


func _refresh_screen_sound() -> void:
	if _screen != null and _screen.has_method(&"set_sound_enabled"):
		_screen.call(&"set_sound_enabled", _profile.settings.is_any_audio_enabled())


func _toggle_sound(screen: OptionsScreen) -> void:
	_profile.toggle_sound()
	screen.set_sound_enabled(_profile.settings.sound_enabled)


func _toggle_music(screen: OptionsScreen) -> void:
	_profile.toggle_music()
	screen.set_music_enabled(_profile.settings.music_enabled)


func _toggle_voice(screen: OptionsScreen) -> void:
	_profile.toggle_voice()
	screen.set_voice_enabled(_profile.settings.voice_enabled)


func _toggle_timer(screen: OptionsScreen) -> void:
	_profile.toggle_timer()
	screen.set_timer_enabled(_profile.settings.timer_enabled)


func _toggle_reduce_motion(screen: OptionsScreen) -> void:
	_profile.toggle_reduce_motion()
	screen.set_reduce_motion(_profile.settings.reduce_motion)


## El modo debug tiene su propio avance, para no mezclarlo con el del niño. Al activarlo se pueden ver
## otra vez todos los diálogos.
func _toggle_debug(screen: OptionsScreen) -> void:
	_profile.toggle_debug()
	_forget_seen()
	screen.set_debug_enabled(_profile.settings.debug_enabled)


## Cambia de dificultad: carga su avance, sin tocar el de la otra.
func _on_difficulty_selected(difficulty: StringName) -> void:
	_profile.select_difficulty(difficulty)
	_forget_seen()


# --- Borrar el avance -------------------------------------------------------------

## «Borrar avance», en «Opciones»: primero se elige el modo y después se confirma.
func _ask_reset() -> void:
	if not _expedition_valid:
		_show_content_error()
		return
	var total := 0
	for level in expedition.levels:
		total += level.get_point_count()
	var choices: Array[InfoDialog.Choice] = []
	for difficulty in Difficulty.ALL:
		choices.append(InfoDialog.Choice.new("%s · %d de %d desafíos" % [Difficulty.get_display_name(difficulty),
				_profile.count_completed_points(difficulty), total], FooterAction.Look.NEUTRAL, _confirm_reset.bind(difficulty)))
	choices.append(InfoDialog.Choice.new("Cancelar", FooterAction.Look.GOLD))
	_dialog.open_choices("¿Qué avance quieres borrar?", "Elige el modo que empezará desde cero.", choices)


func _confirm_reset(difficulty: StringName) -> void:
	var mode := Difficulty.get_display_name(difficulty)
	var others := Difficulty.ALL.filter(func(option: StringName) -> bool: return option != difficulty)
	_dialog.open_choices("¿Borrar el avance de %s?" % mode,
			"¡Atención! Perderás sus desafíos, puntos, sellos y la Carta Sellada. No se puede deshacer. El avance de %s no cambia."
			% Difficulty.get_display_name(others[0]), [
		InfoDialog.Choice.new("No, conservarlo", FooterAction.Look.GOLD),
		InfoDialog.Choice.new("Sí, borrar todo", FooterAction.Look.CORAL, _reset_progress.bind(difficulty)),
	])


func _reset_progress(difficulty: StringName) -> void:
	if not _profile.reset_progress(difficulty):
		_dialog.open_choices("No se pudo borrar", "El avance sigue como estaba. Puedes intentarlo de nuevo.", [
			InfoDialog.Choice.new("Reintentar", FooterAction.Look.GOLD, _reset_progress.bind(difficulty)),
			InfoDialog.Choice.new("Volver", FooterAction.Look.NEUTRAL),
		])
		return
	_forget_seen()
	_dialog.open("Avance borrado", "El modo %s empieza desde cero." % Difficulty.get_display_name(difficulty), "Entendido")


## Cada laboratorio ofrece `can_exit` y la señal `exit_requested` para volver al juego. El de retos
## usa además los ajustes del juego (`profile`).
func _open_lab(scene_path: String) -> void:
	var lab := (load(scene_path) as PackedScene).instantiate() as Control
	lab.set(&"can_exit", true)
	lab.set(&"profile", _profile)
	lab.connect(&"exit_requested", show_labs)
	_replace_screen(lab, Screen.LAB)


## Recarga explícita para las pruebas de reapertura y aislamiento.
func _load_progress() -> void:
	_profile.reload_progress()


## Sin todos los sellos la carta explica qué falta; con ellos se abre.
func _on_letter_requested() -> void:
	if _profile.progress.has_all_seals(expedition):
		_open_letter()
		return
	var missing := expedition.get_level_count() - _profile.progress.count_seals(expedition)
	_dialog.open("Carta Sellada",
			"Reúne los %d Sellos de Valor para abrirla. Te falta%s %d." % [
				expedition.get_level_count(), "" if missing == 1 else "n", missing],
			"Volver al mapa", SCROLL_IMAGE)


## «¡Abrir la carta!» y «Ver mensaje»: la carta por resolver, o su mensaje si ya se abrió.
func _open_letter() -> void:
	if not _profile.progress.has_all_seals(expedition):
		return
	if _profile.progress.is_letter_opened():
		show_letter_message()
	else:
		show_sealed_letter()


## Se guarda al encajar el último sello: si el juego se cierra antes de ver el mensaje, no hay que
## volver a colocarlos.
func _on_letter_unlocked() -> void:
	if not _profile.open_letter(expedition):
		ProgressSaveDialog.open(_dialog, _retry_letter_save, "Volver al mapa", show_map,
				"Si vuelves al mapa, tendrás que colocar los sellos de nuevo.")


func _retry_letter_save() -> void:
	if _screen_kind != Screen.SEALED_LETTER:
		return
	_on_letter_unlocked()
	if _profile.progress.is_letter_opened():
		_reveal_letter_message()


## La primera vez que se abre la carta, el mensaje se lee solo. Sin lectura en voz alta o sin voz
## disponible no avisa nada: el aviso queda para «Escuchar mensaje».
func _reveal_letter_message() -> void:
	if _screen_kind != Screen.SEALED_LETTER or not _profile.progress.is_letter_opened():
		return
	show_letter_message()
	(_screen as LetterMessageScreen).play_unfold()
	_speak_letter_message()


## PROVISIONAL como el resto del audio (`PromptNarrator`): sin voz disponible se puede leer.
func _read_message_aloud() -> void:
	if not _profile.settings.voice_enabled:
		_dialog.open("Escuchar mensaje", "La lectura en voz alta está desactivada. Puedes activarla en «Opciones», desde el inicio.",
				"Entendido", SCROLL_IMAGE)
		return
	if not _speak_letter_message():
		_dialog.open("Escuchar mensaje", "El audio no está disponible en este equipo. Puedes leer el mensaje.",
				"Entendido", SCROLL_IMAGE)


func _speak_letter_message() -> bool:
	var letter := expedition.letter
	return PromptNarrator.speak("%s. %s" % [letter.message_title, letter.message], String(letter.id))


## «Sello de la zona» y «¡Ver sello!» de la vista de la zona: sin completar la zona explica qué
## falta; con el sello sin entregar, lo entrega; ya entregado, lo muestra.
func _on_seal_requested() -> void:
	var level := _current_level()
	if _profile.progress.is_seal_pending(level):
		show_level_complete()
	elif _profile.progress.has_seal(level):
		_show_seal_details(_level_index)
	else:
		_dialog.open("Sello de la zona",
				"Completa los %d desafíos para ganar el sello de %s." % [level.get_point_count(), level.title],
				"Volver a la zona", PADLOCK_IMAGE)


## El sello de una zona, o cómo conseguirlo si aún falta.
func _show_seal_details(level_index: int) -> void:
	var level := expedition.get_level(level_index)
	if not _profile.progress.has_seal(level):
		_dialog.open("Sello bloqueado", "Completa %s para ganarlo." % level.title, "Entendido", PADLOCK_IMAGE)
		return
	var badge := SealBadge.new()
	badge.show_seal(level)
	badge.custom_minimum_size = Vector2(170, 170)
	_dialog.open("Sello de %s" % level.seal_name,
			"Lo ganaste en %s. Úsalo para abrir la Carta Sellada." % level.title, "Entendido", null, badge)
