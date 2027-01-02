extends FlowTestBase
## Todos los scripts, escenas, recursos y shaders del proyecto abren sin errores, aunque ninguna otra
## prueba los use, y ninguno nombra un archivo que ya no existe.
## Ejecutar: godot --headless --path . res://tests/content/project_files_test.tscn

const FOLDERS: PackedStringArray = ["res://assets", "res://data", "res://scenes", "res://scripts", "res://tests"]
const EXTENSIONS: PackedStringArray = ["gd", "tscn", "tres", "gdshader"]
## Rutas escritas completas; las que llevan «%s» se arman al jugar.
const PATH_PATTERN := "res://[\\w\\-./]+\\.(?:gd|tscn|tres|gdshader|png|webp|svg|jpg|ogg|ttf|otf|json)\\b"
## Las pruebas nombran a propósito archivos que no existen.
const SKIPS_PATHS := "res://tests"


func _run() -> void:
	var pattern := RegEx.create_from_string(PATH_PATTERN)
	var counts: Dictionary[String, int] = {}
	var broken := PackedStringArray()
	var missing := PackedStringArray()
	for path in _files():
		var resource := ResourceLoader.load(path)
		if resource == null or (resource is GDScript and not (resource as GDScript).can_instantiate() and not (resource as GDScript).is_abstract()):
			broken.append(path)
		counts[path.get_extension()] = counts.get(path.get_extension(), 0) + 1
		if path.begins_with(SKIPS_PATHS):
			continue
		for found in pattern.search_all(FileAccess.get_file_as_string(path)):
			var target := found.get_string()
			if not ResourceLoader.exists(target) and not FileAccess.file_exists(target):
				missing.append("%s → %s" % [path, target])
	print("Archivos: %s" % counts)
	_check(counts.has_all(["gd", "tscn", "tres"]), "se revisaron scripts, escenas y recursos")
	_check(broken.is_empty(), "todos los archivos abren %s" % ", ".join(broken))
	_check(missing.is_empty(), "ninguno nombra un archivo que no existe %s" % ", ".join(missing))
	_run_finished = true


func _files() -> PackedStringArray:
	var files := PackedStringArray()
	var folders := Array(FOLDERS)
	while not folders.is_empty():
		var folder: String = folders.pop_back()
		for child in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(child))
		for file in DirAccess.get_files_at(folder):
			if file.get_extension() in EXTENSIONS:
				files.append(folder.path_join(file))
	return files
