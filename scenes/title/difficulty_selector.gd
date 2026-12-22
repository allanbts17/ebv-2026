class_name DifficultySelector
extends HBoxContainer
## Los dos rangos de edad en la portada: el elegido va en verde con ✓ y el otro en neutro.
## Cada uno conserva su propio avance, así que cambiar no borra nada.

signal difficulty_selected(difficulty: StringName)

const CHECK_ICON: Texture2D = preload("res://assets/theme/icons/check_light.svg")

var _selected: StringName = Difficulty.JUNIOR
var _buttons: Dictionary[StringName, FooterAction] = {}


func _init() -> void:
	add_theme_constant_override(&"separation", 14)
	for difficulty in Difficulty.ALL:
		var button := FooterAction.new()
		button.name = String(difficulty).capitalize() + "Button"
		button.pressed.connect(_on_pressed.bind(difficulty))
		add_child(button)
		_buttons[difficulty] = button
	show_selected(_selected)


func show_selected(difficulty: StringName) -> void:
	_selected = difficulty
	for option in _buttons:
		var button := _buttons[option]
		var is_selected := option == _selected
		button.set_look(FooterAction.Look.GREEN if is_selected else FooterAction.Look.NEUTRAL)
		button.set_icon_texture(CHECK_ICON if is_selected else null)
		button.set_texts(Difficulty.get_display_name(option), Difficulty.get_ages(option))
		if is_selected:
			button.accessibility_name += ", dificultad elegida"


func get_selected() -> StringName:
	return _selected


func get_button(difficulty: StringName) -> FooterAction:
	return _buttons[difficulty]


func _on_pressed(difficulty: StringName) -> void:
	if difficulty != _selected:
		show_selected(difficulty)
		difficulty_selected.emit(difficulty)
