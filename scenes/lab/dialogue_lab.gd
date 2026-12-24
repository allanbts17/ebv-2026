class_name DialogueLab
extends Control
## Laboratorio de los diálogos: reproduce cualquier escena del guion con cada disposición de los
## retratos, para revisar la ventana, la letra, el contraste y el ritmo. No guarda nada.
## Abrir: godot --path . res://scenes/lab/dialogue_lab.tscn

## Se pidió volver al juego.
signal exit_requested

const CATALOG: DialogueCatalog = preload("res://data/dialogos/catalogo.tres")
const LAYOUT_NAMES: Dictionary[DialogueStyle.PortraitLayout, String] = {
	DialogueStyle.PortraitLayout.ABOVE_BOX: "Los dos",
	DialogueStyle.PortraitLayout.FLOATING_SIDE: "Quien habla",
	DialogueStyle.PortraitLayout.INSIDE_LEFT_RIGHT: "Dentro",
}
const INSIDE_PORTRAIT_SIZE := Vector2(170, 230)

## Abierto desde el juego (modo debug): ofrece volver. Asignar antes de añadir la escena.
var can_exit: bool = false

var _layout: DialogueStyle.PortraitLayout = DialogueStyle.PortraitLayout.ABOVE_BOX

@onready var _layout_row: HBoxContainer = %LayoutRow
@onready var _scene_list: VBoxContainer = %SceneList
@onready var _overlay: DialogueOverlay = %DialogueOverlay
@onready var _exit_button: Button = %ExitButton


func _ready() -> void:
	_exit_button.visible = can_exit
	_exit_button.pressed.connect(exit_requested.emit)
	var group := ButtonGroup.new()
	for layout in LAYOUT_NAMES:
		var button := _add_button(_layout_row, LAYOUT_NAMES[layout])
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.button_group = group
		button.button_pressed = layout == _layout
		button.pressed.connect(set_portrait_layout.bind(layout))
	for sequence in CATALOG.sequences:
		_add_button(_scene_list, "%s · %d líneas" % [sequence.id, sequence.lines.size()]).pressed.connect(open_scene.bind(sequence))


func set_portrait_layout(layout: DialogueStyle.PortraitLayout) -> void:
	_layout = layout


func open_scene(sequence: DialogueSequence) -> void:
	var style := CATALOG.default_style.duplicate() as DialogueStyle
	style.portrait_layout = _layout
	if _layout == DialogueStyle.PortraitLayout.INSIDE_LEFT_RIGHT:
		style.portrait_size = INSIDE_PORTRAIT_SIZE
	_overlay.default_style = style
	_overlay.play(sequence)


func get_exit_button() -> Button:
	return _exit_button


func get_overlay() -> DialogueOverlay:
	return _overlay


func _add_button(parent: Control, text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 72
	button.add_theme_font_size_override(&"font_size", 26)
	parent.add_child(button)
	return button
