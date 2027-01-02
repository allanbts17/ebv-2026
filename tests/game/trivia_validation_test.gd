extends FlowTestBase
## M02–M04: recursos dañados, registro de formatos y selección inequívoca.


func _run() -> void:
	var base := TriviaExerciseData.new()
	base.prompt = "Consigna"
	_check(not base.is_valid(), "M03: el recurso base no tiene formato jugable")
	_check(TriviaViewFactory.create_view(base) == null and TriviaViewFactory.create_view(null) == null,
		"M03: la fábrica no crea recursos base ni nulos")
	var point := PointData.new()
	point.exercises = [base]
	_check(not point.is_valid(), "M03: un desafío con retos inválidos no es válido")
	_check_lazy_points()

	var choice := ChoiceExerciseData.new()
	choice.prompt = "Elige"
	choice.options = PackedStringArray(["", "B"])
	_check(not choice.is_valid(), "M04: rechaza opción correcta vacía")
	choice.options = PackedStringArray(["A", " \t\n"])
	_check(not choice.is_valid(), "M04: rechaza distractor compuesto por espacios")
	choice.options = PackedStringArray(["Árbol", "B"])
	_check(choice.is_valid(), "M04: acepta opciones de texto válidas")
	var select := SelectAllExerciseData.new()
	select.prompt = "Elige varias"
	select.options = PackedStringArray(["A", " ", "C"])
	select.correct_indices = PackedInt32Array([0, 2])
	_check(not select.is_valid(), "M04: selección múltiple rechaza texto vacío")

	var word := WordOrderExerciseData.new()
	word.prompt = "Ordena"
	for invalid in ["A-2", "A B", "A2", "A\tB", "A!", "Aß", "A🙂"]:
		word.word = invalid
		_check(not word.is_valid(), "M04: rechaza palabra «%s»" % invalid)
	for valid in ["ÁRBOL", "NIÑO", "PINGÜINO", "Jesús"]:
		word.word = valid
		_check(word.is_valid(), "M04: acepta palabra «%s»" % valid)

	var search := SceneSearchExerciseData.new()
	search.prompt = "Encuentra"
	search.scene_image = PlaceholderTexture2D.new()
	search.target_names = PackedStringArray(["Grande", "Pequeño"])
	var large := Rect2(0.0, 0.0, 1.0, 0.4)
	var small := Rect2(0.38, 0.16, 0.24, 0.24)
	search.target_areas = [large, large]
	_check(not search.is_valid(), "M02: rechaza rectángulos idénticos")
	search.target_areas = [large, Rect2(0.25, 0.1, 0.5, 0.2)]
	_check(not search.is_valid(), "M02: rechaza centros indistinguibles")
	search.target_areas = [large, small]
	_check(search.is_valid(), "M02: acepta solape intencional con centros distintos")
	for areas: Array[Rect2] in [search.target_areas, [small, large] as Array[Rect2]]:
		for point_inside: Vector2 in [small.get_center(), small.position + small.size * Vector2(0.5, 0.05), large.get_center()]:
			_check(ImageFitting.owns_search_point(point_inside, small, areas)
				and not ImageFitting.owns_search_point(point_inside, large, areas),
				"M02: toda la zona pequeña responde por ella")
		var outside := Vector2(0.1, 0.2)
		_check(ImageFitting.owns_search_point(outside, large, areas)
			and not ImageFitting.owns_search_point(outside, small, areas), "M02: la zona grande responde fuera de la pequeña")
	var twin := Rect2(0.5, 0.0, 1.0, 0.4)
	var twins: Array[Rect2] = [large, twin]
	for x: float in [0.6, 0.75, 0.9]:
		var shared := Vector2(x, 0.2)
		_check(ImageFitting.owns_search_point(shared, large, twins) !=
			ImageFitting.owns_search_point(shared, twin, twins), "M02: entre zonas iguales responde una sola")

	var round := preload("res://scenes/trivia/trivia_round.tscn").instantiate() as TriviaRound
	add_child(round)
	round.start(base)
	round.restart()
	round._on_primary_pressed()
	round._on_help_pressed()
	_check(round._view == null and not round.is_solved() and round._primary_button.disabled
		and round._help_button.disabled, "M03: la ronda inválida no permite avanzar ni reiniciar")
	round.start(choice)
	_check(round._view is ChoiceExerciseView and not round.is_solved(), "M03: una ronda válida vuelve a funcionar")
	round.queue_free()
	await _frames()

	# Una expedición inválida no debe cargar ni sobrescribir el avance existente.
	var game := preload("res://scenes/game/game.tscn").instantiate() as GameFlow
	game.expedition = ExpeditionData.new()
	game.settings_path = "user://qa_invalid_settings.json"
	game.progress_path_format = "user://qa_invalid_%s.json"
	var save_path := game.progress_path_format % Difficulty.JUNIOR
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	file.store_string("avance anterior")
	file.close()
	add_child(game)
	_check(game.get_screen_kind() == GameFlow.Screen.TITLE and game.get_dialog().is_open(),
		"M03: expedición inválida avisa desde la portada")
	game.get_dialog().dismiss()
	game.show_map()
	_check(game.get_screen_kind() == GameFlow.Screen.TITLE and game.get_progress() == null,
		"M03: no entra al mapa ni carga una expedición inválida")
	if GameSettings.DEBUG_OPTION:
		game.show_options()
		var options := game.get_screen() as OptionsScreen
		for expected: bool in [true, false]:
			options.debug_toggled.emit()
			_check(game.get_settings().debug_enabled == expected and game.get_progress() == null,
				"M03: el modo debug cambia sin avance cargado")
	_check(FileAccess.get_file_as_string(save_path) == "avance anterior", "M03: no altera el archivo existente")
	DirAccess.remove_absolute(save_path)
	DirAccess.remove_absolute(game.settings_path)
	game.queue_free()
	_run_finished = true


## Los retos nombrados por su ruta se comprueban al arrancar sin cargarlos, y a fondo al abrirlos.
func _check_lazy_points() -> void:
	const PATH := "res://data/expedicion/nivel_1/n1_p1_e1.tres"
	var point := PointData.new()
	point.exercise_paths = PackedStringArray([PATH])
	_check(point.is_valid() and point._loaded.is_empty() and point.get_exercise_count() == 1,
		"un desafío por rutas es válido y cuenta sus retos sin cargarlos")
	_check(point.prepare() and point.get_exercise(0).resource_path == PATH, "al prepararlo carga su reto")
	point.release()
	_check(point._loaded.is_empty() and point.get_exercise(0) != null, "tras liberarlo se vuelve a cargar")
	point.exercise_paths = PackedStringArray([PATH, "res://data/expedicion/no_existe.tres"])
	_check(not point.is_valid(), "un reto que falta invalida el desafío")
	point.exercise_paths = PackedStringArray(["res://data/carta/carta_sellada.tres"])
	_check(point.is_valid() and not point.prepare(), "un archivo que no es un reto se rechaza al abrir el desafío")
	_check(not PointData.new().is_valid(), "un desafío sin retos no es válido")
