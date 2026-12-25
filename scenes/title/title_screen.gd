class_name TitleScreen
extends Control
## Portada (inicio.html): logo de portada con los dos exploradores animados mediante rig 2D
## (`Skeleton2D` + `Bone2D` + `Polygon2D` + `AnimationPlayer`) sobre el mapa suavizado.

signal play_requested
signal help_requested
signal options_requested
signal sound_toggled


@onready var _scenery: TextureRect = %Scenery
@onready var _dust: CPUParticles2D = %Dust
@onready var _sound_button: Button = %SoundButton
@onready var _play_button: Button = %PlayButton
@onready var _help_button: Button = %HelpButton
@onready var _options_button: Button = %OptionsButton


func _ready() -> void:
	_play_button.pressed.connect(play_requested.emit)
	_help_button.pressed.connect(help_requested.emit)
	_sound_button.pressed.connect(sound_toggled.emit)
	_options_button.pressed.connect(options_requested.emit)
	resized.connect(_layout_scenery)
	_layout_scenery()
	var buttons: Array[Button] = [_play_button, _help_button, _options_button]
	for button in buttons:
		JuiceFx.attach_button_feel(button)
	JuiceFx.stagger_in(buttons, 0.08, 0.1)
	JuiceFx.add_sheen(_play_button)
	_dust.texture = JuiceFx.get_texture(JuiceFx.Shape.CIRCLE)
	_dust.emitting = not JuiceFx.reduce_motion
	_dust.visible = _dust.emitting


func set_sound_enabled(is_enabled: bool) -> void:
	_sound_button.icon = ScreenSound.SOUND_ON_ICON if is_enabled else ScreenSound.SOUND_OFF_ICON
	_sound_button.tooltip_text = "Sonido activado" if is_enabled else "Sonido desactivado"
	_sound_button.accessibility_name = _sound_button.tooltip_text


## El mapa ocupa todo el ancho, apoyado abajo y sin deformarse (background-size: 100% auto).
func _layout_scenery() -> void:
	var texture_size := _scenery.texture.get_size()
	var shown_height := size.x * texture_size.y / texture_size.x
	_scenery.position = Vector2(0, size.y - shown_height)
	_scenery.size = Vector2(size.x, shown_height)
	_dust.position = size / 2.0
	_dust.emission_rect_extents = size / 2.0
