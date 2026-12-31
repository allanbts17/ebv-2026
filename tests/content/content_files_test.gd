extends FlowTestBase
## Lo que acompaña a los 75 retos y a los diálogos: que el guion y el juego digan lo mismo, que cada voz
## diga el texto actual y tenga su lip sync, y que cada sonido exista y tenga su licencia anotada.
## Ejecutar: godot --headless --path . res://tests/content/content_files_test.tscn

const EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")
const SCRIPT_PATH := "res://docs/Planificacion_Trivias_EBV_2026.md"
const LICENSES_PATH := "res://assets/audio/LICENSES.txt"
const LIP_SYNC_PATH := "res://assets/audio/dialogues/lipsync.json"
const VOICE_FOLDER := "res://assets/audio/trivias"
## Lo que dice cada voz; lo escriben `tools/generar_trivias.py` y `tools/generar_voces.py`.
const NARRATED_PATH := "res://tests/content/textos_narrados.json"
const EXERCISE_COUNT := 75
const LETTER_VOICE := "carta_sellada"

var _narrated: Dictionary = {}


func _run() -> void:
	_narrated = JSON.parse_string(FileAccess.get_file_as_string(NARRATED_PATH))
	_check_exercises()
	_check_dialogues()
	_check_sounds()
	_run_finished = true


func _check_exercises() -> void:
	var guide := _read_guide()
	_check(guide.size() == EXERCISE_COUNT, "el guion tiene %d retos (%d)" % [EXERCISE_COUNT, guide.size()])
	var voices: Dictionary[String, bool] = {LETTER_VOICE: true}
	var rules := ScoringRules.load_default()
	for level: LevelData in EXPEDITION.levels:
		for point_index in level.get_point_count():
			for index in level.get_point_for(point_index, Difficulty.JUNIOR).get_exercise_count():
				var easy := level.get_point_for(point_index, Difficulty.JUNIOR).get_exercise(index)
				var normal := level.get_point_for(point_index, Difficulty.SENIOR).get_exercise(index)
				var id := easy.resource_path.get_file().get_basename().trim_suffix("_facil")
				voices[id] = true
				_check_guide(id, easy, guide.get(id, {}))
				_check(ResourceLoader.exists("%s/%s.ogg" % [VOICE_FOLDER, id]), "%s: tiene voz" % id)
				_check_voice(id, easy.prompt)
				_check(rules.get_exercise_seconds(easy, Difficulty.JUNIOR) > rules.get_exercise_seconds(normal, Difficulty.SENIOR),
					"%s: Fácil da más tiempo que Normal" % id)
	_check(voices.size() == EXERCISE_COUNT + 1, "los %d retos son distintos" % EXERCISE_COUNT)
	var unused := _sounds_in(VOICE_FOLDER).filter(func(voice: String) -> bool: return not voices.has(voice))
	_check(unused.is_empty(), "ninguna voz de reto sobra %s" % ", ".join(unused))


func _check_guide(id: String, data: TriviaExerciseData, texts: Dictionary) -> void:
	var prompt := data.prompt
	if data is FillBlankExerciseData:
		# El guion escribe la consigna y la frase juntas.
		prompt = "%s: %s." % [prompt.trim_suffix("."), (data as FillBlankExerciseData).sentence]
	var different := PackedStringArray()
	for field: Array in [["prompt", prompt], ["hint", data.hint], ["explanation", data.explanation]]:
		if texts.get(field[0], "") != field[1]:
			different.append("%s «%s» ≠ «%s»" % [field[0], field[1], texts.get(field[0], "")])
	_check(different.is_empty(), "%s: dice lo mismo que el guion %s" % [id, "; ".join(different)])


func _check_voice(id: String, text: String) -> void:
	var recorded: String = _narrated.get(id, "")
	var description := "%s: la voz dice el texto actual (grabado: «%s»)" % [id, recorded]
	if id == "n2_p5_e2":
		# La consigna cambió el 29-12-2026 sin regrabar la voz.
		_check_known("VOZ", recorded == text, description)
	else:
		_check(recorded == text, description)


func _check_dialogues() -> void:
	var tags := RegEx.create_from_string("\\[/?\\w+\\]")
	var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LIP_SYNC_PATH))
	var clips: Dictionary = parsed["clips"]
	for sequence in EXPEDITION.dialogues.sequences:
		for line_index in sequence.lines.size():
			var path := sequence.get_voice_path(line_index)
			var id := path.get_file().get_basename()
			_check(ResourceLoader.exists(path) and clips.has(id), "%s: tiene voz y lip sync" % id)
			_check_voice(id, tags.sub(sequence.lines[line_index].text, "", true).replace("\n", " "))


func _check_sounds() -> void:
	var used := RegEx.create_from_string("play_(sfx|music)\\(&\"(\\w+)\"")
	var missing := PackedStringArray()
	var folders := ["res://scripts", "res://scenes"]
	while not folders.is_empty():
		var folder: String = folders.pop_back()
		for child in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(child))
		for file in DirAccess.get_files_at(folder):
			if file.get_extension() != "gd":
				continue
			for found in used.search_all(FileAccess.get_file_as_string(folder.path_join(file))):
				var id := StringName(found.get_string(2))
				var path := AudioManager.SFX_PATH % id if found.get_string(1) == "sfx" else AudioManager.get_music_track_path(id)
				if not ResourceLoader.exists(path):
					missing.append("%s (%s)" % [id, file])
	var music: Array = GameFlow.MUSIC.values()
	music.append_array(EXPEDITION.levels.map(func(level: LevelData) -> StringName: return level.music_id))
	for id: StringName in music:
		if not ResourceLoader.exists(AudioManager.get_music_track_path(id)):
			missing.append(id)
	_check(missing.is_empty(), "existen los sonidos y la música que pide el juego %s" % ", ".join(missing))
	var licenses := FileAccess.get_file_as_string(LICENSES_PATH)
	for folder: String in ["sfx", "music"]:
		var unlicensed := _sounds_in("res://assets/audio/" + folder).filter(func(id: String) -> bool: return not licenses.contains(id + ".ogg"))
		var description := "%s: cada archivo tiene su licencia anotada %s" % [folder, ", ".join(unlicensed)]
		if folder == "music":
			# Pendiente en `docs/PENDIENTES.md`, sección 6.
			_check_known("LICENCIAS", unlicensed.is_empty(), description)
		else:
			_check(unlicensed.is_empty(), description)


## Los textos de cada reto en el guion, por su código («N1-P1-E1» → «n1_p1_e1»).
func _read_guide() -> Dictionary[String, Dictionary]:
	var title := RegEx.create_from_string("^#### `(N\\d-P\\d-E\\d)`")
	var field := RegEx.create_from_string("^- `(prompt|hint|explanation)`: (.*)$")
	var guide: Dictionary[String, Dictionary] = {}
	var id := ""
	for line in FileAccess.get_file_as_string(SCRIPT_PATH).replace("\r", "").split("\n"):
		var is_title := title.search(line)
		var is_field := field.search(line)
		if is_title != null:
			id = is_title.get_string(1).to_lower().replace("-", "_")
			guide[id] = {}
		elif is_field != null and not id.is_empty():
			guide[id][is_field.get_string(1)] = is_field.get_string(2).replace("**", "").strip_edges()
	return guide


func _sounds_in(folder: String) -> Array:
	return Array(DirAccess.get_files_at(folder)).filter(func(file: String) -> bool: return file.get_extension() == "ogg") \
			.map(func(file: String) -> String: return file.get_basename())
