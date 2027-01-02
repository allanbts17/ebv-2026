extends GameFlowTestBase
## Juega los dos primeros retos en Fácil y anota dónde y cuándo tocó, para que `tools/web/probar_pwa.mjs`
## repita esos toques en la PWA exportada: el navegador solo ve un lienzo y no sabe dónde hay botones.
## Así la ruta sigue a la interfaz cuando cambia. Ejecutar: python tools/run_qa.py --group web

const REAL_EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")
## La ventana de `probar_pwa.mjs`.
const PHONE_SIZE := Vector2i(412, 915)
const ROUTE_PATH := "res://build/qa/ruta_web.json"

var _player := ExercisePlayer.new(self)
var _steps: Array[Dictionary] = []


func _get_expedition_data() -> ExpeditionData:
	return REAL_EXPEDITION


func _setup() -> void:
	_skips_setup = false
	get_window().size = PHONE_SIZE
	await super()


func _run() -> void:
	# Primera visita: de la configuración inicial al primer reto resuelto.
	await _click(((_game.get_screen() as OptionsScreen).get_primary_button()))
	await _click(_find(&"PlayButton") as Control)
	await _skip_dialogue()
	await _click(_map().get_marker(0))
	await _skip_dialogue()
	await _click(_level_view().get_play_button())
	await _solve_current()
	_check(_saved().get_completed_exercises(_level(0), 0) == 1, "el primer reto queda guardado")
	var first := _steps.duplicate()

	# Otra visita: de la portada al segundo reto resuelto.
	await _reopen_game()
	_steps.clear()
	await _click(_find(&"PlayButton") as Control)
	await _click(_map().get_marker(0))
	await _click(_level_view().get_play_button())
	await _solve_current()
	_check(_saved().get_completed_exercises(_level(0), 0) == 2, "el segundo también")

	var file := FileAccess.open(ROUTE_PATH, FileAccess.WRITE)
	_check(file != null, "se puede escribir la ruta")
	file.store_string(JSON.stringify({
		"width": PHONE_SIZE.x, "height": PHONE_SIZE.y,
		"point": ExpeditionProgress.point_key(_level(0), 0),
		"progress_file": ProgressStore.for_difficulty(Difficulty.JUNIOR).path.get_file(),
		"first_visit": first, "next_visit": _steps,
	}, "\t"))
	file.close()
	_run_finished = true


func _solve_current() -> void:
	_player.session = _session()
	await _player.solve(_session_exercise())
	_check(_round().is_solved(), "el reto se resuelve")
	await _click(_find(&"PrimaryButton") as Control)
	await _frames()


func _skip_dialogue() -> void:
	var dialogue := _game.get_dialogue()
	while dialogue.is_open():
		while not dialogue.is_accepting_input():
			await get_tree().process_frame
		await _click(dialogue.get_skip_button())


func _click_at(position: Vector2) -> void:
	var pixel := get_viewport().get_final_transform() * position
	_steps.append({"x": roundf(pixel.x), "y": roundf(pixel.y), "screen": GameFlow.Screen.find_key(_game.get_screen_kind())})
	await super(position)
