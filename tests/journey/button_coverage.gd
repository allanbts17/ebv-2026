class_name ButtonCoverage
extends RefCounted
## Lleva la cuenta de los botones que el niño pudo tocar en cada pantalla y de los que se tocaron, para
## que el recorrido falle si alguno se quedó sin probar. Dentro de un reto cuenta el tipo de botón de
## cada formato (una tarjeta, «+», una flecha), no cada opción.

const META_KEY := &"coverage_key"

## Cada botón visto y si ya se tocó.
var _pressed: Dictionary[String, bool] = {}


## Anota los botones activos y visibles de `root`. Llamar antes de cada toque.
func watch(root: Node, context: String) -> void:
	for button: BaseButton in root.find_children("*", "BaseButton", true, false):
		var is_known := button.has_meta(META_KEY)
		if button.disabled or not button.is_visible_in_tree() or button.mouse_filter == Control.MOUSE_FILTER_IGNORE:
			continue
		if not is_known:
			# Los que nadie escucha son zonas de arrastre, no botones.
			if button.pressed.get_connections().is_empty():
				continue
			button.pressed.connect(_on_pressed.bind(button))
		var key := _without_digits(context) + " › " + _describe(button)
		button.set_meta(META_KEY, key)
		if not _pressed.has(key):
			_pressed[key] = false


func count() -> int:
	return _pressed.size()


func get_missing() -> PackedStringArray:
	var missing := PackedStringArray()
	for key in _pressed:
		if not _pressed[key]:
			missing.append(key)
	return missing


## El texto pudo cambiar al pulsarlo: vale el que tenía antes del toque.
func _on_pressed(button: BaseButton) -> void:
	_pressed[button.get_meta(META_KEY)] = true


func _describe(button: BaseButton) -> String:
	if button is SettingSwitch:
		return (button as SettingSwitch)._setting_name
	if button is PointMarker:
		return "%s, %s" % [_level_title(button), (button as PointMarker).get_title_text()]
	if button is MarkerButton:
		return (button as MarkerButton).get_title_text()
	if button is NotebookRow:
		return "fila de " + (button as NotebookRow).get_seal_name()
	if button is LetterPhrase:
		return "frase %d" % (button as LetterPhrase).phrase_index
	if button is SealToken:
		return "sello %d" % (button as SealToken).seal
	var node_name := "" if String(button.name).contains("@") else String(button.name)
	var script := button.get_script() as Script
	if _is_in_exercise(button):
		if script != null:
			return "%s en %s" % [script.get_global_name(), button.get_parent().name]
		return node_name if not node_name.is_empty() else _without_digits(button.accessibility_name)
	var text := (button as FooterAction).get_title() if button is FooterAction else (button as Button).text
	if button is Button and text.is_empty():
		text = button.tooltip_text
	return "%s «%s»" % [node_name, _without_digits(text)]


func _is_in_exercise(button: BaseButton) -> bool:
	var parent := button.get_parent()
	while parent != null and not parent is TriviaExerciseView:
		parent = parent.get_parent()
	return parent != null


func _level_title(button: BaseButton) -> String:
	var parent := button.get_parent()
	while not parent is LevelView:
		parent = parent.get_parent()
	return (parent as LevelView).get_level().title


static func _without_digits(text: String) -> String:
	var clean := ""
	for character in text:
		clean += "#" if character.is_valid_int() else character
	while clean.contains("##"):
		clean = clean.replace("##", "#")
	return clean
