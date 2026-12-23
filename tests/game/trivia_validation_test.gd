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
	_check(not point.is_valid(), "M03: un punto con ejercicios inválidos no es válido")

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
	for area in search.target_areas:
		var other := small if area == large else large
		_check(ImageFitting.owns_search_point(area.get_center(), area, search.target_areas)
			and not ImageFitting.owns_search_point(area.get_center(), other, search.target_areas),
			"M02: cada centro tiene un único propietario")
	var midpoint := (large.get_center() + small.get_center()) / 2.0
	_check(ImageFitting.owns_search_point(midpoint, large, search.target_areas) !=
		ImageFitting.owns_search_point(midpoint, small, search.target_areas), "M02: desempate inequívoco")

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
	_check(FileAccess.get_file_as_string(save_path) == "avance anterior", "M03: no altera el archivo existente")
	DirAccess.remove_absolute(save_path)
	game.queue_free()
	_run_finished = true
