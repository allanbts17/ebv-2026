class_name GameProfile
extends RefCounted
## Preferencias y avance de la partida en curso. No conoce pantallas ni diálogos.
## Mantiene la misma identidad de ExpeditionProgress mientras se guardan retos/sellos/carta.

var settings: GameSettings
var progress: ExpeditionProgress
var store: ProgressStore
var _levels: Array[LevelData]
var _path_format: String


func _init(settings_path: String, path_format: String, levels: Array[LevelData]) -> void:
	_path_format = path_format
	_levels = levels
	settings = GameSettings.load_from(settings_path)
	settings.apply()
	reload_progress()


func toggle_sound() -> void:
	settings.sound_enabled = not settings.sound_enabled
	_apply_and_save()


func toggle_music() -> void:
	settings.music_enabled = not settings.music_enabled
	_apply_and_save()


func toggle_voice() -> void:
	settings.voice_enabled = not settings.voice_enabled
	_apply_and_save()


func toggle_timer() -> void:
	settings.timer_enabled = not settings.timer_enabled
	_apply_and_save()


func toggle_reduce_motion() -> void:
	settings.reduce_motion = not settings.reduce_motion
	_apply_and_save()


## Al activarlo se pueden ver otra vez todos los diálogos.
func toggle_debug() -> void:
	settings.debug_enabled = not settings.debug_enabled
	_apply_and_save()
	reload_progress()
	if settings.debug_enabled and progress != null and not progress.get_seen_dialogues().is_empty():
		progress.clear_seen_dialogues()
		store.save(progress)


func select_difficulty(difficulty: StringName) -> void:
	settings.difficulty = difficulty
	settings.save()
	reload_progress()


func _apply_and_save() -> void:
	settings.apply()
	settings.save()


## El modo debug tiene su propio archivo y permite jugar fuera de orden.
## Sin una expedición válida no se lee ni se modifica ningún archivo de avance.
func reload_progress() -> void:
	if _levels.is_empty():
		return
	var path_format := _path_format
	var levels_to_check := _levels
	if ExpeditionProgress.unlock_all:
		path_format = path_format.replace("user://", "user://debug_")
		levels_to_check = []
	store = ProgressStore.for_difficulty(settings.difficulty, path_format)
	progress = store.load_progress(levels_to_check)


## Devuelve falso únicamente si había que guardar y el guardado falló.
func deliver_seal(level: LevelData) -> bool:
	var candidate := progress.snapshot()
	return not candidate.deliver_seal(level) or store.commit(progress, candidate)


func open_letter(expedition: ExpeditionData) -> bool:
	var candidate := progress.snapshot()
	return not candidate.open_letter(expedition) or store.commit(progress, candidate)


## Si no se puede guardar no se interrumpe al niño: vale para esta partida y, como mucho, la escena
## reaparece al volver a abrir el juego.
func mark_dialogue_seen(id: StringName) -> void:
	var candidate := progress.snapshot()
	if candidate.mark_dialogue_seen(id) and not store.commit(progress, candidate):
		progress.mark_dialogue_seen(id)
