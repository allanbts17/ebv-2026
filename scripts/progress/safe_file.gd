class_name SafeFile
extends RefCounted
## Escritura segura de los archivos del jugador (avance y ajustes).


## Escribe primero una copia temporal en la misma carpeta, la comprueba y solo entonces reemplaza el
## archivo. Si algo falla, el anterior sigue intacto; la copia temporal nunca se lee como guardado.
static func write_text(path: String, text: String) -> Error:
	var temp_path := path + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(text)
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK or FileAccess.get_file_as_string(temp_path) != text:
		DirAccess.remove_absolute(temp_path)
		return write_error if write_error != OK else ERR_FILE_CANT_WRITE
	# No borrar el destino antes de renombrar: así un fallo no pierde el guardado anterior.
	var replace_error := DirAccess.rename_absolute(temp_path, path)
	if replace_error != OK:
		DirAccess.remove_absolute(temp_path)
	return replace_error
