class_name AudioSettingsModal
extends Control
## Ventana modal compacta de «Ajustes de audio», abierta desde el botón de bocina de las
## cabeceras y la portada. Permite activar o desactivar por separado los efectos de sonido,
## la música y la lectura en voz alta sin salir de la pantalla actual.

signal sound_toggled
signal music_toggled
signal voice_toggled
signal closed

const CLOSE_GUARD_MSEC := 350
const ROW_WIDTH := 480.0

var _opened_at_msec: int = 0
var _sound_switch: SettingSwitch
var _music_switch: SettingSwitch
var _voice_switch: SettingSwitch

@onready var _card: Control = %Card
@onready var _rows: VBoxContainer = %Rows
@onready var _close_button: Button = %CloseButton


func _ready() -> void:
	visible = false
	_sound_switch = _add_row("Sonidos", "Efectos de sonido")
	_sound_switch.pressed.connect(sound_toggled.emit)
	_music_switch = _add_row("Música", "Música de fondo")
	_music_switch.pressed.connect(music_toggled.emit)
	_voice_switch = _add_row("Lectura en voz alta", "Voces e instrucciones")
	_voice_switch.pressed.connect(voice_toggled.emit)
	_close_button.pressed.connect(_on_close_pressed)
	JuiceFx.attach_button_feel(_close_button)


func open(settings: GameSettings) -> void:
	visible = false
	sync(settings)
	_opened_at_msec = Time.get_ticks_msec()
	visible = true
	JuiceFx.fade_in(self, 0.0, 0.16)
	JuiceFx.pop_in(_card, 0.0, 0.26, 0.9)
	AudioManager.play_sfx(&"ui_open")


func sync(settings: GameSettings) -> void:
	_sound_switch.is_on = settings.sound_enabled
	_music_switch.is_on = settings.music_enabled
	_voice_switch.is_on = settings.voice_enabled


## Cierra sin avisar, al cambiar de pantalla.
func dismiss() -> void:
	visible = false


func is_open() -> bool:
	return visible


func get_sound_switch() -> SettingSwitch:
	return _sound_switch


func get_music_switch() -> SettingSwitch:
	return _music_switch


func get_voice_switch() -> SettingSwitch:
	return _voice_switch


func get_close_button() -> Button:
	return _close_button


func _add_row(title: String, subtitle: String) -> SettingSwitch:
	var panel := RewardPanel.new(RewardPanel.Look.PAPER)
	panel.custom_minimum_size.x = ROW_WIDTH
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.set_texts(title, subtitle)
	var setting := SettingSwitch.new(title)
	panel.add_action(setting)
	_rows.add_child(panel)
	return setting


func _on_close_pressed() -> void:
	if not visible or Time.get_ticks_msec() - _opened_at_msec < CLOSE_GUARD_MSEC:
		return
	visible = false
	AudioManager.play_sfx(&"ui_close")
	closed.emit()
