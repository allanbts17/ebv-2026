class_name TitleScreen
extends Control
## Portada (inicio.html): logo de portada con los dos exploradores animados mediante rig 2D
## (`Skeleton2D` + `Bone2D` + `Polygon2D` + `AnimationPlayer`) sobre el mapa suavizado.

signal play_requested
signal help_requested
signal sound_toggled
signal difficulty_selected(difficulty: StringName)


@onready var _scenery: TextureRect = %Scenery
@onready var _sound_button: Button = %SoundButton
@onready var _difficulty_selector: DifficultySelector = %DifficultySelector
@onready var _play_button: Button = %PlayButton
@onready var _help_button: Button = %HelpButton


func _ready() -> void:
	_play_button.pressed.connect(play_requested.emit)
	_help_button.pressed.connect(help_requested.emit)
	_sound_button.pressed.connect(sound_toggled.emit)
	_difficulty_selector.difficulty_selected.connect(difficulty_selected.emit)
	resized.connect(_layout_scenery)
	_layout_scenery()


func set_sound_enabled(is_enabled: bool) -> void:
	_sound_button.icon = ScreenSound.SOUND_ON_ICON if is_enabled else ScreenSound.SOUND_OFF_ICON
	_sound_button.tooltip_text = "Sonido activado" if is_enabled else "Sonido desactivado"
	_sound_button.accessibility_name = _sound_button.tooltip_text


func show_difficulty(difficulty: StringName) -> void:
	_difficulty_selector.show_selected(difficulty)


## El mapa ocupa todo el ancho, apoyado abajo y sin deformarse (background-size: 100% auto).
func _layout_scenery() -> void:
	var texture_size := _scenery.texture.get_size()
	var shown_height := size.x * texture_size.y / texture_size.x
	_scenery.position = Vector2(0, size.y - shown_height)
	_scenery.size = Vector2(size.x, shown_height)
