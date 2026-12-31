class_name TitleScreen
extends Control
## Portada (inicio.html): logo de portada con los dos exploradores animados mediante rig 2D
## (`Skeleton2D` + `Bone2D` + `Polygon2D` + `AnimationPlayer`) sobre el mapa suavizado.

signal play_requested
signal help_requested
signal dialogues_requested
signal options_requested
signal audio_settings_requested

## Motas de polvo por cada ancho de columna: la portada las reparte por toda la ventana.
const DUST_PER_COLUMN := 16
const COLUMN_WIDTH := 720.0
const BIBLIA360_URL := "https://biblia360.org/"
## Es el mismo tipo de enlace con el que Biblia360 abre el juego.
const RETURN_SCRIPT := """(function (url) {
	const isInstalled = navigator.standalone === true
			|| window.matchMedia('(display-mode: standalone)').matches;
	if (!isInstalled) {
		window.location.assign(url);
		return;
	}
	const link = document.createElement('a');
	link.href = url;
	link.target = '_blank';
	link.rel = 'noopener noreferrer';
	document.body.appendChild(link);
	link.click();
	link.remove();
})(%s);"""

@onready var _base: ColorRect = %Base
@onready var _scenery: TextureRect = %Scenery
@onready var _haze: TextureRect = %Haze
@onready var _dust: CPUParticles2D = %Dust
@onready var _logo: TitleLogo = %Logo
@onready var _sound_button: Button = %SoundButton
@onready var _play_button: Button = %PlayButton
@onready var _help_button: Button = %HelpButton
@onready var _options_button: Button = %OptionsButton
@onready var _dialogues_button: Button = %DialoguesButton
@onready var _biblia360_button: Button = %Biblia360Navigation


func _ready() -> void:
	_play_button.pressed.connect(play_requested.emit)
	_help_button.pressed.connect(help_requested.emit)
	_sound_button.pressed.connect(audio_settings_requested.emit)
	_options_button.pressed.connect(options_requested.emit)
	_dialogues_button.pressed.connect(dialogues_requested.emit)
	_biblia360_button.pressed.connect(_return_to_biblia360)
	_dialogues_button.accessibility_name = _dialogues_button.tooltip_text
	_logo.explorer_greeted.connect(dialogues_requested.emit)
	resized.connect(_layout_scenery)
	get_viewport().size_changed.connect(_layout_scenery)
	_layout_scenery()
	var buttons: Array[Button] = [_play_button, _help_button, _options_button, _dialogues_button]
	for button in buttons:
		JuiceFx.attach_button_feel(button)
	JuiceFx.stagger_in(buttons, 0.08, 0.1)
	JuiceFx.attach_button_feel(_sound_button)
	JuiceFx.attach_button_feel(_biblia360_button)
	JuiceFx.add_sheen(_play_button)
	_dust.texture = JuiceFx.get_texture(JuiceFx.Shape.CIRCLE)
	_dust.emitting = not JuiceFx.reduce_motion
	_dust.visible = _dust.emitting


func set_sound_enabled(is_enabled: bool) -> void:
	ScreenSound.show_on_button(_sound_button, is_enabled)


## Sin escenas de Sofía y Mateo no hay nada que repetir.
func set_dialogues_available(is_available: bool) -> void:
	_dialogues_button.visible = is_available
	_logo.set_explorers_touchable(is_available)


## En ventanas anchas `PaperBackdrop` pinta el paisaje completo detrás de la portada, sin la unión
## entre la columna y los lados.
func set_external_landscape(enabled: bool) -> void:
	for layer: Control in [_base, _scenery, _haze]:
		layer.visible = not enabled


## El mapa ocupa todo el ancho, apoyado abajo y sin deformarse (background-size: 100% auto).
func _layout_scenery() -> void:
	var texture_size := _scenery.texture.get_size()
	var shown_height := size.x * texture_size.y / texture_size.x
	_scenery.position = Vector2(0, size.y - shown_height)
	_scenery.size = Vector2(size.x, shown_height)
	_dust.position = size / 2.0
	var dust_width := maxf(size.x, get_viewport_rect().size.x)
	_dust.emission_rect_extents = Vector2(dust_width, size.y) / 2.0
	var amount := roundi(DUST_PER_COLUMN * dust_width / COLUMN_WIDTH)
	if _dust.amount != amount:
		_dust.amount = amount


## En la PWA instalada, un enlace a una ventana nueva deja que el sistema abra la PWA de Biblia360;
## navegar en la misma ventana la mostraría en un navegador dentro del juego. En una pestaña normal
## se vuelve en esa misma pestaña, y en la versión nativa se abre el navegador.
func _return_to_biblia360() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval(RETURN_SCRIPT % JSON.stringify(BIBLIA360_URL))
	else:
		OS.shell_open(BIBLIA360_URL)
