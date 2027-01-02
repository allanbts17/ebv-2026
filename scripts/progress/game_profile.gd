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
	if not settings.setup_done and not FileAccess.file_exists(settings_path) and _has_saved_progress():
		# Jugó antes de que hubiera configuración inicial y nunca cambió un ajuste.
		settings.setup_done = true
	settings.apply()
	reload_progress()


func finish_setup() -> void:
	settings.setup_done = true
	_apply_and_save()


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
	store = _store_for(settings.difficulty)
	progress = _load_from(store)


## Desafíos completados en un modo, aunque no sea el elegido.
func count_completed_points(difficulty: StringName) -> int:
	if _levels.is_empty():
		return 0
	var saved := _saved_progress(difficulty)
	var count := 0
	for level in _levels:
		count += saved.count_completed_points(level)
	return count


## Las escenas de Sofía y Mateo que ya se pueden repetir: las vistas en cualquiera de los dos modos. Un
## avance anterior a los diálogos pudo pasar una zona sin verlas; también cuentan. El modo debug las abre todas.
func get_unlocked_dialogues(expedition: ExpeditionData) -> Array[StringName]:
	var unlocked: Array[StringName] = []
	if _levels.is_empty() or expedition.dialogues == null:
		return unlocked
	var passed: Dictionary[StringName, bool] = {}
	for difficulty in Difficulty.ALL:
		var saved := _saved_progress(difficulty)
		if not saved.is_empty():
			passed[DialogueCatalog.INTRO] = true
		for id in saved.get_seen_dialogues():
			passed[StringName(id)] = true
		for level in _levels:
			if saved.is_level_completed(level):
				passed[DialogueCatalog.level_start_id(level)] = true
			if saved.has_seal(level):
				passed[DialogueCatalog.level_end_id(level)] = true
	for sequence in expedition.dialogues.sequences:
		if ExpeditionProgress.unlock_all or passed.has(sequence.id):
			unlocked.append(sequence.id)
	return unlocked


## Borra todo el avance de un modo: desafíos, puntajes, sellos, carta y diálogos vistos. El otro modo y
## los ajustes no cambian; con el modo debug borra solo el avance de debug. Guarda un avance vacío en
## lugar de quitar el archivo, para confirmarlo igual que cualquier guardado. Devuelve falso si falla,
## y entonces todo sigue como estaba.
func reset_progress(difficulty: StringName) -> bool:
	if _levels.is_empty():
		return false
	var blank := ExpeditionProgress.new()
	blank.difficulty = difficulty
	if difficulty == settings.difficulty:
		return store.commit(progress, blank)
	return _store_for(difficulty).save(blank)


func _saved_progress(difficulty: StringName) -> ExpeditionProgress:
	return progress if difficulty == settings.difficulty else _load_from(_store_for(difficulty))


func _store_for(difficulty: StringName) -> ProgressStore:
	var path_format := _path_format
	if ExpeditionProgress.unlock_all:
		path_format = path_format.replace("user://", "user://debug_")
	return ProgressStore.for_difficulty(difficulty, path_format)


func _load_from(source: ProgressStore) -> ExpeditionProgress:
	var levels_to_check := _levels
	if ExpeditionProgress.unlock_all:
		levels_to_check = []
	return source.load_progress(levels_to_check)


func _has_saved_progress() -> bool:
	return not _levels.is_empty() and Difficulty.ALL.any(func(difficulty: StringName) -> bool:
		return FileAccess.file_exists(ProgressStore.for_difficulty(difficulty, _path_format).path))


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
