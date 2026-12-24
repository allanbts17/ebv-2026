class_name LabsScreen
extends RewardScreen
## «Laboratorios» del modo debug: abre cada laboratorio sin salir del juego. Se cargan por su ruta y
## no como dependencia, para que el juego funcione igual si se excluyen de la exportación.

signal lab_requested(scene_path: String)

const COMPASS_IMAGE: Texture2D = preload("res://assets/ui/rewards/compass.png")
const LABS: Array[Dictionary] = [
	{
		"title": "Trivias", "path": "res://scenes/lab/trivia_lab.tscn",
		"text": "Las 9 pruebas nuevas, los 12 formatos y un nivel de práctica, con datos ficticios.",
	},
	{
		"title": "Diálogos", "path": "res://scenes/lab/dialogue_lab.tscn",
		"text": "Las 12 escenas de Sofía y Mateo, todas las veces que quieras.",
	},
]

var _buttons: Array[Button] = []


static func is_available() -> bool:
	return LABS.all(func(lab: Dictionary) -> bool: return ResourceLoader.exists(lab["path"], "PackedScene"))


func show_labs() -> void:
	_set_heading("Modo debug", "Laboratorios", "Volver a las opciones")
	var compass := TextureRect.new()
	compass.texture = COMPASS_IMAGE
	compass.custom_minimum_size = Vector2(150, 150)
	compass.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	compass.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_add_hero(compass, "Zona de pruebas", "Nada de lo que hagas aquí cambia el avance del juego.")
	for lab in LABS:
		var button := Button.new()
		button.text = "Abrir"
		button.theme_type_variation = &"BlueButton"
		button.custom_minimum_size = SettingSwitch.SWITCH_SIZE
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		button.focus_mode = Control.FOCUS_NONE
		button.accessibility_name = "Abrir laboratorio: %s" % lab["title"]
		button.pressed.connect(lab_requested.emit.bind(lab["path"]))
		_add_panel(RewardPanel.Look.PAPER, lab["title"], lab["text"]).add_action(button)
		_buttons.append(button)
	_add_panel(RewardPanel.Look.BLUE, "Ejercicios reales", "Con el modo debug, el mapa abre los 150 y «Saltar» pasa al siguiente.")
	_secondary_button.visible = false
	_set_actions("", "Listo")


## Un botón por laboratorio, en el orden de `LABS`.
func get_lab_buttons() -> Array[Button]:
	return _buttons
