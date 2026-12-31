extends GameFlowTestBase
## Fotografía cada pantalla y un reto de cada formato en cinco tamaños de ventana, siempre en el mismo
## estado y sin movimiento. `tools/comparar_capturas.py` las compara con las aprobadas.
## Necesita ventana. Ejecutar: python tools/run_qa.py --group visual --visual

const REAL_EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")
const SIZES: Array[Vector2i] = [Vector2i(360, 640), Vector2i(412, 915), Vector2i(768, 1024), Vector2i(1366, 768), Vector2i(1920, 1080)]
const SETTLE_SECONDS := 0.5
## Se mueven con el reloj: la foto saldría distinta cada vez.
const MOVING_SHADERS: Array[Shader] = [
	preload("res://scenes/trivia/lantern_search/lantern_darkness.gdshader"),
	preload("res://scenes/trivia/water_path/water_flow.gdshader"),
]
const RANDOM_SEED := 2026
const FORMAT_COUNT := 17

var _names: Dictionary[String, bool] = {}


func _get_expedition_data() -> ExpeditionData:
	return REAL_EXPEDITION


func _setup() -> void:
	for shader in MOVING_SHADERS:
		shader.code = shader.code.replace("TIME", "0.0")
	_clear_files()
	var settings := GameSettings.new(_settings_path())
	settings.setup_done = true
	settings.voice_enabled = false
	settings.reduce_motion = true
	settings.save()
	await super()


func _clear_files() -> void:
	# `_setup()` de la base borraría los ajustes que se acaban de preparar.
	for difficulty in Difficulty.ALL:
		_store(difficulty).clear()


func _run() -> void:
	_check(DisplayServer.get_name() != "headless", "hay ventana para las capturas")
	var progress := _game.get_progress()
	for level: LevelData in REAL_EXPEDITION.levels:
		_complete_points(progress, level, level.get_point_count())
		progress.deliver_seal(level)
	# Ya vistos, para que no tapen las pantallas.
	for sequence in REAL_EXPEDITION.dialogues.sequences:
		progress.mark_dialogue_seen(sequence.id)
	var screens: Dictionary[String, Callable] = {
		"configuracion": _game.show_setup, "portada": _game.show_title, "ayuda": _game.show_help, "opciones": _game.show_options,
		"mapa": _game.show_map, "cuaderno": _game.show_notebook, "dialogos": _game.show_dialogues, "puntos": _game.show_score, "zona_completada": _show_level_complete,
		"zona_nueva": _game.show_level_unlocked.bind(1), "sellos": _game.show_seals_ready, "carta": _game.show_sealed_letter,
		"mensaje": _game.show_letter_message, "resumen": _game.show_summary, "desafio_completado": _show_point_complete,
	}
	for level_index in REAL_EXPEDITION.get_level_count():
		screens["zona_%d" % (level_index + 1)] = _game.show_level.bind(level_index)
	for screen_name in screens:
		await _capture_in_every_size(screen_name, screens[screen_name])
	await _capture_formats()
	_check(_names.size() == (screens.size() + FORMAT_COUNT) * SIZES.size(), "se hicieron todas las capturas (%d)" % _names.size())
	_run_finished = true


func _show_level_complete() -> void:
	_game._level_index = 0
	_game.show_level_complete()


func _show_point_complete() -> void:
	_game._level_index = 0
	_game._point_index = 0
	_game.show_point_complete()


func _capture_formats() -> void:
	var seen: Dictionary[String, bool] = {}
	for level_index in REAL_EXPEDITION.get_level_count():
		for point_index in _level(level_index).get_point_count():
			var point := _level(level_index).get_point_for(point_index, Difficulty.JUNIOR)
			for index in point.get_exercise_count():
				var format := point.get_exercise(index).get_format_name()
				if seen.has(format):
					continue
				seen[format] = true
				var id := point.get_exercise(index).resource_path.get_file().get_basename()
				await _capture_in_every_size("reto_%s" % id, _show_exercise.bind(level_index, point_index, index))
	_check(seen.size() == FORMAT_COUNT, "hay %d formatos (%d)" % [FORMAT_COUNT, seen.size()])


func _show_exercise(level_index: int, point_index: int, index: int) -> void:
	_game._level_index = level_index
	_game.open_point(point_index)
	_session()._show_exercise(index)


## Se abre de nuevo en cada tamaño: el orden al azar de fichas y cartas debe ser siempre el mismo.
func _capture_in_every_size(screen_name: String, open: Callable) -> void:
	for window_size in SIZES:
		get_window().size = window_size
		await _frames(2)
		seed(RANDOM_SEED)
		open.call()
		_dialog().dismiss()
		# Las nubes, las aves, el viento y las gotas salen en lugares al azar.
		for type_name: String in ["MapAmbientLayer", "CPUParticles2D"]:
			for ambient: Node in _game.find_children("*", type_name, true, false):
				(ambient as CanvasItem).hide()
		await _wait(SETTLE_SECONDS)
		var capture_name := "%s_%dx%d" % [screen_name, window_size.x, window_size.y]
		_names[capture_name] = true
		await _screenshot(capture_name)
