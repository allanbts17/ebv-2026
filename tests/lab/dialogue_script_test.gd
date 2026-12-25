extends DialogueTestBase
## El guion completo de Sofía y Mateo: los datos de las 12 escenas y que cada línea quepa en vertical,
## en un celular alargado y en ancho.
## Ejecutar: godot --path . res://tests/lab/dialogue_script_test.tscn

const LINE_COUNT := 27


func _run() -> void:
	_check_data()
	await _walk_all_lines(PORTRAIT_SIZE, "vertical")
	await _walk_all_lines(Vector2i(480, 1040), "alargado")
	await _walk_all_lines(WIDE_SIZE, "ancho")
	_run_finished = true


func _check_data() -> void:
	var catalog := DialogueLab.CATALOG
	_check(catalog.is_valid(), "el catálogo es válido")
	var ids := catalog.sequences.map(func(sequence: DialogueSequence) -> String: return String(sequence.id))
	var expected: Array = ["intro_juego"]
	for number in range(1, 6):
		expected.append_array(["n%d_inicio" % number, "n%d_fin" % number])
	expected.append("final_juego")
	_check(ids == expected, "están las 12 escenas del guion")
	var total := 0
	for sequence in catalog.sequences:
		total += sequence.lines.size()
		_check(sequence.lines.all(func(line: DialogueLine) -> bool: return not line.text.contains("*") and not line.text.contains("«")),
			"%s: texto sin marcas del guion" % sequence.id)
	_check(total == LINE_COUNT, "suman %d líneas" % LINE_COUNT)
	_check(catalog.get_sequence(&"no_existe") == null, "una escena que no existe devuelve nulo")
	_check(_scene(&"intro_juego").get_voice_path(0) == "res://assets/audio/dialogues/intro_juego_01_sofia.ogg", "nombre acordado de las voces")
	_check(not DialogueSequence.new().is_valid(), "una escena vacía no es válida")
	var repeated := DialogueCatalog.new()
	repeated.default_style = DialogueStyle.new()
	repeated.sequences = [_scene(&"n1_fin"), _scene(&"n1_fin")]
	_check(not repeated.is_valid(), "no se admiten identificadores repetidos")
	_check(AudioServer.get_bus_index(&"Voice") > 0
		and AudioServer.get_bus_send(AudioServer.get_bus_index(&"Voice")) == &"Master", "existe el bus «Voice», que pasa por el principal")


func _walk_all_lines(window_size: Vector2i, context: String) -> void:
	await _resize_window(window_size)
	var heights := {}
	for sequence in DialogueLab.CATALOG.sequences:
		_lab.open_scene(sequence)
		_overlay.default_style.typewriter_chars_per_sec = 0.0
		_overlay.play(sequence)
		for line_index in sequence.lines.size():
			await _check_line("%s %s %d" % [context, sequence.id, line_index + 1])
			heights[roundi(_overlay.get_box().size.y)] = true
			if line_index == 0 and sequence.id in [&"intro_juego", &"final_juego"]:
				await _screenshot("dialogo_03_%s_%s" % [context, sequence.id])
			await _tap()
		_check(not _overlay.is_open(), "%s %s: llega al final" % [context, sequence.id])
	_check(heights.size() == 1, "%s: la ventana mide lo mismo en todas las líneas %s" % [context, heights.keys()])
	await _resize_window(PORTRAIT_SIZE)
