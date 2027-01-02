extends GameFlowTestBase
## Abre y cierra varias veces los 75 retos y todas las pantallas, y comprueba que el juego no acumule
## nodos, objetos ni memoria: en un celular modesto eso termina cerrando el navegador.
## Ejecutar: python tools/run_qa.py --group nightly --suite memory_growth_test

const REAL_EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")
## Las primeras vueltas llenan las cachés; después no debe crecer.
const WARM_UP_ROUNDS := 2
const MEASURED_ROUNDS := 4
const MAX_NODES_PER_ROUND := 2.0
const MAX_OBJECTS_PER_ROUND := 40.0
const MAX_MEGABYTES_PER_ROUND := 0.5


func _get_expedition_data() -> ExpeditionData:
	return _without_dialogues(REAL_EXPEDITION)


func _run() -> void:
	var progress := _game.get_progress()
	for level: LevelData in REAL_EXPEDITION.levels:
		_complete_points(progress, level, level.get_point_count())
		progress.deliver_seal(level)
	var before: Dictionary[StringName, float] = {}
	for number in WARM_UP_ROUNDS + MEASURED_ROUNDS:
		await _open_everything()
		var now := await _measure()
		print("Vuelta %d: %s" % [number + 1, now])
		if number == WARM_UP_ROUNDS - 1:
			before = now
		elif number == WARM_UP_ROUNDS + MEASURED_ROUNDS - 1:
			_check_growth(before, now)
	_run_finished = true


func _check_growth(before: Dictionary[StringName, float], after: Dictionary[StringName, float]) -> void:
	var limits: Dictionary[StringName, float] = {&"nodos": MAX_NODES_PER_ROUND, &"sueltos": MAX_NODES_PER_ROUND,
		&"objetos": MAX_OBJECTS_PER_ROUND, &"MB": MAX_MEGABYTES_PER_ROUND}
	for key in limits:
		var growth := (after[key] - before[key]) / MEASURED_ROUNDS
		_check(growth <= limits[key], "%s: crece %.2f por vuelta, máximo %.1f" % [key, growth, limits[key]])


func _open_everything() -> void:
	for screen: Callable in [_game.show_title, _game.show_help, _game.show_options, _game.show_map, _game.show_notebook,
			_game.show_score, _game.show_seals_ready, _game.show_sealed_letter, _game.show_letter_message, _game.show_summary]:
		screen.call()
		await _frames(2)
	for level_index in REAL_EXPEDITION.get_level_count():
		_game.show_level(level_index)
		await _frames(2)
		for point_index in _level(level_index).get_point_count():
			_game.open_point(point_index)
			for exercise_index in _session().get_exercise_count():
				_session()._show_exercise(exercise_index)
				await _frames(3)
	_game.show_title()


## Espera a que terminen las animaciones y los temporizadores de lo que se cerró.
func _measure() -> Dictionary[StringName, float]:
	await _wait(2.5)
	return {
		&"nodos": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		&"sueltos": Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
		&"objetos": Performance.get_monitor(Performance.OBJECT_COUNT),
		&"MB": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.01),
	}
